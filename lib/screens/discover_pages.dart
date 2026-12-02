import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/sample_data.dart';
import '../models/food_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/restaurant_card.dart';
import '../widgets/sheets/address_sheet.dart';
import '../widgets/sheets/dish_sheet.dart';
import '../widgets/ui_kit.dart';

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({
    super.key,
    required this.tab,
    required this.onOpenRestaurant,
    required this.onOpenCart,
    required this.onGoHome,
  });

  final NavTab tab;
  final ValueChanged<Restaurant> onOpenRestaurant;
  final VoidCallback onOpenCart;
  final VoidCallback onGoHome;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    return switch (tab) {
      NavTab.offers => _OffersPage(
        onOpenRestaurant: onOpenRestaurant,
        onOpenCart: onOpenCart,
      ),
      NavTab.favorites => _FavoritesPage(
        onOpenRestaurant: onOpenRestaurant,
        onOpenCart: onOpenCart,
        onGoHome: onGoHome,
      ),
      NavTab.orders => _OrdersPage(
        itemCount: state.itemCount,
        activeOrder: state.activeOrder,
        placedPastOrders: state.placedPastOrders,
        onOpenCart: onOpenCart,
        onGoHome: onGoHome,
      ),
      NavTab.profile => _ProfilePage(
        onOpenCart: onOpenCart,
        onGoHome: onGoHome,
      ),
      NavTab.home => const SizedBox.shrink(),
    };
  }
}

class _PageScaffold extends StatelessWidget {
  const _PageScaffold({
    required this.title,
    required this.subtitle,
    required this.child,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.9,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.inkSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ?trailing,
                ],
              ),
            ),
          ),
        ),
        child,
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }
}

class _OffersPage extends StatelessWidget {
  const _OffersPage({required this.onOpenRestaurant, required this.onOpenCart});

  final ValueChanged<Restaurant> onOpenRestaurant;
  final VoidCallback onOpenCart;

  Restaurant _restaurantForPromo(Promo promo) {
    final title = promo.title.toLowerCase();
    if (title.contains('pizza') || title.contains('feast')) {
      return restaurantById('r1') ?? restaurants.first;
    }
    if (title.contains('sweet') || title.contains('cake')) {
      return restaurantById('r5') ?? restaurants.first;
    }
    if (title.contains('coffee')) {
      return restaurantById('r7') ?? restaurants.first;
    }
    return restaurants.first;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final budgetDishes = dishes.where((dish) => dish.price <= 250).take(4);

    return _PageScaffold(
      title: 'Offers',
      subtitle: 'Deals picked for you today',
      trailing: RoundIconButton(
        icon: Icons.shopping_basket_rounded,
        size: 38,
        background: Colors.white,
        badge: state.itemCount > 0,
        onTap: onOpenCart,
      ),
      child: SliverList(
        delegate: SliverChildListDelegate([
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                ...promos.map(
                  (promo) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _OfferCard(
                      promo: promo,
                      onTap: () => onOpenRestaurant(_restaurantForPromo(promo)),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const SectionHeader(
                  title: 'Bundles under ฿250',
                  subtitle: 'Big flavour, small price',
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
          ...budgetDishes.map(
            (dish) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: DishListTile(
                dish: dish,
                quantity: state.quantityOf(dish.id),
                onTap: () => showDishSheet(context, dish),
                onAdd: () => addToCart(context, dish),
                onRemove: () => state.remove(dish.id),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: const SectionHeader(
              title: 'Restaurants with deals',
              subtitle: 'Limited time only',
            ),
          ),
          const SizedBox(height: 10),
          ...restaurants
              .where((restaurant) => restaurant.promo != null)
              .map(
                (restaurant) => Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: RestaurantRailCard(
                    restaurant: restaurant,
                    width: double.infinity,
                    onTap: () => onOpenRestaurant(restaurant),
                  ),
                ),
              ),
        ]),
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.promo, required this.onTap});

  final Promo promo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 104),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(colors: promo.colors),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            promo.tag,
                            style: const TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          promo.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          promo.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: 104,
                  height: double.infinity,
                  child: FoodImage(promo.image),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FavoritesPage extends StatelessWidget {
  const _FavoritesPage({
    required this.onOpenRestaurant,
    required this.onOpenCart,
    required this.onGoHome,
  });

  final ValueChanged<Restaurant> onOpenRestaurant;
  final VoidCallback onOpenCart;
  final VoidCallback onGoHome;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final saved = restaurants
        .where((restaurant) => state.isFavorite(restaurant.id))
        .toList();

    return _PageScaffold(
      title: 'Saved',
      subtitle:
          '${saved.length} favourite ${saved.length == 1 ? 'kitchen' : 'kitchens'}',
      trailing: RoundIconButton(
        icon: Icons.shopping_basket_rounded,
        size: 38,
        background: Colors.white,
        badge: state.itemCount > 0,
        onTap: onOpenCart,
      ),
      child: saved.isEmpty
          ? SliverFillRemaining(
              hasScrollBody: false,
              child: _EmptyState(
                icon: Icons.favorite_border_rounded,
                title: 'No favourites yet',
                message:
                    'Tap the heart on any restaurant to save it for later.',
                actionLabel: 'Explore restaurants',
                onAction: onGoHome,
              ),
            )
          : SliverList.separated(
              itemCount: saved.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final restaurant = saved[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: RestaurantListCard(
                    restaurant: restaurant,
                    isFavorite: true,
                    onToggleFavorite: () {
                      HapticFeedback.selectionClick();
                      state.toggleFavorite(restaurant.id);
                    },
                    onTap: () => onOpenRestaurant(restaurant),
                  ),
                );
              },
            ),
    );
  }
}

class _OrdersPage extends StatelessWidget {
  const _OrdersPage({
    required this.itemCount,
    required this.activeOrder,
    required this.placedPastOrders,
    required this.onOpenCart,
    required this.onGoHome,
  });

  final int itemCount;
  final OrderRecord? activeOrder;
  final List<OrderRecord> placedPastOrders;
  final VoidCallback onOpenCart;
  final VoidCallback onGoHome;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    return _PageScaffold(
      title: 'Orders',
      subtitle: 'Track and revisit your meals',
      trailing: RoundIconButton(
        icon: Icons.shopping_basket_rounded,
        size: 38,
        background: Colors.white,
        badge: itemCount > 0,
        onTap: onOpenCart,
      ),
      child: SliverList(
        delegate: SliverChildListDelegate([
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _ActiveOrderCard(
                  order: activeOrder,
                  onAdvance: state.advanceActiveOrder,
                ),
                const SizedBox(height: 16),
                const SectionHeader(
                  title: 'Past orders',
                  subtitle: 'Rate or reorder in one tap',
                ),
                const SizedBox(height: 10),
                ...placedPastOrders.map(
                  (order) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _PastOrderCard(
                      dish: order.lines.first.dish,
                      titleOverride: '${order.id} · ${order.restaurantName}',
                      subtitleOverride:
                          'Delivered · ${order.itemsSummary} · ${baht(order.total)}',
                      onReorder: () {
                        for (final line in order.lines) {
                          state.add(
                            line.dish,
                            quantity: line.quantity,
                            extras: line.extras,
                          );
                        }
                        showInfoSnack(
                          context,
                          '${order.restaurantName} items added to basket',
                        );
                      },
                    ),
                  ),
                ),
                ...orderAgainDishes
                    .take(3)
                    .map(
                      (dish) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _PastOrderCard(
                          dish: dish,
                          onReorder: () => addToCart(context, dish),
                        ),
                      ),
                    ),
                const SizedBox(height: 8),
                Pressable(
                  onTap: onGoHome,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_rounded,
                          size: 16,
                          color: AppColors.brand,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Start a new order',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.brand,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _ActiveOrderCard extends StatelessWidget {
  const _ActiveOrderCard({required this.order, required this.onAdvance});

  final OrderRecord? order;
  final VoidCallback onAdvance;

  @override
  Widget build(BuildContext context) {
    final active = order;
    if (active == null) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: cardDecoration(),
        child: Column(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(
                color: AppColors.brandSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.delivery_dining_rounded,
                color: AppColors.brand,
                size: 23,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'No active delivery',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 3),
            const Text(
              'Your next order will appear here with live tracking.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 10.5, color: AppColors.inkSoft),
            ),
          ],
        ),
      );
    }

    final onTheWay = active.status == OrderStatus.onTheWay;
    final isPickup = active.mode == DeliveryMode.pickup;
    final statusBadge = onTheWay
        ? (isPickup ? 'READY FOR PICKUP' : 'ON THE WAY')
        : 'PREPARING';
    final etaLabel = onTheWay
        ? (isPickup ? 'Ready now' : 'Arriving 8 min')
        : (isPickup ? 'Ready in 15 min' : 'Est. 20 min');
    final statusDetail = onTheWay
        ? (isPickup
              ? '${active.itemsSummary} is packed and waiting at the counter'
              : 'Courier heading to ${active.addressLabel} · ${active.itemsSummary}')
        : 'Kitchen is preparing ${active.itemsSummary}';

    return Pressable(
      onTap: onAdvance,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.ink, Color(0xFF2D2740)],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.amber,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusBadge,
                    style: const TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  active.id,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.65),
                  ),
                ),
                const Spacer(),
                Text(
                  etaLabel,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    active.restaurantName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  baht(active.total),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              statusDetail,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                color: Colors.white.withValues(alpha: 0.68),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const _StepDot(active: true, icon: Icons.receipt_long_rounded),
                _StepLine(progress: onTheWay ? 1 : 0.45),
                _StepDot(active: onTheWay, icon: Icons.restaurant_rounded),
                _StepLine(progress: onTheWay ? 0.55 : 0),
                const _StepDot(active: false, icon: Icons.home_rounded),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              onTheWay
                  ? 'Tap to mark as delivered'
                  : 'Tap to simulate courier dispatch',
              style: TextStyle(
                fontSize: 9.5,
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.active, required this.icon});

  final bool active;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: active ? AppColors.brand : Colors.white.withValues(alpha: 0.14),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        size: 13,
        color: active ? Colors.white : Colors.white.withValues(alpha: 0.5),
      ),
    );
  }
}

class _StepLine extends StatelessWidget {
  const _StepLine({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 3,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(4),
        ),
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: progress,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.brand,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }
}

class _PastOrderCard extends StatelessWidget {
  const _PastOrderCard({
    required this.dish,
    required this.onReorder,
    this.titleOverride,
    this.subtitleOverride,
  });

  final Dish dish;
  final VoidCallback onReorder;
  final String? titleOverride;
  final String? subtitleOverride;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: cardDecoration(radius: 16),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: SizedBox(
              width: 46,
              height: 46,
              child: FoodImage(dish.image),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titleOverride ?? dish.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  subtitleOverride ?? 'Delivered · ${restaurantNameFor(dish)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: AppColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onReorder,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.brandSoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Reorder',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brand,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage({required this.onOpenCart, required this.onGoHome});

  final VoidCallback onOpenCart;
  final VoidCallback onGoHome;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);

    return _PageScaffold(
      title: 'Account',
      subtitle: 'Sakkda · Gold member',
      trailing: RoundIconButton(
        icon: Icons.shopping_basket_rounded,
        size: 38,
        background: Colors.white,
        badge: state.itemCount > 0,
        onTap: onOpenCart,
      ),
      child: SliverList(
        delegate: SliverChildListDelegate([
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.lavender, Color(0xFF4B3BB8)],
                    ),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Center(
                          child: Text(
                            'S',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Sakkda',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '1,240 Yummy points',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'GOLD',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: AppColors.lavender,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _MenuTile(
                  icon: Icons.location_on_rounded,
                  label: 'Saved addresses',
                  trailing: '${state.addresses.length}',
                  onTap: () => showAddressSheet(context),
                ),
                _MenuTile(
                  icon: Icons.payment_rounded,
                  label: 'Payment methods',
                  trailing: state.paymentMethod,
                  onTap: () => _showPaymentSheet(context, state),
                ),
                _MenuTile(
                  icon: Icons.favorite_rounded,
                  label: 'Favourite kitchens',
                  trailing: '${state.favouriteCount}',
                  onTap: () => state.selectTab(NavTab.favorites),
                ),
                _MenuTile(
                  icon: Icons.support_agent_rounded,
                  label: 'Help centre',
                  onTap: () => showInfoSnack(
                    context,
                    '24/7 support available at help@yummy.app',
                  ),
                ),
                _MenuTile(
                  icon: Icons.settings_rounded,
                  label: 'Settings',
                  trailing: state.mode == DeliveryMode.delivery
                      ? 'Delivery'
                      : 'Pickup',
                  onTap: () => state.setMode(
                    state.mode == DeliveryMode.delivery
                        ? DeliveryMode.pickup
                        : DeliveryMode.delivery,
                  ),
                ),
                const SizedBox(height: 16),
                Pressable(
                  onTap: onGoHome,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    decoration: BoxDecoration(
                      color: AppColors.ink,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Text(
                      'Back to home feed',
                      textAlign: TextAlign.center,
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
        ]),
      ),
    );
  }

  void _showPaymentSheet(BuildContext context, AppState state) {
    showModalBottomSheet<void>(
      context: context,
      constraints: const BoxConstraints(maxWidth: 520),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: AppColors.line,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Payment method',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 12),
                ...AppState.paymentMethods.map((method) {
                  final selected = state.paymentMethod == method;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Pressable(
                      onTap: () {
                        state.selectPaymentMethod(method);
                        Navigator.of(sheetContext).pop();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 13,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.brandSoft : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: selected ? AppColors.brand : AppColors.line,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                method,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: selected
                                      ? AppColors.brand
                                      : AppColors.ink,
                                ),
                              ),
                            ),
                            Icon(
                              selected
                                  ? Icons.check_circle_rounded
                                  : Icons.circle_outlined,
                              size: 20,
                              color: selected
                                  ? AppColors.brand
                                  : AppColors.line,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.label,
    this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.99,
      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 16, color: AppColors.inkSoft),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.ink,
                ),
              ),
            ),
            if (trailing != null)
              Text(
                trailing!,
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.inkSoft,
                ),
              ),
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: AppColors.inkSoft,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: AppColors.brandSoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: AppColors.brand),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                height: 1.4,
                color: AppColors.inkSoft,
              ),
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: onAction,
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.brand,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  actionLabel,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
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
