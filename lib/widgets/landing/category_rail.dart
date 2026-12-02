import 'package:flutter/material.dart';

import '../../data/sample_data.dart';
import '../../models/food_models.dart';
import '../../theme/app_theme.dart';
import '../ui_kit.dart';

class CategoryRail extends StatelessWidget {
  const CategoryRail({
    super.key,
    required this.selectedCategory,
    required this.onSelect,
  });

  final String? selectedCategory;
  final ValueChanged<FoodCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(right: 4),
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          final category = categories[index];
          final selected = selectedCategory == category.id;
          return Pressable(
            onTap: () => onSelect(category),
            scale: 0.93,
            child: SizedBox(
              width: 58,
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 56,
                    height: 56,
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? AppColors.brand : Colors.transparent,
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: AppColors.brand.withValues(alpha: 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 5),
                              ),
                            ]
                          : null,
                    ),
                    child: ClipOval(child: FoodImage(category.image)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    category.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? AppColors.brand : AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
