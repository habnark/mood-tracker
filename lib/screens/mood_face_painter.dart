import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:mood_tracker/constant/mood_model.dart';

class MoodFacePainter extends CustomPainter {
  final MoodType mood;
  final Color    color;

  const MoodFacePainter({required this.mood, required this.color});

  // ── shared paint factories ────────────────────────────────────────────
  Paint _stroke(double sw) => Paint()
    ..color     = color
    ..style     = PaintingStyle.stroke
    ..strokeWidth = sw
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  Paint _fill([Color? c]) => Paint()
    ..color = c ?? color
    ..style = PaintingStyle.fill;

  // ── main paint ───────────────────────────────────────────────────────
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width  / 2;
    final cy = size.height / 2;
    final r  = size.width  / 2 * 0.84;
    final sw = size.width  * 0.055; // base stroke width

    // face bg disc
    canvas.drawCircle(
      Offset(cx, cy), r, _fill(color.withOpacity(0.14)));
    // face border
    canvas.drawCircle(
      Offset(cx, cy), r, _stroke(sw * 0.78));

    switch (mood) {
      case MoodType.happy:   _happy(canvas, cx, cy, r, sw);   break;
      case MoodType.content: _content(canvas, cx, cy, r, sw); break;
      case MoodType.neutral: _neutral(canvas, cx, cy, r, sw); break;
      case MoodType.sad:     _sad(canvas, cx, cy, r, sw);     break;
      case MoodType.awful:   _awful(canvas, cx, cy, r, sw);   break;
    }
  }

  // ── Happy ─────────────────────────────────────────────────────────────
  void _happy(Canvas canvas, double cx, double cy, double r, double sw) {
    // round eyes with white shine
    final eR = r * 0.13;
    for (final dx in [-0.30, 0.30]) {
      canvas.drawCircle(Offset(cx + r * dx, cy - r * 0.20), eR, _fill());
      canvas.drawCircle(Offset(cx + r * dx + r * 0.03,
                                cy - r * 0.25), eR * 0.35,
                         _fill(Colors.white.withOpacity(0.9)));
    }
    // wide smile arc
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, cy + r * 0.10),
                      width: r * 1.05, height: r * 0.65),
      0, math.pi, false, _stroke(sw));
    // blush circles
    final blush = _fill(color.withOpacity(0.18));
    canvas.drawCircle(Offset(cx - r * 0.54, cy + r * 0.12), r * 0.17, blush);
    canvas.drawCircle(Offset(cx + r * 0.54, cy + r * 0.12), r * 0.17, blush);
  }

  // ── Content ──────────────────────────────────────────────────────────
  void _content(Canvas canvas, double cx, double cy, double r, double sw) {
    // squint / crescent eyes
    for (final dx in [-0.30, 0.30]) {
      canvas.drawArc(
        Rect.fromCenter(center: Offset(cx + r * dx, cy - r * 0.18),
                        width: r * 0.32, height: r * 0.24),
        math.pi, math.pi, false, _stroke(sw * 0.85));
    }
    // gentle smile
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, cy + r * 0.16),
                      width: r * 0.80, height: r * 0.46),
      0, math.pi, false, _stroke(sw));
  }

  // ── Neutral ──────────────────────────────────────────────────────────
  void _neutral(Canvas canvas, double cx, double cy, double r, double sw) {
    // dot eyes
    for (final dx in [-0.28, 0.28]) {
      canvas.drawCircle(
          Offset(cx + r * dx, cy - r * 0.20), r * 0.11, _fill());
    }
    // flat mouth
    canvas.drawLine(
      Offset(cx - r * 0.28, cy + r * 0.24),
      Offset(cx + r * 0.28, cy + r * 0.24),
      _stroke(sw));
    // flat brows
    final bw = _stroke(sw * 0.68);
    for (final dx in [-1.0, 1.0]) {
      canvas.drawLine(
        Offset(cx + r * dx * 0.42, cy - r * 0.44),
        Offset(cx + r * dx * 0.15, cy - r * 0.44),
        bw);
    }
  }

  // ── Sad ───────────────────────────────────────────────────────────────
  void _sad(Canvas canvas, double cx, double cy, double r, double sw) {
    // eyes
    for (final dx in [-0.28, 0.28]) {
      canvas.drawCircle(
          Offset(cx + r * dx, cy - r * 0.16), r * 0.11, _fill());
    }
    // frown (upside-down arc, lower centre)
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, cy + r * 0.52),
                      width: r * 0.82, height: r * 0.46),
      math.pi, math.pi, false, _stroke(sw));
    // sad angled brows
    final bw = _stroke(sw * 0.72);
    canvas.drawLine(Offset(cx - r * 0.42, cy - r * 0.40),
                    Offset(cx - r * 0.16, cy - r * 0.50), bw);
    canvas.drawLine(Offset(cx + r * 0.16, cy - r * 0.50),
                    Offset(cx + r * 0.42, cy - r * 0.40), bw);
    // teardrop
    final td = Path();
    final tx = cx + r * 0.36;
    final ty = cy - r * 0.04;
    td.moveTo(tx, ty);
    td.quadraticBezierTo(tx + r * 0.09, ty + r * 0.14, tx, ty + r * 0.21);
    td.quadraticBezierTo(tx - r * 0.09, ty + r * 0.14, tx, ty);
    canvas.drawPath(td, _fill(color.withOpacity(0.50)));
  }

  // ── Awful ─────────────────────────────────────────────────────────────
  void _awful(Canvas canvas, double cx, double cy, double r, double sw) {
    // X eyes
    final xSw = _stroke(sw * 0.88);
    final er = r * 0.13;
    for (final dx in [-0.30, 0.30]) {
      final ox = cx + r * dx;
      final oy = cy - r * 0.20;
      canvas.drawLine(Offset(ox - er, oy - er), Offset(ox + er, oy + er), xSw);
      canvas.drawLine(Offset(ox + er, oy - er), Offset(ox - er, oy + er), xSw);
    }
    // deep frown
    canvas.drawArc(
      Rect.fromCenter(center: Offset(cx, cy + r * 0.58),
                      width: r * 0.96, height: r * 0.56),
      math.pi, math.pi, false, _stroke(sw));
    // angry V-brows
    final bw = _stroke(sw);
    canvas.drawLine(Offset(cx - r * 0.46, cy - r * 0.46),
                    Offset(cx - r * 0.14, cy - r * 0.58), bw);
    canvas.drawLine(Offset(cx + r * 0.14, cy - r * 0.58),
                    Offset(cx + r * 0.46, cy - r * 0.46), bw);
  }

  @override
  bool shouldRepaint(MoodFacePainter old) =>
      old.mood != mood || old.color != color;
}