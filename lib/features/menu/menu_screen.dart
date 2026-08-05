import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/empty_state.dart';
import 'add_edit_food_dialog.dart';
import 'food_card_widget.dart';
import 'menu_provider.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final menuProvider = Provider.of<MenuProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: const [
            Icon(Icons.restaurant_menu, color: AppColors.primaryAmber),
            SizedBox(width: 8),
            Text('គ្រប់គ្រងមុខម្ហូប (Menu Management)'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => const AddEditFoodDialog(),
          );
        },
        backgroundColor: AppColors.primaryAmber,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.add),
        label: const Text('បន្ថែមមុខម្ហូប (Add Food)', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Search Input
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => menuProvider.setSearchQuery(val),
              decoration: InputDecoration(
                hintText: 'ស្វែងរកមុខម្ហូប (Search menu...)...',
                prefixIcon: const Icon(Icons.search, color: AppColors.primaryAmber),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, color: AppColors.textMuted),
                        onPressed: () {
                          _searchController.clear();
                          menuProvider.setSearchQuery('');
                        },
                      )
                    : null,
              ),
            ),
          ),

          // Category Chips
          SizedBox(
            height: 46,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: MenuProvider.categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = MenuProvider.categories[index];
                final isSelected = menuProvider.selectedCategory == category;

                return ChoiceChip(
                  showCheckmark: false,
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (_) => menuProvider.setSelectedCategory(category),
                  selectedColor: AppColors.primaryAmber,
                  backgroundColor: AppColors.cardBackground,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.black : AppColors.textPrimary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 12,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // Food Items List
          Expanded(
            child: menuProvider.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primaryAmber))
                : menuProvider.filteredFoodItems.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.search_off,
                        title: 'គ្មានមុខម្ហូបត្រូវបានស្វែងរកឃើញទេ',
                        subtitle: 'សូមសាកល្បងស្វែងរកដោយប្រើពាក្យផ្សេង ឬចុចបន្ថែមមុខម្ហូបថ្មី',
                        actionButton: ElevatedButton.icon(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => const AddEditFoodDialog(),
                            );
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('បន្ថែមមុខម្ហូបថ្មី'),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                        itemCount: menuProvider.filteredFoodItems.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = menuProvider.filteredFoodItems[index];
                          return FoodCardWidget(foodItem: item);
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
