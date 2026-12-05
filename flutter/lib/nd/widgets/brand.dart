import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// The NeoDesk mark: blue tile, white screen, amber cursor. Drawn, not an
/// asset, so it stays sharp at any size and needs no extra file.
class NdLogo extends StatelessWidget {
  const NdLogo({super.key, this.size = 28});
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(size: Size.square(size), painter: _LogoPainter()),
    );
  }
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 64;
    canvas.scale(k);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(2, 2, 60, 60), const Radius.circular(14)),
      Paint()..color = NdColors.mark,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(18, 12, 34, 25), const Radius.circular(4)),
      Paint()..color = const Color(0xFFFFFFFF),
    );
    final cursor = Path()
      ..moveTo(24, 26)
      ..relativeLineTo(0, 24)
      ..relativeLineTo(6, -5.5)
      ..relativeLineTo(4, 9)
      ..relativeLineTo(4.5, -2)
      ..relativeLineTo(-4, -9)
      ..lineTo(43, 42.5)
      ..close();
    canvas.drawPath(cursor, Paint()..color = const Color(0xFFF2A93B));
    canvas.drawPath(
      cursor,
      Paint()
        ..color = NdColors.mark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Logo plus the product name, for the top of the nav rail.
class NdWordmark extends StatelessWidget {
  const NdWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    final c = NdColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(children: [
        const NdLogo(size: 28),
        const SizedBox(width: 10),
        Text('Neo Desk', style: NdText.heading.copyWith(color: c.ink)),
      ]),
    );
  }
}
