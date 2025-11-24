import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'worker_isolate.dart';

class ImgState {
  final Uint8List? buf;
  final img.Image? src;
  final String log;
  final bool busy;
  ImgState({this.buf, this.src, this.log="READY", this.busy=false});
}

class ImageController extends ChangeNotifier {
  ImgState state = ImgState();
  final _picker = ImagePicker();
  Uint8List? _base;

  Future<void> open() async {
    final f = await _picker.pickImage(source: ImageSource.gallery);
    if (f == null) return;

    state = ImgState(busy: true, log: "LOADING...");
    notifyListeners();

    try {
      final b = await f.readAsBytes();
      final i = await compute(img.decodeImage, b);

      if (i != null) {
        _base = b;
        state = ImgState(buf: b, src: i, log: "${i.width} x ${i.height} LOADED");
      } else {
        state = ImgState(log: "DECODE FAILED");
      }
    } catch (e) {
      state = ImgState(log: "OPEN ERROR: $e");
    }
    notifyListeners();
  }

  void revert() {
    if (_base != null) {
      state = ImgState(buf: _base, src: state.src, log: "ORIGINAL RESTORED");
      notifyListeners();
    }
  }

  Future<void> act(String op, [Map<String, dynamic>? args]) async {
    if (state.src == null) return;

    if (op == "stat") {
      try {
        String r = await compute(processStats, Task(op, state.src!, {}));
        state = ImgState(buf: state.buf, src: state.src, log: r);
      } catch (e) {
        state = ImgState(buf: state.buf, src: state.src, log: "STAT ERR: $e");
      }
      notifyListeners();
      return;
    }

    state = ImgState(buf: state.buf, src: state.src, busy: true, log: "PROCESSING...");
    notifyListeners();

    try {
      Uint8List res = await compute(processImage, Task(op, state.src!, args ?? {}));
      state = ImgState(buf: res, src: state.src, log: "SUCCESS: $op");
    } catch (e) {
      state = ImgState(buf: state.buf, src: state.src, log: "ERR: $e");
    }
    notifyListeners();
  }
}