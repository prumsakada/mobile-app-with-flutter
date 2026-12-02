import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

class FilterResult {
  const FilterResult({
    required this.sort,
    required this.freeDeliveryOnly,
    required this.topRatedOnly,
  });

  final String sort;
  final bool freeDeliveryOnly;
  final bool topRatedOnly;
}

const sortOptions = [
  'Recommended',
  'Fastest delivery',
  'Top rated',
  'Nearest',
  'Lowest delivery fee',
];

Future<FilterResult?> showFilterSheet(
  BuildContext context, {
  required String sort,
  required bool freeDeliveryOnly,
  required bool topRatedOnly,
}) {
  return showModalBottomSheet<FilterResult>(
    context: context,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 520),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
    ),
    builder: (context) => _FilterSheet(
      initialSort: sort,
      initialFreeDelivery: freeDeliveryOnly,
      initialTopRated: topRatedOnly,
    ),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.initialSort,
    required this.initialFreeDelivery,
    required this.initialTopRated,
  });

  final String initialSort;
  final bool initialFreeDelivery;
  final bool initialTopRated;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _sort = widget.initialSort;
  late bool _freeDelivery = widget.initialFreeDelivery;
  late bool _topRated = widget.initialTopRated;

  void _reset() {
    setState(() {
      _sort = 'Recommended';
      _freeDelivery = false;
      _topRated = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 6),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Filters',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _reset,
                  behavior: HitTestBehavior.opaque,
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Text(
                      'Reset',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.brand,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _GroupLabel('Sort by'),
                  const SizedBox(height: 9),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: sortOptions.map((option) {
                      final selected = _sort == option;
                      return GestureDetector(
                        onTap: () => setState(() => _sort = option),
                        behavior: HitTestBehavior.opaque,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: selected ? AppColors.ink : Colors.white,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: selected ? AppColors.ink : AppColors.line,
                            ),
                          ),
                          child: Text(
                            option,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: selected ? Colors.white : AppColors.ink,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  const _GroupLabel('Preferences'),
                  const SizedBox(height: 6),
                  _ToggleRow(
                    icon: Icons.electric_bike_rounded,
                    title: 'Free delivery only',
                    subtitle: 'Kitchens with zero delivery fee',
                    value: _freeDelivery,
                    onChanged: (value) => setState(() => _freeDelivery = value),
                  ),
                  const Divider(height: 1),
                  _ToggleRow(
                    icon: Icons.star_rounded,
                    title: 'Top rated only',
                    subtitle: '4.7 stars and above',
                    value: _topRated,
                    onChanged: (value) => setState(() => _topRated = value),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(
                FilterResult(
                  sort: _sort,
                  freeDeliveryOnly: _freeDelivery,
                  topRatedOnly: _topRated,
                ),
              ),
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 50,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.brandBright, AppColors.brand],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'Show results',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        fontSize: 9.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
        color: AppColors.inkSoft,
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, size: 17, color: AppColors.inkSoft),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
            Switch.adaptive(
              value: value,
              activeTrackColor: AppColors.brand,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}
