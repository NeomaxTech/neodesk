import 'package:flutter/material.dart';

import '../theme/theme.dart';

/// The NeoDesk mark "N-channel": two white bars (two computers) joined by an
/// amber diagonal (the connection), cut off from the bars by a gap in the tile
/// colour. Same geometry as brand/logo/make_logo.py. Drawn, not an asset, so
/// it stays sharp at any size and needs no extra file.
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
    final white = Paint()..color = const Color(0xFFFFFFFF);
    for (final x in const [14.6563, 39.9688]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, 14.6563, 9.375, 34.6875), const Radius.circular(4.6875)),
        white,
      );
    }
    const a = Offset(19.3438, 19.3438);
    const b = Offset(44.6563, 44.6563);
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = NdColors.mark
        ..strokeWidth = 13.125
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      a,
      b,
      Paint()
        ..color = const Color(0xFFF2A93B)
        ..strokeWidth = 8.4375
        ..strokeCap = StrokeCap.round,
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
        Text.rich(
          TextSpan(children: [
            const TextSpan(text: 'Neo'),
            TextSpan(text: 'Desk', style: TextStyle(color: c.brand)),
          ]),
          style: NdText.heading.copyWith(color: c.ink),
        ),
      ]),
    );
  }
}
