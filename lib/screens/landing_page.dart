import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/sample_data.dart';
import '../models/food_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/landing/category_rail.dart';
import '../widgets/landing/landing_header.dart';
import '../widgets/landing/promo_carousel.dart';
import '../widgets/restaurant_card.dart';
import '../widgets/sheets/address_sheet.dart';
import '../widgets/sheets/cart_sheet.dart';
import '../widgets/sheets/dish_sheet.dart';
import '../widgets/sheets/filter_sheet.dart';
import '../widgets/ui_kit.dart';
import 'discover_pages.dart';
import 'restaurant_page.dart';
import 'search_page.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage> {
  final ScrollController _scroll = ScrollController();

  String? _selectedCategory;
  String _sort = 'Recommended';
  bool _freeDeliveryOnly = false;
  bool _topRatedOnly = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  List<Restaurant> get _visibleRestaurants {
    var list = [...restaurants];

    final category = categories
        .where((item) => item.id == _selectedCategory)
        .cast<FoodCategory?>()
        .firstWhere((item) => true, orElse: () => null);
    if (category != null) {
      final keywords = _categoryKeywords(category.label);
      list = list.where((restaurant) {
        final cuisine = restaurant.cuisine.toLowerCase();
        if (keywords.any(cuisine.contains)) return true;
        return dishesForRestaurant(restaurant.id).any(
          (dish) => keywords.any((k) => dish.name.toLowerCase().contains(k)),
        );
      }).toList();
    }

    if (_freeDeliveryOnly) {
      list = list.where((restaurant) => restaurant.freeDelivery).toList();
    }
    if (_topRatedOnly) {
      list = list.where((restaurant) => restaurant.rating >= 4.7).toList();
    }

    switch (_sort) {
      case 'Fastest delivery':
        list.sort((a, b) => a.deliveryMin.compareTo(b.deliveryMin));
      case 'Top rated':
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case 'Nearest':
        list.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
      case 'Lowest delivery fee':
        list.sort((a, b) => a.deliveryFee.compareTo(b.deliveryFee));
      default:
        list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  List<String> _categoryKeywords(String label) {
    switch (label) {
      case 'Pizza':
        return ['pizza'];
      case 'Burgers':
        return ['burger'];
      case 'Sushi':
        return ['sushi'];
      case 'Thai':
        return ['thai', 'pad thai'];
      case 'Salads':
        return ['healthy', 'salad', 'bowl'];
      case 'Pasta':
        return ['pasta', 'spaghetti', 'penne'];
      case 'Desserts':
        return ['dessert', 'cake', 'pancake'];
      case 'Coffee':
        return ['coffee', 'flat white', 'espresso'];
      default:
        return [label.toLowerCase()];
    }
  }

  bool get _filtersActive =>
      _freeDeliveryOnly || _topRatedOnly || _sort != 'Recommended';

  void _selectTab(NavTab tab) {
    HapticFeedback.selectionClick();
    AppScope.of(context).selectTab(tab);
  }

  Future<void> _openSearch() async {
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const SearchPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  void _openAddresses() {
    showAddressSheet(context);
  }

  void _openCart() {
    showCartSheet(context);
  }

  Future<void> _openFilters() async {
    final result = await showFilterSheet(
      context,
      sort: _sort,
      freeDeliveryOnly: _freeDeliveryOnly,
      topRatedOnly: _topRatedOnly,
    );
    if (result == null || !mounted) return;
    setState(() {
      _sort = result.sort;
      _freeDeliveryOnly = result.freeDeliveryOnly;
      _topRatedOnly = result.topRatedOnly;
    });
    _scrollToPopular();
  }

  void _scrollToPopular() {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      (_scroll.offset + 420).clamp(0.0, _scroll.position.maxScrollExtent),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
    );
  }

  void _openRestaurant(Restaurant restaurant) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => RestaurantPage(restaurantId: restaurant.id),
      ),
    );
  }

  void _openDish(Dish dish) {
    showDishSheet(context, dish);
  }

  void _openPromo(Promo promo) {
    showInfoSnack(context, '${promo.title}: ${promo.subtitle}');
  }

  void _onCategory(FoodCategory category) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedCategory = _selectedCategory == category.id ? null : category.id;
    });
    if (_selectedCategory != null) _scrollToPopular();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final tab = state.currentTab;
    final statusBar = MediaQuery.paddingOf(context).top;

    return Scaffold(
      backgroundColor: AppColors.bg,
      bottomNavigationBar: BottomNavBar(
        current: tab,
        onSelect: _selectTab,
        onOpenCart: _openCart,
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 240),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: tab == NavTab.home
            ? _buildHome(statusBar)
            : KeyedSubtree(
                key: ValueKey(tab),
                child: DiscoverPage(
                  tab: tab,
                  onOpenRestaurant: _openRestaurant,
                  onOpenCart: _openCart,
                  onGoHome: () => _selectTab(NavTab.home),
                ),
              ),
      ),
    );
  }

  Widget _buildHome(double statusBar) {
    final state = AppScope.of(context);
    final mode = state.mode;
    final visible = _visibleRestaurants;
    final selectedLabel = categories
        .where((category) => category.id == _selectedCategory)
        .map((category) => category.label)
        .firstOrNull;

    return CustomScrollView(
      key: const PageStorageKey<String>('landing-scroll'),
      controller: _scroll,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverPersistentHeader(
          pinned: true,
          delegate: _LandingHeaderDelegate(
            expandedHeight: 208 + statusBar,
            collapsedHeight: 62 + statusBar,
            statusBarHeight: statusBar,
            mode: mode,
            cartCount: state.itemCount,
            addressLabel: state.selectedAddress.label,
            onModeChanged: state.setMode,
            onOpenSearch: _openSearch,
            onOpenAddresses: _openAddresses,
            onOpenCart: _openCart,
            onOpenFilters: _openFilters,
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _GreetingRow(mode: mode),
                const SizedBox(height: 14),
                PromoCarousel(onPromoTap: _openPromo),
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'What are you craving?',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    if (_selectedCategory != null)
                      GestureDetector(
                        onTap: () => setState(() => _selectedCategory = null),
                        behavior: HitTestBehavior.opaque,
                        child: const Text(
                          'Clear',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.brand,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                CategoryRail(
                  selectedCategory: _selectedCategory,
                  onSelect: _onCategory,
                ),
                const SizedBox(height: 14),
                SectionHeader(
                  title: 'Order again',
                  subtitle: 'Your favourites, one tap away',
                  actionLabel: 'See all',
                  onAction: () => state.selectTab(NavTab.orders),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SizedBox(
            height: 196,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: orderAgainDishes.length,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final dish = orderAgainDishes[index];
                return DishRailCard(
                  dish: dish,
                  quantity: state.quantityOf(dish.id),
                  onTap: () => _openDish(dish),
                  onQuickAdd: () => addToCart(context, dish),
                );
              },
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
            child: _FreeDeliveryBanner(
              onTap: () {
                setState(() => _freeDeliveryOnly = true);
                _scrollToPopular();
              },
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: SectionHeader(
                    title: selectedLabel == null
                        ? 'Popular near you'
                        : '$selectedLabel near you',
                    subtitle:
                        '${visible.length} places · ${mode == DeliveryMode.delivery ? 'delivering now' : 'ready for pickup'}',
                  ),
                ),
                GestureDetector(
                  onTap: _openFilters,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: _filtersActive ? AppColors.ink : Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: _filtersActive ? AppColors.ink : AppColors.line,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.tune_rounded,
                          size: 14,
                          color: _filtersActive ? Colors.white : AppColors.ink,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'Filters',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: _filtersActive
                                ? Colors.white
                                : AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_filtersActive)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SizedBox(
                height: 26,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    if (_freeDeliveryOnly)
                      _ActiveFilter(label: 'Free delivery'),
                    if (_topRatedOnly) _ActiveFilter(label: 'Top rated 4.7+'),
                    if (_sort != 'Recommended') _ActiveFilter(label: _sort),
                  ],
                ),
              ),
            ),
          ),
        if (visible.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: _EmptyResults(
                onReset: () => setState(() {
                  _selectedCategory = null;
                  _freeDeliveryOnly = false;
                  _topRatedOnly = false;
                  _sort = 'Recommended';
                }),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            sliver: SliverList.separated(
              itemCount: visible.length,
              separatorBuilder: (context, index) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final restaurant = visible[index];
                return RestaurantListCard(
                  restaurant: restaurant,
                  isFavorite: state.isFavorite(restaurant.id),
                  onToggleFavorite: () {
                    HapticFeedback.selectionClick();
                    state.toggleFavorite(restaurant.id);
                  },
                  onTap: () => _openRestaurant(restaurant),
                );
              },
            ),
          ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHeader(
                  title: 'Top rated this week',
                  subtitle: 'Loved by your neighbourhood',
                  actionLabel: 'See all',
                  onAction: () {
                    setState(() {
                      _sort = 'Top rated';
                      _topRatedOnly = true;
                    });
                    _scrollToPopular();
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 250,
                  child: Builder(
                    builder: (context) {
                      final topRated = [...restaurants]
                        ..sort((a, b) => b.rating.compareTo(a.rating));
                      final items = topRated.take(4).toList();
                      return ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.only(right: 4),
                        itemCount: items.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final restaurant = items[index];
                          return RestaurantRailCard(
                            restaurant: restaurant,
                            onTap: () => _openRestaurant(restaurant),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 18),
                const _FooterCard(),
                const SizedBox(height: 22),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LandingHeaderDelegate extends SliverPersistentHeaderDelegate {
  _LandingHeaderDelegate({
    required this.expandedHeight,
    required this.collapsedHeight,
    required this.statusBarHeight,
    required this.mode,
    required this.cartCount,
    required this.addressLabel,
    required this.onModeChanged,
    required this.onOpenSearch,
    required this.onOpenAddresses,
    required this.onOpenCart,
    required this.onOpenFilters,
  });

  final double expandedHeight;
  final double collapsedHeight;
  final double statusBarHeight;
  final DeliveryMode mode;
  final int cartCount;
  final String addressLabel;
  final ValueChanged<DeliveryMode> onModeChanged;
  final VoidCallback onOpenSearch;
  final VoidCallback onOpenAddresses;
  final VoidCallback onOpenCart;
  final VoidCallback onOpenFilters;

  @override
  double get maxExtent => expandedHeight;

  @override
  double get minExtent => collapsedHeight;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final range = (maxExtent - minExtent).clamp(1.0, double.infinity);
    final t = (shrinkOffset / range).clamp(0.0, 1.0);
    final compactOpacity = ((t - 0.55) / 0.45).clamp(0.0, 1.0);

    return ClipRect(
      child: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.brandBright,
                    AppColors.brand,
                    Color(0xFFA50A4E),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: maxExtent,
            child: Opacity(
              opacity: (1 - t * 1.8).clamp(0.0, 1.0),
              child: LandingHeader(
                mode: mode,
                onModeChanged: onModeChanged,
                onOpenSearch: onOpenSearch,
                onOpenAddresses: onOpenAddresses,
                onOpenCart: onOpenCart,
                onOpenFilters: onOpenFilters,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: collapsedHeight,
            child: IgnorePointer(
              ignoring: compactOpacity < 0.5,
              child: Opacity(
                opacity: compactOpacity,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, statusBarHeight, 12, 0),
                  child: Center(
                    child: Row(
                    children: [
                      const Icon(
                        Icons.location_on_rounded,
                        size: 15,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          '$addressLabel · ${mode == DeliveryMode.delivery ? 'Delivery' : 'Pickup'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      RoundIconButton(
                        icon: Icons.search_rounded,
                        size: 34,
                        iconSize: 18,
                        background: Colors.white.withValues(alpha: 0.16),
                        color: Colors.white,
                        onTap: onOpenSearch,
                      ),
                      const SizedBox(width: 8),
                      RoundIconButton(
                        icon: Icons.shopping_basket_rounded,
                        size: 34,
                        iconSize: 17,
                        background: Colors.white.withValues(alpha: 0.16),
                        color: Colors.white,
                        onTap: onOpenCart,
                        badge: cartCount > 0,
                      ),
                    ],
                  ),
                ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _LandingHeaderDelegate oldDelegate) {
    return oldDelegate.mode != mode ||
        oldDelegate.cartCount != cartCount ||
        oldDelegate.addressLabel != addressLabel ||
        oldDelegate.expandedHeight != expandedHeight ||
        oldDelegate.collapsedHeight != collapsedHeight;
  }
}

class _GreetingRow extends StatelessWidget {
  const _GreetingRow({required this.mode});

  final DeliveryMode mode;

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$greeting, Sakkda',
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.5,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                mode == DeliveryMode.delivery
                    ? 'What would you like to eat today?'
                    : 'Skip the queue, pick up in minutes.',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.inkSoft,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.mintSoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Icon(Icons.bolt_rounded, size: 14, color: AppColors.mint),
              SizedBox(width: 3),
              Text(
                '25 min',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mint,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FreeDeliveryBanner extends StatelessWidget {
  const _FreeDeliveryBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      scale: 0.985,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0E9F6E), Color(0xFF087A55)],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.electric_bike_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Zero delivery fee',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'On orders over ฿300 · today only',
                    style: TextStyle(fontSize: 10.5, color: Color(0xD9FFFFFF)),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Browse',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mint,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveFilter extends StatelessWidget {
  const _ActiveFilter({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.brandSoft,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: AppColors.brand,
        ),
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: cardDecoration(),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: AppColors.brandSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.ramen_dining_rounded,
              color: AppColors.brand,
              size: 26,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'No kitchens match those filters',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Try widening your search or clearing the filters.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: onReset,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.brand,
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Text(
                'Reset filters',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterCard extends StatelessWidget {
  const _FooterCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  size: 17,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 9),
              const Text(
                'Own a restaurant?',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Join 12,000+ kitchens delivering with Yummy across Thailand.',
            style: TextStyle(
              fontSize: 11,
              height: 1.45,
              color: Colors.white.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Pressable(
                onTap: () => showInfoSnack(
                  context,
                  'Partner sign-up request received — our Bangkok team will reach out.',
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'Become a partner',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Yummy · Bangkok',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.5,
                      letterSpacing: 0.6,
                      color: Colors.white.withValues(alpha: 0.4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
