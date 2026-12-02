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
import 'restaurant_page.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();
  String _query = '';

  static const _suggestions = [
    'Pizza',
    'Burger',
    'Sushi',
    'Thai',
    'Healthy',
    'Dessert',
    'Coffee',
    'Pasta',
    'BBQ',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _focus.requestFocus());
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _applyQuery(String value) {
    _controller.text = value;
    _controller.selection = TextSelection.collapsed(offset: value.length);
    setState(() => _query = value);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final restaurantsResult = searchRestaurants(_query);
    final dishResult = _query.trim().isEmpty
        ? <Dish>[]
        : dishes
              .where(
                (dish) =>
                    dish.name.toLowerCase().contains(_query.toLowerCase()) ||
                    dish.description.toLowerCase().contains(
                      _query.toLowerCase(),
                    ),
              )
              .toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
              child: Row(
                children: [
                  RoundIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    iconSize: 16,
                    size: 38,
                    background: Colors.white,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 13),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.search_rounded,
                            size: 19,
                            color: AppColors.inkSoft,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              focusNode: _focus,
                              cursorColor: AppColors.brand,
                              textInputAction: TextInputAction.search,
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.ink,
                              ),
                              decoration: const InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                hintText: 'Search restaurants & dishes',
                                hintStyle: TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 12,
                                  color: AppColors.inkSoft,
                                ),
                              ),
                              onChanged: (value) =>
                                  setState(() => _query = value),
                            ),
                          ),
                          if (_query.isNotEmpty)
                            GestureDetector(
                              onTap: () => _applyQuery(''),
                              behavior: HitTestBehavior.opaque,
                              child: const Icon(
                                Icons.cancel_rounded,
                                size: 16,
                                color: AppColors.inkSoft,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => showCartSheet(context),
                    behavior: HitTestBehavior.opaque,
                    child: SizedBox(
                      width: 38,
                      height: 46,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          const Icon(
                            Icons.shopping_basket_rounded,
                            size: 21,
                            color: AppColors.ink,
                          ),
                          if (state.itemCount > 0)
                            Positioned(
                              top: 6,
                              right: -2,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 1,
                                ),
                                constraints: const BoxConstraints(minWidth: 15),
                                decoration: BoxDecoration(
                                  color: AppColors.brand,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${state.itemCount}',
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
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                physics: const BouncingScrollPhysics(),
                children: [
                  if (_query.trim().isEmpty) ...[
                    const Text(
                      'POPULAR SEARCHES',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: AppColors.inkSoft,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _suggestions
                          .map(
                            (label) => Pressable(
                              onTap: () => _applyQuery(label),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(color: AppColors.line),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.search_rounded,
                                      size: 13,
                                      color: AppColors.inkSoft,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      label,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'TRENDING NOW',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: AppColors.inkSoft,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...restaurants
                        .take(3)
                        .map(
                          (restaurant) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _TrendingTile(
                              restaurant: restaurant,
                              onTap: () => _openRestaurant(restaurant),
                            ),
                          ),
                        ),
                  ] else if (restaurantsResult.isEmpty && dishResult.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.search_off_rounded,
                            size: 44,
                            color: AppColors.line,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Nothing found for "$_query"',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Try a different keyword like "pizza" or "coffee".',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.inkSoft,
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    if (restaurantsResult.isNotEmpty) ...[
                      Text(
                        'RESTAURANTS · ${restaurantsResult.length}',
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: AppColors.inkSoft,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...restaurantsResult.map(
                        (restaurant) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: RestaurantListCard(
                            restaurant: restaurant,
                            isFavorite: state.isFavorite(restaurant.id),
                            onToggleFavorite: () {
                              HapticFeedback.selectionClick();
                              state.toggleFavorite(restaurant.id);
                            },
                            onTap: () => _openRestaurant(restaurant),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (dishResult.isNotEmpty) ...[
                      Text(
                        'DISHES · ${dishResult.length}',
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          color: AppColors.inkSoft,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...dishResult.map(
                        (dish) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: DishListTile(
                            dish: dish,
                            quantity: state.quantityOf(dish.id),
                            onTap: () => showDishSheet(context, dish),
                            onAdd: () => addToCart(context, dish),
                            onRemove: () => state.remove(dish.id),
                          ),
                        ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openRestaurant(Restaurant restaurant) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => RestaurantPage(restaurantId: restaurant.id),
      ),
    );
  }
}

class _TrendingTile extends StatelessWidget {
  const _TrendingTile({required this.restaurant, required this.onTap});

  final Restaurant restaurant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 48,
                height: 48,
                child: FoodImage(restaurant.image),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    restaurant.name,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    '${restaurant.cuisine} · ${restaurant.deliveryLabel}',
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
            RatingPill(rating: restaurant.rating),
          ],
        ),
      ),
    );
  }
}
