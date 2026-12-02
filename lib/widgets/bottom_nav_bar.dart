import 'package:flutter/material.dart';

import '../../models/food_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import 'ui_kit.dart';

export '../../models/food_models.dart' show NavTab;

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.current,
    required this.onSelect,
    required this.onOpenCart,
  });

  final NavTab current;
  final ValueChanged<NavTab> onSelect;
  final VoidCallback onOpenCart;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final count = state.itemCount;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 260),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            return SizeTransition(
              sizeFactor: animation,
              alignment: AlignmentDirectional.topStart,
              child: FadeTransition(opacity: animation, child: child),
            );
          },
          child: count == 0
              ? const SizedBox.shrink()
              : Padding(
                  key: const ValueKey('cart-bar'),
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: _CartBar(
                    count: count,
                    total: state.total,
                    onTap: onOpenCart,
                  ),
                ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.07),
                blurRadius: 22,
                offset: const Offset(0, -6),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(6, 8, 6, 4),
              child: Row(
                children: [
                  _NavItem(
                    icon: Icons.home_rounded,
                    label: 'Home',
                    tab: NavTab.home,
                    current: current,
                    onTap: onSelect,
                  ),
                  _NavItem(
                    icon: Icons.local_offer_rounded,
                    label: 'Offers',
                    tab: NavTab.offers,
                    current: current,
                    onTap: onSelect,
                  ),
                  _NavItem(
                    icon: Icons.favorite_rounded,
                    label: 'Saved',
                    tab: NavTab.favorites,
                    current: current,
                    onTap: onSelect,
                    badge: state.favouriteCount,
                  ),
                  _NavItem(
                    icon: Icons.receipt_long_rounded,
                    label: 'Orders',
                    tab: NavTab.orders,
                    current: current,
                    onTap: onSelect,
                  ),
                  _NavItem(
                    icon: Icons.person_rounded,
                    label: 'Account',
                    tab: NavTab.profile,
                    current: current,
                    onTap: onSelect,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CartBar extends StatelessWidget {
  const _CartBar({
    required this.count,
    required this.total,
    required this.onTap,
  });

  final int count;
  final double total;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.98,
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.brandBright, AppColors.brand],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.brand.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Center(
                child: Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'View your basket',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Free delivery over ฿300',
                    style: TextStyle(fontSize: 9.5, color: Color(0xCCFFFFFF)),
                  ),
                ],
              ),
            ),
            Text(
              baht(total),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Colors.white,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.tab,
    required this.current,
    required this.onTap,
    this.badge = 0,
  });

  final IconData icon;
  final String label;
  final NavTab tab;
  final NavTab current;
  final ValueChanged<NavTab> onTap;
  final int badge;

  @override
  Widget build(BuildContext context) {
    final selected = tab == current;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(tab),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.brandSoft : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color: selected ? AppColors.brand : AppColors.inkSoft,
                  ),
                ),
                if (badge > 0)
                  Positioned(
                    top: -2,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      constraints: const BoxConstraints(minWidth: 14),
                      decoration: BoxDecoration(
                        color: AppColors.brand,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white, width: 1.2),
                      ),
                      child: Text(
                        '$badge',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 8,
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.brand : AppColors.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
