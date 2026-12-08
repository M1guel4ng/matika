import 'package:material_ui/material_ui.dart';
import 'package:matika/models/math_models.dart';
import 'package:matika/theme/matika_theme.dart';

/// Tarjeta reutilizable de tema matemático (pantalla Temas).
class TopicCard extends StatelessWidget {
  const TopicCard({
    super.key,
    required this.topic,
    required this.onTap,
    this.completedCount = 0,
  });

  final MathTopic topic;
  final VoidCallback onTap;
  final int completedCount;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: MatikaColors.cardBorder,
              width: 1.2,
            ),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            topic.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: MatikaColors.textDark,
                            ),
                          ),
                        ),
                        if (completedCount > 0) ...<Widget>[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: MatikaColors.correctGreenBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '✓ $completedCount',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF2D7A00),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      topic.description,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.28,
                        color: Color(0xFF3F3F46),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              TopicIllustration(type: topic.illustration),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ilustración vectorial compacta asociada a cada tema del temario.
class TopicIllustration extends StatelessWidget {
  const TopicIllustration({
    super.key,
    required this.type,
    this.size = 64,
  });

  final TopicIllustrationType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _TopicIllustrationPainter(type),
      ),
    );
  }
}

class _TopicIllustrationPainter extends CustomPainter {
  const _TopicIllustrationPainter(this.type);

  final TopicIllustrationType type;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    switch (type) {
      case TopicIllustrationType.arithmetic:
        _drawBookStack(canvas, w, h);
      case TopicIllustrationType.algebra:
        _drawChalkboard(canvas, w, h, 'x+y');
      case TopicIllustrationType.functions:
        _drawMappingDiagram(canvas, w, h);
      case TopicIllustrationType.trigonometry:
        _drawRightTriangle(canvas, w, h);
      case TopicIllustrationType.precalculus:
        _drawCoordinateLine(canvas, w, h);
      case TopicIllustrationType.differentialCalculus:
        _drawDifferentialBoard(canvas, w, h);
      case TopicIllustrationType.integralCalculus:
        _drawIntegralArea(canvas, w, h);
    }
  }

  void _drawBookStack(Canvas canvas, double w, double h) {
    final List<Color> colors = <Color>[
      const Color(0xFF3B82F6),
      const Color(0xFF10B981),
      const Color(0xFFF59E0B),
    ];
    for (int i = 0; i < 3; i++) {
      final double top = h * (0.62 - i * 0.19);
      final RRect book = RRect.fromRectAndRadius(
        Rect.fromLTWH(w * (0.14 + i * 0.04), top, w * 0.68, h * 0.18),
        const Radius.circular(4),
      );
      canvas.drawRRect(book, Paint()..color = colors[i]);
      canvas.drawRRect(
        book,
        Paint()
          ..color = Colors.black87
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }
    _paintText(canvas, '+ − ×', Offset(w * 0.22, h * 0.06), 11, FontWeight.w800,
        const Color(0xFF1E3A8A));
  }

  void _drawChalkboard(Canvas canvas, double w, double h, String formula) {
    final RRect frame = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * 0.14, w * 0.84, h * 0.68),
      const Radius.circular(6),
    );
    canvas.drawRRect(frame, Paint()..color = const Color(0xFF1E3A5F));
    canvas.drawRRect(
      frame,
      Paint()
        ..color = const Color(0xFF92400E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );
    _paintText(
      canvas,
      formula,
      Offset(w * 0.26, h * 0.36),
      13,
      FontWeight.w700,
      Colors.white,
    );
  }

  void _drawMappingDiagram(Canvas canvas, double w, double h) {
    final Rect leftOval = Rect.fromLTWH(w * 0.08, h * 0.16, w * 0.34, h * 0.68);
    final Rect rightOval = Rect.fromLTWH(w * 0.58, h * 0.16, w * 0.34, h * 0.68);
    canvas.drawOval(leftOval, Paint()..color = const Color(0xFFFCA5A5));
    canvas.drawOval(rightOval, Paint()..color = const Color(0xFFFDE047));
    final Paint stroke = Paint()
      ..color = Colors.black87
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawOval(leftOval, stroke);
    canvas.drawOval(rightOval, stroke);

    final Paint arrowPaint = Paint()
      ..color = const Color(0xFF2563EB)
      ..strokeWidth = 1.8;
    canvas.drawLine(Offset(w * 0.30, h * 0.36), Offset(w * 0.68, h * 0.36), arrowPaint);
    canvas.drawLine(Offset(w * 0.30, h * 0.60), Offset(w * 0.68, h * 0.54), arrowPaint);
  }

  void _drawRightTriangle(Canvas canvas, double w, double h) {
    final Path tri = Path()
      ..moveTo(w * 0.16, h * 0.80)
      ..lineTo(w * 0.84, h * 0.80)
      ..lineTo(w * 0.16, h * 0.16)
      ..close();
    canvas.drawPath(tri, Paint()..color = const Color(0xFFFACC15));
    canvas.drawPath(
      tri,
      Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
    canvas.drawArc(
      Rect.fromCenter(center: Offset(w * 0.16, h * 0.80), width: w * 0.36, height: h * 0.36),
      -1.57,
      1.57,
      false,
      Paint()
        ..color = const Color(0xFF2563EB)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
  }

  void _drawCoordinateLine(Canvas canvas, double w, double h) {
    final Paint gridPaint = Paint()
      ..color = const Color(0xFFD1D5DB)
      ..strokeWidth = 1;
    for (int i = 1; i <= 4; i++) {
      final double pos = i * 0.2;
      canvas.drawLine(Offset(w * pos, h * 0.1), Offset(w * pos, h * 0.9), gridPaint);
      canvas.drawLine(Offset(w * 0.1, h * pos), Offset(w * 0.9, h * pos), gridPaint);
    }
    final Paint axisPaint = Paint()
      ..color = Colors.black87
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset(w * 0.5, h * 0.08), Offset(w * 0.5, h * 0.92), axisPaint);
    canvas.drawLine(Offset(w * 0.08, h * 0.5), Offset(w * 0.92, h * 0.5), axisPaint);

    final Path curve = Path()
      ..moveTo(w * 0.14, h * 0.82)
      ..quadraticBezierTo(w * 0.45, h * 0.52, w * 0.86, h * 0.16);
    canvas.drawPath(
      curve,
      Paint()
        ..color = const Color(0xFF10B981)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
  }

  void _drawDifferentialBoard(Canvas canvas, double w, double h) {
    _drawChalkboard(canvas, w, h, "f'(x)");
    canvas.drawCircle(
      Offset(w * 0.75, h * 0.72),
      w * 0.12,
      Paint()..color = const Color(0xFFF59E0B),
    );
  }

  void _drawIntegralArea(Canvas canvas, double w, double h) {
    final Path area = Path()
      ..moveTo(w * 0.18, h * 0.78)
      ..lineTo(w * 0.18, h * 0.42)
      ..cubicTo(w * 0.36, h * 0.14, w * 0.56, h * 0.56, w * 0.78, h * 0.26)
      ..lineTo(w * 0.78, h * 0.78)
      ..close();
    canvas.drawPath(area, Paint()..color = const Color(0xFF2563EB));
    final Paint axisPaint = Paint()
      ..color = Colors.black87
      ..strokeWidth = 1.8;
    canvas.drawLine(Offset(w * 0.12, h * 0.78), Offset(w * 0.88, h * 0.78), axisPaint);
    canvas.drawLine(Offset(w * 0.18, h * 0.12), Offset(w * 0.18, h * 0.84), axisPaint);
  }

  void _paintText(
    Canvas canvas,
    String text,
    Offset offset,
    double fontSize,
    FontWeight weight,
    Color color,
  ) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: weight,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _TopicIllustrationPainter oldDelegate) {
    return oldDelegate.type != type;
  }
}
