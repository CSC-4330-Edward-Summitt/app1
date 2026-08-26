import 'dart:ui' as ui;

import 'package:flutter/material.dart';

class DrawnStroke {
  final List<Offset> points;
  final Color color;
  final double strokeWidth;

  DrawnStroke({
    required this.points,
    required this.color,
    required this.strokeWidth,
  });
}

/// A freehand drawing canvas. Scales to whatever size its parent gives it.
class DrawingCanvas extends StatefulWidget {
  final List<DrawnStroke> strokes;
  final Color selectedColor;
  final double strokeWidth;
  final ValueChanged<List<DrawnStroke>> onChanged;

  const DrawingCanvas({
    super.key,
    required this.strokes,
    required this.selectedColor,
    required this.strokeWidth,
    required this.onChanged,
  });

  @override
  State<DrawingCanvas> createState() => _DrawingCanvasState();
}

class _DrawingCanvasState extends State<DrawingCanvas> {
  DrawnStroke? _currentStroke;

  void _startStroke(Offset localPosition) {
    setState(() {
      _currentStroke = DrawnStroke(
        points: [localPosition],
        color: widget.selectedColor,
        strokeWidth: widget.strokeWidth,
      );
      widget.strokes.add(_currentStroke!);
    });
  }

  void _extendStroke(Offset localPosition) {
    setState(() {
      _currentStroke?.points.add(localPosition);
    });
  }

  void _endStroke() {
    _currentStroke = null;
    widget.onChanged(widget.strokes);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanStart: (details) => _startStroke(details.localPosition),
      onPanUpdate: (details) => _extendStroke(details.localPosition),
      onPanEnd: (_) => _endStroke(),
      child: ClipRect(
        child: CustomPaint(
          painter: _DrawingPainter(widget.strokes),
          size: Size.infinite,
        ),
      ),
    );
  }
}

class _DrawingPainter extends CustomPainter {
  final List<DrawnStroke> strokes;

  _DrawingPainter(this.strokes);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = Colors.white,
    );
    for (final stroke in strokes) {
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      if (stroke.points.length == 1) {
        canvas.drawPoints(ui.PointMode.points, stroke.points, paint);
      } else {
        for (var i = 0; i < stroke.points.length - 1; i++) {
          canvas.drawLine(stroke.points[i], stroke.points[i + 1], paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DrawingPainter oldDelegate) => true;
}
