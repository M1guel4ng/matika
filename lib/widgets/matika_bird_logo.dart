import 'package:material_ui/material_ui.dart';
import 'package:matika/theme/matika_theme.dart';

/// Mascota vectorial de Matika dibujada con [CustomPainter] para mantener
/// fondo transparente y nitidez en cualquier tamaño.
class MatikaBirdLogo extends StatelessWidget {
  const MatikaBirdLogo({
    super.key,
    this.size = 72,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.86,
      child: CustomPaint(
        painter: _MatikaBirdPainter(),
      ),
    );
  }
}

class _MatikaBirdPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double strokeWidth = (w * 0.045).clamp(1.6, 4.5);

    final Paint outlinePaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final Paint headPaint = Paint()
      ..color = MatikaColors.birdBrown
      ..style = PaintingStyle.fill;

    final Paint beakPaint = Paint()
      ..color = MatikaColors.birdBeak
      ..style = PaintingStyle.fill;

    // Silueta de la cabeza y cuello con mechones posteriores
    final Path headPath = Path()
      ..moveTo(w * 0.34, h * 0.36)
      ..cubicTo(w * 0.38, h * 0.08, w * 0.66, h * 0.05, w * 0.80, h * 0.14)
      ..lineTo(w * 0.89, h * 0.08)
      ..lineTo(w * 0.84, h * 0.18)
      ..lineTo(w * 0.94, h * 0.16)
      ..lineTo(w * 0.86, h * 0.25)
      ..lineTo(w * 0.93, h * 0.28)
      ..lineTo(w * 0.87, h * 0.35)
      ..cubicTo(w * 0.96, h * 0.54, w * 0.96, h * 0.72, w * 0.94, h * 0.82)
      ..cubicTo(w * 0.78, h * 0.95, w * 0.42, h * 0.95, w * 0.29, h * 0.83)
      ..cubicTo(w * 0.24, h * 0.72, w * 0.32, h * 0.62, w * 0.32, h * 0.50)
      ..close();

    // Pico curvo apuntando hacia la izquierda
    final Path beakPath = Path()
      ..moveTo(w * 0.36, h * 0.37)
      ..cubicTo(w * 0.22, h * 0.33, w * 0.08, h * 0.38, w * 0.04, h * 0.49)
      ..cubicTo(w * 0.12, h * 0.49, w * 0.24, h * 0.54, w * 0.36, h * 0.48)
      ..cubicTo(w * 0.39, h * 0.44, w * 0.39, h * 0.40, w * 0.36, h * 0.37)
      ..close();

    // Línea interior del pico
    final Path beakSplit = Path()
      ..moveTo(w * 0.06, h * 0.48)
      ..quadraticBezierTo(w * 0.22, h * 0.44, w * 0.36, h * 0.44);

    canvas.drawPath(headPath, headPaint);
    canvas.drawPath(headPath, outlinePaint);

    canvas.drawPath(beakPath, beakPaint);
    canvas.drawPath(beakPath, outlinePaint);
    canvas.drawPath(beakSplit, outlinePaint);

    // Ojo: anillo azul y pupila negra
    final Offset eyeCenter = Offset(w * 0.56, h * 0.37);
    final double irisRadius = w * 0.125;
    final double pupilRadius = w * 0.082;

    canvas.drawCircle(
      eyeCenter,
      irisRadius,
      Paint()..color = MatikaColors.birdIrisBlue,
    );
    canvas.drawCircle(
      eyeCenter,
      pupilRadius,
      Paint()..color = Colors.black,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
