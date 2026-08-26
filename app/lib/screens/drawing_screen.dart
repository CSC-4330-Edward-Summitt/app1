import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../services/storage_service.dart';
import '../widgets/drawing_canvas.dart';

class DrawingScreen extends StatefulWidget {
  final String accountId;

  const DrawingScreen({super.key, required this.accountId});

  @override
  State<DrawingScreen> createState() => _DrawingScreenState();
}

class _DrawingScreenState extends State<DrawingScreen> {
  final _storage = StorageService();
  final _boundaryKey = GlobalKey();
  final List<DrawnStroke> _strokes = [];
  late final TextEditingController _nameController;
  Color _selectedColor = Colors.black;
  double _strokeWidth = 4;
  bool _saving = false;

  static const _palette = [
    Colors.black,
    Colors.red,
    Colors.orange,
    Colors.green,
    Colors.blue,
    Colors.purple,
  ];

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final defaultName =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    _nameController = TextEditingController(text: defaultName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _undo() {
    if (_strokes.isNotEmpty) {
      setState(() => _strokes.removeLast());
    }
  }

  void _clear() {
    setState(() => _strokes.clear());
  }

  Future<void> _saveEntry() async {
    if (_strokes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Draw something before saving.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final boundary = _boundaryKey.currentContext!.findRenderObject()
          as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final pngBytes = byteData!.buffer.asUint8List();

      final name = _nameController.text.trim().isEmpty
          ? _nameController.text
          : _nameController.text.trim();

      await _storage.addEntry(
        accountId: widget.accountId,
        name: name,
        pngBytes: Uint8List.fromList(pngBytes),
      );

      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Entry'),
        actions: [
          IconButton(
            onPressed: _strokes.isEmpty ? null : _undo,
            icon: const Icon(Icons.undo),
            tooltip: 'Undo',
          ),
          IconButton(
            onPressed: _strokes.isEmpty ? null : _clear,
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Clear',
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final padding = constraints.maxWidth * 0.04;
            return Padding(
              padding: EdgeInsets.all(padding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Entry name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: padding),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                      ),
                      child: RepaintBoundary(
                        key: _boundaryKey,
                        child: DrawingCanvas(
                          strokes: _strokes,
                          selectedColor: _selectedColor,
                          strokeWidth: _strokeWidth,
                          onChanged: (_) {},
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: padding),
                  Row(
                    children: [
                      for (final color in _palette)
                        Padding(
                          padding: EdgeInsets.only(right: padding * 0.5),
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedColor = color),
                            child: CircleAvatar(
                              backgroundColor: color,
                              radius: 16,
                              child: _selectedColor == color
                                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                                  : null,
                            ),
                          ),
                        ),
                      Expanded(
                        child: Slider(
                          min: 1,
                          max: 20,
                          value: _strokeWidth,
                          onChanged: (v) => setState(() => _strokeWidth = v),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: padding * 0.5),
                  SizedBox(
                    height: constraints.maxHeight * 0.08,
                    child: FilledButton.icon(
                      onPressed: _saving ? null : _saveEntry,
                      icon: _saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check),
                      label: const Text('Finish and Save'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
