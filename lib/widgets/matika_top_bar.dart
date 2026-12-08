import 'package:material_ui/material_ui.dart';
import 'package:matika/theme/matika_theme.dart';
import 'package:matika/widgets/matika_bird_logo.dart';
import 'package:matika/widgets/matika_wordmark.dart';

/// Barra superior azul presente en Inicio, Temas y vistas principales.
class MatikaTopBar extends StatelessWidget implements PreferredSizeWidget {
  const MatikaTopBar({
    super.key,
    required this.onMenuTap,
    required this.onNotificationsTap,
  });

  final VoidCallback onMenuTap;
  final VoidCallback onNotificationsTap;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: MatikaColors.topBarBlue,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      leading: IconButton(
        onPressed: onMenuTap,
        tooltip: 'Menú',
        icon: const Icon(
          Icons.menu,
          color: Colors.black87,
          size: 28,
        ),
      ),
      title: const Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          MatikaWordmark(fontSize: 25, strokeWidth: 4),
          SizedBox(width: 8),
          MatikaBirdLogo(size: 34),
        ],
      ),
      actions: <Widget>[
        IconButton(
          onPressed: onNotificationsTap,
          tooltip: 'Notificaciones',
          icon: const Icon(
            Icons.notifications,
            color: Color(0xFF1E293B),
            size: 24,
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }
}
