import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/sample_data.dart';
import '../models/food_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/restaurant_card.dart';
import '../widgets/sheets/cart_sheet.dart';
import '../widgets/sheets/dish_sheet.dart';
import '../widgets/ui_kit.dart';

class RestaurantPage extends StatefulWidget {
  const RestaurantPage({super.key, required this.restaurantId});

  final String restaurantId;

  @override
  State<RestaurantPage> createState() => _RestaurantPageState();
}

class _RestaurantPageState extends State<RestaurantPage> {
  final ScrollController _scroll = ScrollController();
  double _offset = 0;

  Restaurant? get _restaurant => restaurantById(widget.restaurantId);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.offset != _offset) {
        setState(() => _offset = _scroll.offset);
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final restaurant = _restaurant;
    if (restaurant == null) {
      return const Scaffold(body: Center(child: Text('Restaurant not found')));
    }

    final state = AppScope.of(context);
    final menu = dishesForRestaurant(restaurant.id);
    final collapse = (_offset / 180).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        controller: _scroll,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 220,
            backgroundColor: AppColors.brand,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leadingWidth: 56,
            leading: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Center(
                child: RoundIconButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  iconSize: 15,
                  size: 36,
                  background: Colors.white.withValues(alpha: 0.22),
                  color: Colors.white,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            title: Opacity(
              opacity: collapse,
              child: Text(
                restaurant.name,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            actions: [
              RoundIconButton(
                icon: state.isFavorite(restaurant.id)
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                iconSize: 17,
                size: 36,
                background: Colors.white.withValues(alpha: 0.22),
                color: Colors.white,
                onTap: () {
                  HapticFeedback.selectionClick();
                  state.toggleFavorite(restaurant.id);
                },
              ),
              const SizedBox(width: 8),
              RoundIconButton(
                icon: Icons.shopping_basket_rounded,
                iconSize: 16,
                size: 36,
                background: Colors.white.withValues(alpha: 0.22),
                color: Colors.white,
                badge: state.itemCount > 0,
                onTap: () => showCartSheet(context),
              ),
              const SizedBox(width: 14),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  FoodImage(restaurant.image),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x8C000000),
                          Color(0x00000000),
                          Color(0xCC000000),
                        ],
                        stops: [0, 0.45, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            PillChip(
                              label: restaurant.promo ?? 'Yummy pick',
                              icon: Icons.local_offer_rounded,
                              background: AppColors.brand,
                              color: Colors.white,
                              fontSize: 9.5,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                            ),
                            const SizedBox(width: 6),
                            if (restaurant.freeDelivery)
                              PillChip(
                                label: 'Free delivery',
                                background: AppColors.mint,
                                color: Colors.white,
                                fontSize: 9.5,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 5,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          restaurant.name,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${restaurant.cuisine} · ${restaurant.priceLevel}',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -14),
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                decoration: const BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: cardDecoration(radius: 18),
                  child: Row(
                    children: [
                      _Stat(
                        value: restaurant.rating.toStringAsFixed(1),
                        label: '${compactCount(restaurant.reviews)} ratings',
                        icon: Icons.star_rounded,
                        color: AppColors.amber,
                      ),
                      const _StatDivider(),
                      _Stat(
                        value: restaurant.deliveryLabel,
                        label: 'delivery time',
                        icon: Icons.schedule_rounded,
                        color: AppColors.brand,
                      ),
                      const _StatDivider(),
                      _Stat(
                        value: restaurant.deliveryFeeLabel,
                        label: 'to your door',
                        icon: Icons.delivery_dining_rounded,
                        color: AppColors.mint,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 13,
                    color: AppColors.inkSoft,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${restaurant.distanceKm} km away · Min order ${baht(restaurant.minOrder.toDouble())}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ),
                  Text(
                    'Open · closes 11 PM',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mint.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: SectionHeader(
                title: 'Menu',
                subtitle: '${menu.length} dishes · freshly prepared',
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            sliver: SliverList.separated(
              itemCount: menu.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final dish = menu[index];
                return DishListTile(
                  dish: dish,
                  quantity: state.quantityOf(dish.id),
                  onTap: () => showDishSheet(context, dish),
                  onAdd: () => addToCart(context, dish),
                  onRemove: () => state.remove(dish.id),
                );
              },
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.lavenderSoft,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.eco_rounded,
                      size: 18,
                      color: AppColors.lavender,
                    ),
                    SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'This kitchen packs every order in recyclable containers.',
                        style: TextStyle(
                          fontSize: 10.5,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                          color: AppColors.lavender,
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
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: AppColors.ink.withValues(alpha: 0.06),
                blurRadius: 16,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      state.itemCount == 0
                          ? 'Start your order'
                          : '${state.itemCount} items in basket',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      state.itemCount == 0
                          ? 'Add dishes to see totals'
                          : 'Total ${baht(state.total)}',
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => showCartSheet(context),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.brandBright, AppColors.brand],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Text(
                    'View basket',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 13, color: color),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 9, color: AppColors.inkSoft),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 24, color: AppColors.line);
  }
}
