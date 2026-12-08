import 'package:material_ui/material_ui.dart';
import 'package:matika/models/math_models.dart';
import 'package:matika/theme/matika_theme.dart';

/// Tarjeta blanca central que renderiza expresiones matemáticas (ecuaciones,
/// límites en fracción e integrales) con tipografía clara.
class MathExpressionCard extends StatelessWidget {
  const MathExpressionCard({
    super.key,
    required this.expression,
  });

  final MathExpressionData expression;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 160, minHeight: 74),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE5E2D3)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: switch (expression.type) {
        MathExpressionType.equation => Text(
            expression.mainText,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w500,
              color: MatikaColors.textDark,
              letterSpacing: 0.3,
            ),
          ),
        MathExpressionType.limitFraction => Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Text(
                    'lim',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                      color: MatikaColors.textDark,
                    ),
                  ),
                  Text(
                    expression.limitTarget ?? '',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: MatikaColors.textDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              IntrinsicWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      expression.numerator ?? '',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w500,
                        color: MatikaColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 1.8,
                      color: MatikaColors.textDark,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      expression.denominator ?? '',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w500,
                        color: MatikaColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        MathExpressionType.integral => Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              const Text(
                '∫',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w400,
                  height: 1.0,
                  color: MatikaColors.textDark,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  expression.integrand ?? '',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: MatikaColors.textDark,
                  ),
                ),
              ),
            ],
          ),
      },
    );
  }
}
