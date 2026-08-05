import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../models/food_item.dart';
import 'add_edit_food_dialog.dart';
import 'menu_provider.dart';

class FoodCardWidget extends StatelessWidget {
  final FoodItem foodItem;

  const FoodCardWidget({super.key, required this.foodItem});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat('#,##0', 'en_US');
    final khrPrice = (foodItem.price * 4100).round();
    final hasValidImage = foodItem.imagePath != null && File(foodItem.imagePath!).existsSync();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Image Thumbnail
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.cardElevated,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: hasValidImage
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.file(
                        File(foodItem.imagePath!),
                        fit: BoxFit.cover,
                      ),
                    )
                  : const Center(
                      child: Text('🥩', style: TextStyle(fontSize: 32)),
                    ),
            ),
            const SizedBox(width: 12),

            // Item Information
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    foodItem.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primaryAmber.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      foodItem.category,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryAmber,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '\$${foodItem.price.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryAmber,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${currencyFormat.format(khrPrice)} ៛',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Popup Actions Menu (Edit & Delete)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
              color: AppColors.cardElevated,
              onSelected: (value) async {
                final menuProvider = Provider.of<MenuProvider>(context, listen: false);
                if (value == 'edit') {
                  showDialog(
                    context: context,
                    builder: (context) => AddEditFoodDialog(foodItem: foodItem),
                  );
                } else if (value == 'delete') {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => ConfirmDialog(
                      title: 'លុបមុខម្ហូប?',
                      content: 'តើអ្នកពិតជាចង់លុបមុខម្ហូប "${foodItem.name}" នេះមែនទេ?',
                    ),
                  );

                  if (confirmed == true && foodItem.id != null) {
                    await menuProvider.deleteFoodItem(foodItem.id!);
                  }
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 18, color: AppColors.primaryAmber),
                      SizedBox(width: 8),
                      Text('កែប្រែ (Edit)'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 18, color: AppColors.accentRed),
                      SizedBox(width: 8),
                      Text('លុប (Delete)'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
