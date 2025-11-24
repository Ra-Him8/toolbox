import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../features/image_controller.dart';

class StudioLayout extends StatefulWidget {
  const StudioLayout({super.key});
  @override
  State<StudioLayout> createState() => _StudioLayoutState();
}

class _StudioLayoutState extends State<StudioLayout> {
  final TransformationController _viewCtrl = TransformationController();
  int _selectedCategory = -1; // -1: None, 0: Geo, 1: Color, 2: Filter, 3: Data
  String _activeTitle = "Ready";
  String _activeDesc = "Select a category below to begin processing.";

  // Detailed descriptions for UX
  final Map<String, String> _toolInfo = {
    'move': 'Moves image by X/Y pixels.\nRange: Any Integer',
    'rot': 'Rotates image around center.\nRange: 0 - 360 degrees',
    'zoom': 'Resizes image from center.\nRange: 0.1 (Small) to 5.0 (Large)',
    'skew': 'Shears image along axis.\nRange: 0.0 to 2.0',
    'fh': 'Mirrors image horizontally.',
    'fv': 'Mirrors image vertically.',
    'fb': 'Mirrors both directions.',
    'gray': 'Luma-based Grayscale conversion.',
    'neg': 'Inverts pixel values (255 - v).',
    'log': 'Enhances low-light details.',
    'gam': 'Gamma Correction (Power Law).\nRange: 0.1 (Dark) - 3.0 (Light)',
    'bit': 'Bit-Plane Slicing.\nRange: 0 (LSB) to 7 (MSB)',
    'slc': 'Highlight pixels in range.\nRange: 0 - 255',
    'box': '3x3 Average Box Blur (Smoothing).',
    'pyr': 'Weighted Pyramid Blur (Gaussian Approx).',
    'cir': 'Circular Kernel (Bokeh effect).',
    'con': 'Cone Kernel (Soft center weight).',
    'stat': 'Calculates Min/Max Intensity.',
  };

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<ImageController>();
    final hasImg = ctrl.state.src != null;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: Stack(
        children: [
          // --- 1. Main Canvas Area ---
          Positioned.fill(
            bottom: 160, // Leave room for bottom sheet
            child: Container(
              color: const Color(0xFF151515),
              child: Stack(
                children: [
                  Positioned.fill(child: CustomPaint(painter: _CheckerPainter())),
                  if (ctrl.state.buf != null)
                    InteractiveViewer(
                      transformationController: _viewCtrl,
                      minScale: 0.1, maxScale: 8.0,
                      boundaryMargin: const EdgeInsets.all(double.infinity),
                      child: Center(
                        child: Hero(
                          tag: 'image',
                          child: Image.memory(
                            ctrl.state.buf!,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.none,
                          ),
                        ),
                      ),
                    )
                  else
                    Center(child: _buildEmptyState(ctrl)),

                  // Busy Indicator
                  if (ctrl.state.busy)
                    Container(
                      color: Colors.black54,
                      child: const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(color: Colors.cyanAccent),
                            SizedBox(height: 15),
                            Text("PROCESSING...", style: TextStyle(color: Colors.cyanAccent, letterSpacing: 2))
                          ],
                        ),
                      ),
                    )
                ],
              ),
            ),
          ),

          // --- 2. Top App Bar ---
          Positioned(
            top: 0, left: 0, right: 0,
            child: _buildTopBar(ctrl, hasImg),
          ),

          // --- 3. Bottom Control Dock ---
          Positioned(
            bottom: 0, left: 0, right: 0,
            child: _buildBottomPanel(context, ctrl, hasImg),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(ImageController ctrl) {
    return InkWell(
      onTap: ctrl.open,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 300, height: 200,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white12, width: 2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate_outlined, size: 40, color: Colors.white24),
            SizedBox(height: 10),
            Text("TAP TO LOAD IMAGE", style: TextStyle(color: Colors.white24, letterSpacing: 1.5))
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(ImageController ctrl, bool hasImg) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          height: 80,
          padding: const EdgeInsets.fromLTRB(20, 30, 20, 10),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.6),
            border: const Border(bottom: BorderSide(color: Colors.white10)),
          ),
          child: Row(
            children: [
              const Icon(Icons.grain, color: Colors.cyanAccent, size: 24),
              const SizedBox(width: 12),
              const Text("PIXEL FORGE", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 2)),
              const Spacer(),
              if (hasImg) ...[
                IconButton(icon: const Icon(Icons.folder_open), tooltip: "Open New", onPressed: ctrl.open),
                IconButton(icon: const Icon(Icons.undo), tooltip: "Revert to Original", onPressed: ctrl.revert),
                IconButton(icon: const Icon(Icons.center_focus_strong), tooltip: "Recenter", onPressed: () => _viewCtrl.value = Matrix4.identity()),
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomPanel(BuildContext ctx, ImageController ctrl, bool enabled) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
          color: Color(0xFF1E1E1E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          boxShadow: [BoxShadow(color: Colors.black, blurRadius: 20, offset: Offset(0, -5))]
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info Area
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
                color: Colors.black26,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white10)
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.cyanAccent, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_activeTitle, style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                      Text(_activeDesc, style: const TextStyle(color: Colors.white54, fontSize: 11), maxLines: 2),
                    ],
                  ),
                ),
                if(ctrl.state.log != "READY")
                  Text(ctrl.state.log, style: const TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold))
              ],
            ),
          ),

          // Categories
          if (enabled) ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _catBtn(0, "TRANSFORMS", Icons.transform),
                  const SizedBox(width: 10),
                  _catBtn(1, "COLORS", Icons.palette),
                  const SizedBox(width: 10),
                  _catBtn(2, "FILTERS", Icons.blur_on),
                  const SizedBox(width: 10),
                  _catBtn(3, "STATS", Icons.bar_chart),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Tool Grid
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: _selectedCategory == -1
                  ? const SizedBox(height: 50, child: Center(child: Text("Select a category", style: TextStyle(color: Colors.white24))))
                  : SizedBox(
                width: double.infinity,
                child: _buildToolGrid(ctx, ctrl),
              ),
            )
          ]
        ],
      ),
    );
  }

  Widget _catBtn(int idx, String label, IconData icon) {
    bool active = _selectedCategory == idx;
    return InkWell(
      onTap: () => setState(() {
        _selectedCategory = active ? -1 : idx;
        _activeTitle = active ? "Ready" : label;
        _activeDesc = active ? "Select a category..." : "Tap a tool to view details.";
      }),
      borderRadius: BorderRadius.circular(30),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: active ? Colors.cyanAccent : const Color(0xFF2C2C2C),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            Icon(icon, color: active ? Colors.black : Colors.white70, size: 18),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: active ? Colors.black : Colors.white70, fontWeight: FontWeight.bold, fontSize: 12))
          ],
        ),
      ),
    );
  }

  Widget _buildToolGrid(BuildContext ctx, ImageController ctrl) {
    List<Widget> items = [];
    if (_selectedCategory == 0) {
      items = [
        _tool(ctx, ctrl, "Move", "move", Icons.open_with, ["Offset X", "Offset Y"], "Integer"),
        _tool(ctx, ctrl, "Rotate", "rot", Icons.rotate_right, ["Angle"], "0-360"),
        _tool(ctx, ctrl, "Zoom", "zoom", Icons.zoom_in, ["Factor"], "0.1-5.0"),
        _tool(ctx, ctrl, "Skew", "skew", Icons.call_missed, ["Value"], "0.0-2.0"),
        _tool(ctx, ctrl, "Flip H", "fh", Icons.swap_horiz, null, null),
        _tool(ctx, ctrl, "Flip V", "fv", Icons.swap_vert, null, null),
        _tool(ctx, ctrl, "Flip All", "fb", Icons.import_export, null, null),
      ];
    } else if (_selectedCategory == 1) {
      items = [
        _tool(ctx, ctrl, "Gray", "gray", Icons.contrast, null, null),
        _tool(ctx, ctrl, "Invert", "neg", Icons.invert_colors, null, null),
        _tool(ctx, ctrl, "Log", "log", Icons.functions, null, null),
        _tool(ctx, ctrl, "Gamma", "gam", Icons.ssid_chart, ["Gamma"], "0.1-3.0"),
        _tool(ctx, ctrl, "Bits", "bit", Icons.memory, ["Bit Plane"], "0-7"),
        _tool(ctx, ctrl, "Slice", "slc", Icons.tune, ["Min", "Max"], "0-255"),
      ];
    } else if (_selectedCategory == 2) {
      items = [
        _tool(ctx, ctrl, "Box", "box", Icons.grid_3x3, null, null),
        _tool(ctx, ctrl, "Pyramid", "pyr", Icons.filter_hdr, null, null),
        _tool(ctx, ctrl, "Bokeh", "cir", Icons.lens_blur, null, null),
        _tool(ctx, ctrl, "Cone", "con", Icons.wifi_tethering, null, null),
      ];
    } else {
      items = [_tool(ctx, ctrl, "Analyze", "stat", Icons.analytics, null, null)];
    }
    return Wrap(spacing: 10, runSpacing: 10, children: items);
  }

  Widget _tool(BuildContext ctx, ImageController ctrl, String lbl, String cmd, IconData ico, List<String>? inputs, String? rangeHint) {
    return InkWell(
      onTap: () {
        setState(() {
          _activeTitle = lbl.toUpperCase();
          _activeDesc = _toolInfo[cmd] ?? "Apply this effect.";
        });
        // Short delay to let user read, then trigger
        Future.delayed(const Duration(milliseconds: 300), () {
          _handle(ctx, ctrl, cmd, inputs, rangeHint);
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 80, height: 70,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(ico, color: Colors.white70, size: 24),
            const SizedBox(height: 8),
            Text(lbl, style: const TextStyle(color: Colors.white54, fontSize: 11))
          ],
        ),
      ),
    );
  }

  void _handle(BuildContext ctx, ImageController ctrl, String cmd, List<String>? args, String? hint) async {
    Map<String, dynamic> p = {};
    if (args != null) {
      var res = await showDialog<List<String>>(context: ctx, builder: (c) => _GlassDialog(cmd, args, hint));
      if (res == null) return;
      try {
        if (cmd == "move") { p['x']=int.parse(res[0]); p['y']=int.parse(res[1]); }
        else if (cmd == "slc") { p['min']=int.parse(res[0]); p['max']=int.parse(res[1]); }
        else {
          double v = double.parse(res[0]);
          if (cmd=="rot") p['a']=v.toInt(); if (cmd=="bit") p['b']=v.toInt();
          if (cmd=="zoom") p['f']=v; if (cmd=="skew") p['s']=v; if (cmd=="gam") p['g']=v;
        }
      } catch (e) { return; }
    }
    ctrl.act(cmd, p);
  }
}

class _GlassDialog extends StatelessWidget {
  final String title; final List<String> fields; final String? hint;
  _GlassDialog(this.title, this.fields, this.hint);
  final List<TextEditingController> _c = [];

  @override
  Widget build(BuildContext context) {
    for(var _ in fields) _c.add(TextEditingController());
    return AlertDialog(
      backgroundColor: const Color(0xFF222222),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Colors.cyanAccent)),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toUpperCase(), style: const TextStyle(color: Colors.cyanAccent, fontSize: 16, fontWeight: FontWeight.bold)),
          if(hint != null) Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text("Valid Range: $hint", style: const TextStyle(color: Colors.grey, fontSize: 12)),
          )
        ],
      ),
      content: Column(mainAxisSize: MainAxisSize.min, children: List.generate(fields.length, (i) =>
          Padding(padding: const EdgeInsets.only(bottom: 15), child: TextField(
            controller: _c[i], style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
                labelText: fields[i],
                filled: true, fillColor: Colors.black38,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.cyanAccent))
            ),
            keyboardType: TextInputType.number,
          ))
      )),
      actions: [
        TextButton(onPressed: ()=>Navigator.pop(context), child: const Text("CANCEL", style: TextStyle(color: Colors.grey))),
        ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent, foregroundColor: Colors.black),
            onPressed: ()=>Navigator.pop(context, _c.map((x)=>x.text).toList()),
            child: const Text("APPLY")
        )
      ],
    );
  }
}

class _CheckerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white.withOpacity(0.03);
    for(double y=0; y<size.height; y+=24) { for(double x=0; x<size.width; x+=24) { if ((x/24).floor()%2 == (y/24).floor()%2) canvas.drawRect(Rect.fromLTWH(x,y,24,24), p); } }
  }
  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}