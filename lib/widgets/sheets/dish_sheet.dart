import 'package:flutter/material.dart';

import '../../data/sample_data.dart';
import '../../models/food_models.dart';
import '../../theme/app_theme.dart';
import '../ui_kit.dart';

Future<void> showDishSheet(BuildContext context, Dish dish) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: const BoxConstraints(maxWidth: 520),
    builder: (context) => _DishSheet(dish: dish),
  );
}

class _DishSheet extends StatefulWidget {
  const _DishSheet({required this.dish});

  final Dish dish;

  @override
  State<_DishSheet> createState() => _DishSheetState();
}

class _DishSheetState extends State<_DishSheet> {
  int _quantity = 1;
  final Set<String> _extras = <String>{};

  static const _extraOptions = [
    DishExtra(label: 'Extra cheese', price: 25.0),
    DishExtra(label: 'Spicy sauce', price: 15.0),
    DishExtra(label: 'No onions', price: 0.0),
  ];

  List<DishExtra> get _selectedExtras =>
      _extraOptions.where((option) => _extras.contains(option.label)).toList();

  double get _extrasTotal =>
      _selectedExtras.fold(0, (sum, option) => sum + option.price);

  double get _lineTotal => (widget.dish.price + _extrasTotal) * _quantity;

  @override
  Widget build(BuildContext context) {
    final dish = widget.dish;
    final restaurant = restaurantById(dish.restaurantId);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.zero,
                  children: [
                    Stack(
                      children: [
                        SizedBox(
                          height: 196,
                          width: double.infinity,
                          child: FoodImage(dish.image),
                        ),
                        Positioned(
                          top: 10,
                          left: 14,
                          right: 14,
                          child: Row(
                            children: [
                              RoundIconButton(
                                icon: Icons.close_rounded,
                                size: 34,
                                iconSize: 18,
                                background: Colors.white.withValues(
                                  alpha: 0.92,
                                ),
                                onTap: () => Navigator.of(context).pop(),
                              ),
                              const Spacer(),
                              RoundIconButton(
                                icon: Icons.share_rounded,
                                size: 34,
                                iconSize: 16,
                                background: Colors.white.withValues(
                                  alpha: 0.92,
                                ),
                                onTap: () => showInfoSnack(
                                  context,
                                  'Sharing ${dish.name} (demo)',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  dish.name,
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.5,
                                    color: AppColors.ink,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              RatingPill(rating: dish.rating),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            restaurant?.name ?? 'Yummy kitchen',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.brand,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            dish.description,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.55,
                              color: AppColors.inkSoft,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _MetaTile(
                                icon: Icons.schedule_rounded,
                                label:
                                    '${restaurant?.deliveryMin ?? 20}-${restaurant?.deliveryMax ?? 30} min',
                              ),
                              _MetaTile(
                                icon: Icons.local_fire_department_rounded,
                                label: '${dish.calories ?? 450} kcal',
                              ),
                              _MetaTile(
                                icon: Icons.star_rounded,
                                label:
                                    '${compactCount(restaurant?.reviews ?? 320)} reviews',
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Customise your order',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ..._extraOptions.map((option) {
                            final checked = _extras.contains(option.label);
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  if (!checked) {
                                    _extras.add(option.label);
                                  } else {
                                    _extras.remove(option.label);
                                  }
                                });
                              },
                              behavior: HitTestBehavior.opaque,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 7,
                                ),
                                child: Row(
                                  children: [
                                    AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 160,
                                      ),
                                      width: 20,
                                      height: 20,
                                      decoration: BoxDecoration(
                                        color: checked
                                            ? AppColors.brand
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: checked
                                              ? AppColors.brand
                                              : AppColors.line,
                                          width: 1.4,
                                        ),
                                      ),
                                      child: checked
                                          ? const Icon(
                                              Icons.check_rounded,
                                              size: 14,
                                              color: Colors.white,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        option.label,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      option.price == 0
                                          ? 'Free'
                                          : '+${baht(option.price)}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: option.price == 0
                                            ? AppColors.mint
                                            : AppColors.inkSoft,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }),
                          const SizedBox(height: 60),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.ink.withValues(alpha: 0.06),
                      blurRadius: 18,
                      offset: const Offset(0, -6),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                    child: Row(
                      children: [
                        QuantityStepper(
                          quantity: _quantity,
                          onDecrease: () => setState(
                            () => _quantity = _quantity > 1 ? _quantity - 1 : 1,
                          ),
                          onIncrease: () => setState(() => _quantity++),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              addToCart(
                                context,
                                dish,
                                quantity: _quantity,
                                extras: _selectedExtras,
                              );
                              Navigator.of(context).pop();
                            },
                            behavior: HitTestBehavior.opaque,
                            child: Container(
                              height: 50,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.brandBright,
                                    AppColors.brand,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.shopping_basket_rounded,
                                    size: 17,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    'Add · ${baht(_lineTotal)}',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetaTile extends StatelessWidget {
  const _MetaTile({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.inkSoft),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
              color: AppColors.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}
