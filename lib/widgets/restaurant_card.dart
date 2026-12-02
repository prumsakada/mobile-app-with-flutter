import 'package:flutter/material.dart';

import '../../data/sample_data.dart';
import '../../models/food_models.dart';
import '../../theme/app_theme.dart';
import 'ui_kit.dart';

class RestaurantRailCard extends StatelessWidget {
  const RestaurantRailCard({
    super.key,
    required this.restaurant,
    required this.onTap,
    this.width = 244,
  });

  final Restaurant restaurant;
  final VoidCallback onTap;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.97,
      child: Container(
        width: width,
        decoration: cardDecoration(radius: 20),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 118,
                  width: double.infinity,
                  child: FoodImage(restaurant.image),
                ),
                Positioned(
                  top: 9,
                  left: 9,
                  child: _PromoBadge(label: restaurant.promo ?? 'Yummy pick'),
                ),
                Positioned(
                  top: 9,
                  right: 9,
                  child: RatingPill(rating: restaurant.rating, light: true),
                ),
                Positioned(
                  bottom: 8,
                  left: 9,
                  child: PillChip(
                    label: restaurant.deliveryLabel,
                    icon: Icons.schedule_rounded,
                    fontSize: 9.5,
                    background: Colors.white.withValues(alpha: 0.94),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    restaurant.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${restaurant.cuisine} · ${restaurant.priceLevel}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: AppColors.inkSoft,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        restaurant.freeDelivery
                            ? Icons.electric_bike_rounded
                            : Icons.delivery_dining_rounded,
                        size: 13,
                        color: restaurant.freeDelivery
                            ? AppColors.mint
                            : AppColors.inkSoft,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        restaurant.deliveryFeeLabel,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: restaurant.freeDelivery
                              ? AppColors.mint
                              : AppColors.ink,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${restaurant.distanceKm} km',
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromoBadge extends StatelessWidget {
  const _PromoBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.brandBright, AppColors.brand],
        ),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: AppColors.brand.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.local_offer_rounded, size: 9.5, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class RestaurantListCard extends StatelessWidget {
  const RestaurantListCard({
    super.key,
    required this.restaurant,
    required this.onTap,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  final Restaurant restaurant;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.985,
      child: Container(
        decoration: cardDecoration(),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 138,
                  width: double.infinity,
                  child: FoodImage(restaurant.image),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: _PromoBadge(label: restaurant.promo ?? 'Yummy pick'),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: _FavoriteButton(
                    active: isFavorite,
                    onTap: onToggleFavorite,
                  ),
                ),
                Positioned(
                  left: 12,
                  bottom: 10,
                  right: 12,
                  child: Row(
                    children: [
                      RatingPill(
                        rating: restaurant.rating,
                        reviews: restaurant.reviews,
                        light: true,
                      ),
                      const SizedBox(width: 6),
                      PillChip(
                        label: restaurant.deliveryLabel,
                        icon: Icons.schedule_rounded,
                        fontSize: 9.5,
                        background: Colors.white.withValues(alpha: 0.94),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          restaurant.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.3,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: AppColors.inkSoft,
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${restaurant.cuisine} · ${restaurant.priceLevel} · ${restaurant.distanceKm} km',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.inkSoft,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Divider(height: 1),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: restaurant.freeDelivery
                              ? AppColors.mintSoft
                              : AppColors.brandSoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          restaurant.freeDelivery
                              ? Icons.electric_bike_rounded
                              : Icons.delivery_dining_rounded,
                          size: 14,
                          color: restaurant.freeDelivery
                              ? AppColors.mint
                              : AppColors.brand,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          restaurant.deliveryFeeLabel,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: restaurant.freeDelivery
                                ? AppColors.mint
                                : AppColors.ink,
                          ),
                        ),
                      ),
                      Text(
                        'Min ${baht(restaurant.minOrder.toDouble())}',
                        style: const TextStyle(
                          fontSize: 10.5,
                          color: AppColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({required this.active, required this.onTap});

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.94),
          shape: BoxShape.circle,
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: Icon(
            active ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            key: ValueKey(active),
            size: 16,
            color: active ? AppColors.brand : AppColors.ink,
          ),
        ),
      ),
    );
  }
}

class DishRailCard extends StatelessWidget {
  const DishRailCard({
    super.key,
    required this.dish,
    required this.onTap,
    this.quantity = 0,
    this.onQuickAdd,
  });

  final Dish dish;
  final VoidCallback onTap;
  final int quantity;
  final VoidCallback? onQuickAdd;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.97,
      child: Container(
        width: 154,
        decoration: cardDecoration(radius: 18),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                SizedBox(
                  height: 96,
                  width: double.infinity,
                  child: FoodImage(dish.image),
                ),
                Positioned(
                  left: 7,
                  bottom: 7,
                  child: RatingPill(rating: dish.rating, light: true),
                ),
                Positioned(
                  right: 7,
                  bottom: 7,
                  child: GestureDetector(
                    onTap: onQuickAdd,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        quantity > 0 ? Icons.check_rounded : Icons.add_rounded,
                        size: 17,
                        color: AppColors.brand,
                      ),
                    ),
                  ),
                ),
                if (quantity > 0)
                  Positioned(
                    top: 7,
                    right: 7,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brand,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$quantity in cart',
                        style: const TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dish.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    restaurantNameFor(dish),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 9.5,
                      color: AppColors.inkSoft,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    baht(dish.price),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.brand,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DishListTile extends StatelessWidget {
  const DishListTile({
    super.key,
    required this.dish,
    required this.onTap,
    this.quantity = 0,
    this.onAdd,
    this.onRemove,
  });

  final Dish dish;
  final VoidCallback onTap;
  final int quantity;
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.99,
      child: Container(
        decoration: cardDecoration(radius: 18),
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: SizedBox(
                width: 82,
                height: 82,
                child: FoodImage(dish.image),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    dish.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dish.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      height: 1.35,
                      color: AppColors.inkSoft,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      RatingPill(rating: dish.rating),
                      if (dish.calories != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          '${dish.calories} kcal',
                          style: const TextStyle(
                            fontSize: 9.5,
                            color: AppColors.inkSoft,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  baht(dish.price),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                if (quantity == 0)
                  GestureDetector(
                    onTap: onAdd,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brand,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'ADD',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  )
                else
                  QuantityStepper(
                    quantity: quantity,
                    compact: true,
                    onDecrease: onRemove ?? () {},
                    onIncrease: onAdd ?? () {},
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
