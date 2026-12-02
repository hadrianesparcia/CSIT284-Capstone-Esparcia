import 'package:flutter/material.dart';
import '../models/menu_item.dart';

IconData categoryIcon(String category) {
  switch (category) {
    case 'Meals':
      return Icons.rice_bowl;
    case 'Snacks':
      return Icons.fastfood;
    case 'Drinks':
      return Icons.local_drink;
    case 'Dessert':
      return Icons.icecream;
    default:
      return Icons.restaurant;
  }
}

Color categoryColor(String category) {
  switch (category) {
    case 'Meals':
      return Colors.deepOrange;
    case 'Snacks':
      return Colors.amber.shade700;
    case 'Drinks':
      return Colors.blue;
    case 'Dessert':
      return Colors.pink;
    default:
      return Colors.grey;
  }
}

class MenuItemCard extends StatelessWidget {
  final MenuItem item;
  final VoidCallback onAdd;

  const MenuItemCard({super.key, required this.item, required this.onAdd});

  Widget _fallback(Color color) {
    return Container(
      color: color.withValues(alpha: 0.15),
      child: Center(
        child: Icon(categoryIcon(item.category), color: color, size: 52),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = categoryColor(item.category);
    return RepaintBoundary(
      child: Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: Colors.white,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                item.image == null
                    ? _fallback(color)
                    : Image.asset(
                        item.image!,
                        fit: BoxFit.cover,
                        cacheWidth: 400,
                        filterQuality: FilterQuality.low,
                        gaplessPlayback: true,
                        errorBuilder: (_, __, ___) => _fallback(color),
                      ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(categoryIcon(item.category),
                            size: 14, color: color),
                        const SizedBox(width: 4),
                        Text(item.category,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey.shade800)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '₱${item.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.deepOrange),
                      ),
                    ],
                  ),
                ),
                IconButton.filled(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.add),
                  onPressed: onAdd,
                  tooltip: 'Add to cart',
                ),
              ],
            ),
          ),
        ],
      ),
    ));
  }
}