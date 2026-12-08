import 'package:material_ui/material_ui.dart';
import 'package:matika/theme/matika_theme.dart';

/// Barra de navegación inferior azul con 4 secciones y botón central "+".
class MatikaBottomNavBar extends StatelessWidget {
  const MatikaBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    required this.onCenterFabPressed,
  });

  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onCenterFabPressed;

  @override
  Widget build(BuildContext context) {
    final double bottomPadding = MediaQuery.of(context).padding.bottom;

    return SizedBox(
      height: 76 + bottomPadding,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: <Widget>[
          Container(
            height: 58 + bottomPadding,
            padding: EdgeInsets.only(bottom: bottomPadding),
            decoration: const BoxDecoration(
              color: MatikaColors.bottomBarBlue,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Color(0x26000000),
                  blurRadius: 8,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: <Widget>[
                _NavIconButton(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home,
                  tooltip: 'Inicio',
                  selected: currentIndex == 0,
                  onTap: () => onTabSelected(0),
                ),
                _NavIconButton(
                  icon: Icons.menu_book_outlined,
                  activeIcon: Icons.menu_book,
                  tooltip: 'Temas',
                  selected: currentIndex == 1,
                  onTap: () => onTabSelected(1),
                ),
                const SizedBox(width: 56),
                _NavIconButton(
                  icon: Icons.star_outline,
                  activeIcon: Icons.star,
                  tooltip: 'Desafíos',
                  selected: currentIndex == 2,
                  onTap: () => onTabSelected(2),
                ),
                _NavIconButton(
                  icon: Icons.person_outline,
                  activeIcon: Icons.person,
                  tooltip: 'Perfil',
                  selected: currentIndex == 3,
                  onTap: () => onTabSelected(3),
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onCenterFabPressed,
                customBorder: const CircleBorder(),
                child: Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: MatikaColors.purpleFab,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 2.5,
                    ),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.add,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavIconButton extends StatelessWidget {
  const _NavIconButton({
    required this.icon,
    required this.activeIcon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      icon: Icon(
        selected ? activeIcon : icon,
        color: selected ? MatikaColors.brandGold : Colors.white,
        size: 27,
      ),
    );
  }
}
