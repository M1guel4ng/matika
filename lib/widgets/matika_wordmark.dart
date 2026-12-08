import 'package:material_ui/material_ui.dart';
import 'package:matika/theme/matika_theme.dart';

/// Logotipo tipográfico "Matika" azul con contorno dorado, como en las pantallas.
class MatikaWordmark extends StatelessWidget {
  const MatikaWordmark({
    super.key,
    this.fontSize = 36,
    this.strokeWidth = 5,
  });

  final double fontSize;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final TextStyle baseStyle = TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w900,
      letterSpacing: 0.4,
      height: 1.05,
    );

    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Text(
          'Matika',
          style: baseStyle.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = strokeWidth
              ..strokeJoin = StrokeJoin.round
              ..color = MatikaColors.brandGold,
          ),
        ),
        Text(
          'Matika',
          style: baseStyle.copyWith(
            color: MatikaColors.brandBlue,
          ),
        ),
      ],
    );
  }
}
