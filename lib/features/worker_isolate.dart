import 'dart:ffi';
import 'dart:typed_data';
import 'package:ffi/ffi.dart';
import 'package:image/image.dart' as img;
import '../core/native_link.dart';

class Task {
  final String op;
  final img.Image src;
  final Map<String, dynamic> args;
  Task(this.op, this.src, this.args);
}

Uint8List processImage(Task t) {
  final api = NativeLink();

  // Ensure RGBA
  img.Image work = img.Image.from(t.src);
  if (work.numChannels != 4) {
    final rgba = img.Image(width: work.width, height: work.height, numChannels: 4);
    img.compositeImage(rgba, work);
    work = rgba;
  }

  int byteSize = work.width * work.height * 4;
  Pointer<Uint8> ptr = malloc.allocate<Uint8>(byteSize);

  try {
    ptr.asTypedList(byteSize).setAll(0, work.toUint8List());
    var p = t.args;

    switch (t.op) {
      case 'move': api.move(ptr, work.width, work.height, p['x']??0, p['y']??0); break;
      case 'rot': api.rot(ptr, work.width, work.height, p['a']??0); break;
      case 'zoom': api.zoom(ptr, work.width, work.height, p['f']??1.0); break;
      case 'skew': api.shear(ptr, work.width, work.height, p['s']??0.0); break;
      case 'fh': api.flip(ptr, work.width, work.height, 1); break;
      case 'fv': api.flip(ptr, work.width, work.height, 0); break;
      case 'fb': api.flip(ptr, work.width, work.height, 2); break;

      case 'gray': api.gray(ptr, work.width, work.height); break;
      case 'neg': api.inv(ptr, work.width, work.height); break;
      case 'log': api.logOp(ptr, work.width, work.height); break;
      case 'gam': api.gamma(ptr, work.width, work.height, p['g']??1.0); break;
      case 'bit': api.bits(ptr, work.width, work.height, p['b']??7); break;
      case 'slc': api.slice(ptr, work.width, work.height, p['min']??100, p['max']??200); break;

      case 'box': api.fBox(ptr, work.width, work.height); break;
      case 'pyr': api.fPyr(ptr, work.width, work.height); break;
      case 'cir': api.fCirc(ptr, work.width, work.height); break;
      case 'con': api.fCone(ptr, work.width, work.height); break;
    }

    Uint8List raw = ptr.asTypedList(byteSize);
    img.Image out = img.Image.fromBytes(
        width: work.width, height: work.height, bytes: raw.buffer,
        order: img.ChannelOrder.rgba, numChannels: 4
    );
    return Uint8List.fromList(img.encodeBmp(out));

  } finally {
    malloc.free(ptr);
  }
}

String processStats(Task t) {
  final api = NativeLink();
  img.Image work = img.Image.from(t.src);
  if (work.numChannels != 4) {
    final rgba = img.Image(width: work.width, height: work.height, numChannels: 4);
    img.compositeImage(rgba, work);
    work = rgba;
  }

  int byteSize = work.width * work.height * 4;
  Pointer<Uint8> ptr = malloc.allocate<Uint8>(byteSize);
  try {
    ptr.asTypedList(byteSize).setAll(0, work.toUint8List());
    var s = api.stats(ptr, work.width, work.height);
    return "Min:${s[0]} | Max:${s[1]}";
  } finally {
    malloc.free(ptr);
  }
}