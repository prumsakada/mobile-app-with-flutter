import 'package:flutter/material.dart';

import '../../models/food_models.dart';
import '../../state/app_state.dart';
import '../../theme/app_theme.dart';
import '../ui_kit.dart';

export '../../models/food_models.dart' show DeliveryMode;

class LandingHeader extends StatelessWidget {
  const LandingHeader({
    super.key,
    required this.mode,
    required this.onModeChanged,
    required this.onOpenSearch,
    required this.onOpenAddresses,
    required this.onOpenCart,
    required this.onOpenFilters,
  });

  final DeliveryMode mode;
  final ValueChanged<DeliveryMode> onModeChanged;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenAddresses;
  final VoidCallback onOpenCart;
  final VoidCallback onOpenFilters;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final address = state.selectedAddress;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.brandBright, AppColors.brand, Color(0xFFA50A4E)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -60,
            right: -30,
            child: _Glow(size: 170, opacity: 0.18),
          ),
          Positioned(
            bottom: -70,
            left: -40,
            child: _Glow(size: 150, opacity: 0.12),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: onOpenAddresses,
                          behavior: HitTestBehavior.opaque,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_rounded,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    mode == DeliveryMode.delivery
                                        ? 'DELIVER TO'
                                        : 'PICK UP FROM',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1.3,
                                      color: Colors.white.withValues(
                                        alpha: 0.8,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      address.label,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                address.detail,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: Colors.white.withValues(alpha: 0.72),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      RoundIconButton(
                        icon: Icons.notifications_none_rounded,
                        background: Colors.white.withValues(alpha: 0.16),
                        color: Colors.white,
                        badge: true,
                        size: 38,
                        onTap: () => showInfoSnack(
                          context,
                          'You are all caught up. No new notifications.',
                        ),
                      ),
                      const SizedBox(width: 10),
                      _CartHeaderButton(
                        count: state.itemCount,
                        onTap: onOpenCart,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: onOpenSearch,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.10),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.search_rounded,
                            size: 21,
                            color: AppColors.inkSoft,
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              'Search restaurants, dishes...',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.inkSoft.withValues(alpha: 0.9),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 22,
                            color: AppColors.line,
                          ),
                          const SizedBox(width: 10),
                          GestureDetector(
                            onTap: onOpenFilters,
                            behavior: HitTestBehavior.opaque,
                            child: const Icon(
                              Icons.tune_rounded,
                              size: 20,
                              color: AppColors.brand,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _ModeSwitch(mode: mode, onChanged: onModeChanged),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.mode, required this.onChanged});

  final DeliveryMode mode;
  final ValueChanged<DeliveryMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              _ModeTab(
                label: 'Delivery',
                icon: Icons.delivery_dining_rounded,
                selected: mode == DeliveryMode.delivery,
                onTap: () => onChanged(DeliveryMode.delivery),
              ),
              _ModeTab(
                label: 'Pickup',
                icon: Icons.shopping_bag_outlined,
                selected: mode == DeliveryMode.pickup,
                onTap: () => onChanged(DeliveryMode.pickup),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    size: 13,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    mode == DeliveryMode.delivery
                        ? '25-35 min'
                        : 'Ready in 15 min',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.9),
                    ),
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

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 15,
              color: selected ? AppColors.brand : Colors.white,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.brand : Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartHeaderButton extends StatelessWidget {
  const _CartHeaderButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          shape: BoxShape.circle,
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            const Icon(
              Icons.shopping_basket_rounded,
              size: 19,
              color: Colors.white,
            ),
            if (count > 0)
              Positioned(
                top: -3,
                right: -4,
                child: AnimatedScale(
                  scale: 1,
                  duration: const Duration(milliseconds: 220),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1.5,
                    ),
                    constraints: const BoxConstraints(minWidth: 17),
                    decoration: BoxDecoration(
                      color: AppColors.amber,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.brand, width: 1.4),
                    ),
                    child: Text(
                      count > 9 ? '9+' : '$count',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 9,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: opacity),
        ),
      ),
    );
  }
}
