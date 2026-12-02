import 'package:flutter/material.dart';

import '../models/food_models.dart';

const restaurants = <Restaurant>[
  Restaurant(
    id: 'r1',
    name: 'Pizza Roma',
    cuisine: 'Italian · Pizza',
    image: 'assets/images/restaurant_pizza.jpg',
    rating: 4.7,
    reviews: 1284,
    deliveryMin: 25,
    deliveryMax: 35,
    distanceKm: 1.2,
    deliveryFee: 15,
    minOrder: 80,
    promo: '1+1 on Fridays',
    priceLevel: '฿฿',
  ),
  Restaurant(
    id: 'r2',
    name: 'Sushi Kaizen',
    cuisine: 'Japanese · Sushi',
    image: 'assets/images/restaurant_sushi.jpg',
    rating: 4.8,
    reviews: 892,
    deliveryMin: 30,
    deliveryMax: 40,
    distanceKm: 2.4,
    deliveryFee: 25,
    minOrder: 150,
    promo: '20% off',
    priceLevel: '฿฿฿',
  ),
  Restaurant(
    id: 'r3',
    name: 'Beef & Bun',
    cuisine: 'Burgers · Fast food',
    image: 'assets/images/restaurant_burger.jpg',
    rating: 4.6,
    reviews: 2104,
    deliveryMin: 15,
    deliveryMax: 25,
    distanceKm: 0.8,
    deliveryFee: 0,
    minOrder: 60,
    promo: 'Free delivery',
    freeDelivery: true,
    priceLevel: '฿',
  ),
  Restaurant(
    id: 'r4',
    name: 'Green Table',
    cuisine: 'Healthy · Bowls',
    image: 'assets/images/restaurant_healthy.jpg',
    rating: 4.9,
    reviews: 648,
    deliveryMin: 20,
    deliveryMax: 30,
    distanceKm: 1.6,
    deliveryFee: 10,
    minOrder: 100,
    promo: 'New on Yummy',
    priceLevel: '฿฿',
  ),
  Restaurant(
    id: 'r5',
    name: 'Sugar & Spice',
    cuisine: 'Desserts · Bakery',
    image: 'assets/images/restaurant_cake.jpg',
    rating: 4.5,
    reviews: 1580,
    deliveryMin: 25,
    deliveryMax: 35,
    distanceKm: 3.1,
    deliveryFee: 20,
    minOrder: 70,
    promo: 'Buy 1 get 1',
    priceLevel: '฿',
  ),
  Restaurant(
    id: 'r6',
    name: 'Smokey Grill',
    cuisine: 'BBQ · American',
    image: 'assets/images/restaurant_grill.jpg',
    rating: 4.7,
    reviews: 974,
    deliveryMin: 35,
    deliveryMax: 45,
    distanceKm: 4.2,
    deliveryFee: 30,
    minOrder: 200,
    promo: '15% off',
    priceLevel: '฿฿฿',
  ),
  Restaurant(
    id: 'r7',
    name: 'Morning Fuel Cafe',
    cuisine: 'Breakfast · Coffee',
    image: 'assets/images/promo_coffee.jpg',
    rating: 4.4,
    reviews: 436,
    deliveryMin: 10,
    deliveryMax: 20,
    distanceKm: 0.5,
    deliveryFee: 0,
    minOrder: 50,
    freeDelivery: true,
    priceLevel: '฿',
  ),
  Restaurant(
    id: 'r8',
    name: 'Siam Kitchen',
    cuisine: 'Thai · Street food',
    image: 'assets/images/dish_bowl.jpg',
    rating: 4.8,
    reviews: 1420,
    deliveryMin: 20,
    deliveryMax: 30,
    distanceKm: 1.1,
    deliveryFee: 10,
    minOrder: 80,
    promo: 'Local favourite',
    priceLevel: '฿',
  ),
];

const categories = <FoodCategory>[
  FoodCategory(
    id: 'c1',
    label: 'Pizza',
    image: 'assets/images/restaurant_pizza.jpg',
  ),
  FoodCategory(
    id: 'c2',
    label: 'Burgers',
    image: 'assets/images/restaurant_burger.jpg',
  ),
  FoodCategory(
    id: 'c3',
    label: 'Sushi',
    image: 'assets/images/restaurant_sushi.jpg',
  ),
  FoodCategory(id: 'c4', label: 'Thai', image: 'assets/images/dish_bowl.jpg'),
  FoodCategory(
    id: 'c5',
    label: 'Salads',
    image: 'assets/images/restaurant_healthy.jpg',
  ),
  FoodCategory(id: 'c6', label: 'Pasta', image: 'assets/images/dish_pasta.jpg'),
  FoodCategory(
    id: 'c7',
    label: 'Desserts',
    image: 'assets/images/restaurant_cake.jpg',
  ),
  FoodCategory(
    id: 'c8',
    label: 'Coffee',
    image: 'assets/images/dish_coffee2.jpg',
  ),
];

const promos = <Promo>[
  Promo(
    tag: '50% OFF',
    title: 'Weekend feast',
    subtitle: 'Family-size pizzas from ฿199',
    image: 'assets/images/promo_pizza.jpg',
    colors: [Color(0xFFE1176E), Color(0xFF8E0A45)],
  ),
  Promo(
    tag: 'BOGO',
    title: 'Sweet temptations',
    subtitle: 'Buy 1 get 1 on every cake',
    image: 'assets/images/promo_dessert.jpg',
    colors: [Color(0xFF6C5CE7), Color(0xFF3B2E9E)],
  ),
  Promo(
    tag: 'NEW',
    title: "Coffee o'clock",
    subtitle: 'Barista flat white from ฿55',
    image: 'assets/images/promo_coffee.jpg',
    colors: [Color(0xFFB4713A), Color(0xFF6B3E1D)],
  ),
];

const dishes = <Dish>[
  Dish(
    id: 'd1',
    restaurantId: 'r1',
    name: 'Truffle mushroom pizza',
    description:
        'Stone-baked sourdough, truffle cream, mozzarella and wild mushrooms.',
    price: 349,
    image: 'assets/images/promo_pizza.jpg',
    rating: 4.8,
    calories: 780,
  ),
  Dish(
    id: 'd2',
    restaurantId: 'r1',
    name: 'Spaghetti arrabbiata',
    description:
        'Penne in spicy tomato sauce with garlic, chilli and fresh basil.',
    price: 189,
    image: 'assets/images/dish_pasta.jpg',
    rating: 4.6,
    calories: 540,
  ),
  Dish(
    id: 'd3',
    restaurantId: 'r1',
    name: 'Margherita classic',
    description: 'San Marzano tomato, fior di latte and hand-torn basil.',
    price: 239,
    image: 'assets/images/restaurant_pizza.jpg',
    rating: 4.7,
    calories: 690,
  ),
  Dish(
    id: 'd4',
    restaurantId: 'r2',
    name: 'Salmon sashimi set',
    description:
        'Twelve slices of Norwegian salmon with wasabi and pickled ginger.',
    price: 389,
    image: 'assets/images/restaurant_sushi.jpg',
    rating: 4.9,
    calories: 420,
  ),
  Dish(
    id: 'd5',
    restaurantId: 'r2',
    name: 'Salmon poke bowl',
    description: 'Sushi rice, avocado, edamame, mango and sesame dressing.',
    price: 279,
    image: 'assets/images/dish_bowl.jpg',
    rating: 4.8,
    calories: 610,
  ),
  Dish(
    id: 'd6',
    restaurantId: 'r3',
    name: 'Classic smash burger',
    description: 'Double smashed beef, cheddar, pickles and house sauce.',
    price: 169,
    image: 'assets/images/restaurant_burger.jpg',
    rating: 4.7,
    calories: 720,
  ),
  Dish(
    id: 'd7',
    restaurantId: 'r3',
    name: 'Crispy chicken burger',
    description: 'Buttermilk chicken, slaw and sriracha mayo in a brioche bun.',
    price: 159,
    image: 'assets/images/restaurant_burger.jpg',
    rating: 4.5,
    calories: 680,
  ),
  Dish(
    id: 'd8',
    restaurantId: 'r4',
    name: 'Grilled chicken power bowl',
    description: 'Quinoa, roasted veggies, avocado and lemon tahini.',
    price: 219,
    image: 'assets/images/dish_bowl.jpg',
    rating: 4.9,
    calories: 480,
  ),
  Dish(
    id: 'd9',
    restaurantId: 'r4',
    name: 'Avocado egg toast',
    description: 'Sourdough, smashed avocado, poached eggs and chilli flakes.',
    price: 159,
    image: 'assets/images/dish_eggs.jpg',
    rating: 4.8,
    calories: 390,
  ),
  Dish(
    id: 'd10',
    restaurantId: 'r5',
    name: 'Chocolate fudge cake',
    description: 'Triple-layer dark chocolate cake with silky ganache.',
    price: 159,
    image: 'assets/images/dish_cake.jpg',
    rating: 4.8,
    calories: 520,
  ),
  Dish(
    id: 'd11',
    restaurantId: 'r5',
    name: 'Fluffy pancake stack',
    description: 'Buttermilk pancakes, maple syrup and berry compote.',
    price: 139,
    image: 'assets/images/dish_pancakes.jpg',
    rating: 4.7,
    calories: 450,
  ),
  Dish(
    id: 'd12',
    restaurantId: 'r6',
    name: 'Smokey BBQ ribs',
    description: 'Slow-cooked ribs glazed with bourbon BBQ sauce.',
    price: 429,
    image: 'assets/images/restaurant_grill.jpg',
    rating: 4.8,
    calories: 890,
  ),
  Dish(
    id: 'd13',
    restaurantId: 'r7',
    name: 'Sunrise pancakes',
    description: 'Pancakes with honey butter, banana and toasted nuts.',
    price: 129,
    image: 'assets/images/dish_pancakes.jpg',
    rating: 4.5,
    calories: 420,
  ),
  Dish(
    id: 'd14',
    restaurantId: 'r7',
    name: 'Flat white',
    description: 'Double shot of house espresso with silky steamed milk.',
    price: 95,
    image: 'assets/images/dish_coffee2.jpg',
    rating: 4.6,
    calories: 140,
  ),
  Dish(
    id: 'd15',
    restaurantId: 'r7',
    name: 'Shakshuka skillet',
    description: 'Baked eggs in spiced tomato with feta and sourdough.',
    price: 169,
    image: 'assets/images/dish_eggs.jpg',
    rating: 4.7,
    calories: 380,
  ),
  Dish(
    id: 'd16',
    restaurantId: 'r8',
    name: 'Pad Thai goong',
    description:
        'Wok-tossed rice noodles with river prawns, tamarind, peanuts and lime.',
    price: 145,
    image: 'assets/images/dish_bowl.jpg',
    rating: 4.8,
    calories: 560,
  ),
  Dish(
    id: 'd17',
    restaurantId: 'r8',
    name: 'Green curry chicken',
    description:
        'Creamy coconut green curry with Thai basil, eggplant and jasmine rice.',
    price: 135,
    image: 'assets/images/dish_bowl.jpg',
    rating: 4.7,
    calories: 520,
  ),
];

const orderAgainIds = ['d6', 'd5', 'd10', 'd1', 'd14', 'd11'];

Restaurant? restaurantById(String id) {
  for (final restaurant in restaurants) {
    if (restaurant.id == id) return restaurant;
  }
  return null;
}

Dish? dishById(String id) {
  for (final dish in dishes) {
    if (dish.id == id) return dish;
  }
  return null;
}

List<Dish> dishesForRestaurant(String restaurantId) =>
    dishes.where((dish) => dish.restaurantId == restaurantId).toList();

List<Dish> get orderAgainDishes =>
    orderAgainIds.map(dishById).whereType<Dish>().toList();

String restaurantNameFor(Dish dish) =>
    restaurantById(dish.restaurantId)?.name ?? 'Yummy kitchen';

List<Restaurant> searchRestaurants(String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return <Restaurant>[];
  return restaurants.where((restaurant) {
    if (restaurant.name.toLowerCase().contains(q)) return true;
    if (restaurant.cuisine.toLowerCase().contains(q)) return true;
    return dishesForRestaurant(restaurant.id)
        .any((dish) => dish.name.toLowerCase().contains(q));
  }).toList();
}
