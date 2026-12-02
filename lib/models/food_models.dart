import 'package:flutter/material.dart';

class Restaurant {
  const Restaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.image,
    required this.rating,
    required this.reviews,
    required this.deliveryMin,
    required this.deliveryMax,
    required this.distanceKm,
    required this.deliveryFee,
    required this.minOrder,
    this.promo,
    this.freeDelivery = false,
    this.priceLevel = '฿฿',
  });

  final String id;
  final String name;
  final String cuisine;
  final String image;
  final double rating;
  final int reviews;
  final int deliveryMin;
  final int deliveryMax;
  final double distanceKm;
  final double deliveryFee;
  final int minOrder;
  final String? promo;
  final bool freeDelivery;
  final String priceLevel;

  String get deliveryLabel => '$deliveryMin-$deliveryMax min';

  String get deliveryFeeLabel => freeDelivery
      ? 'Free delivery'
      : '฿${deliveryFee.toStringAsFixed(0)} delivery';
}

class Dish {
  const Dish({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    this.rating = 4.6,
    this.calories,
  });

  final String id;
  final String restaurantId;
  final String name;
  final String description;
  final double price;
  final String image;
  final double rating;
  final int? calories;
}

class Promo {
  const Promo({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.image,
    required this.colors,
  });

  final String tag;
  final String title;
  final String subtitle;
  final String image;
  final List<Color> colors;
}

class FoodCategory {
  const FoodCategory({
    required this.id,
    required this.label,
    required this.image,
  });

  final String id;
  final String label;
  final String image;
}

class DishExtra {
  const DishExtra({required this.label, required this.price});

  final String label;
  final double price;
}

enum DeliveryMode { delivery, pickup }

enum NavTab { home, offers, favorites, orders, profile }
