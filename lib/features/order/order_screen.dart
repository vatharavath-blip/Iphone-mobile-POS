import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../models/table_model.dart';
import '../menu/menu_provider.dart';
import '../tables/table_provider.dart';
import 'order_provider.dart';

class OrderScreen extends StatefulWidget {
  final TableModel table;

  const OrderScreen({super.key, required this.table});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  String _selectedCategory = 'ទាំងអស់ (All)';

  @override
  Widget build(BuildContext context) {
    final menuProvider = Provider.of<MenuProvider>(context);
    final orderProvider = Provider.of<OrderProvider>(context);
    final tableProvider = Provider.of<TableProvider>(context, listen: false);
    final currencyFormat = NumberFormat('#,##0', 'en_US');

    final cartItems = orderProvider.getCartForTable(widget.table.id!);
    final totalUsd = orderProvider.getCartTotalForTable(widget.table.id!);
    final totalKhr = (totalUsd * 4100).round();

    final filteredFoods = menuProvider.foodItems.where((item) {
      return _selectedCategory == 'ទាំងអស់ (All)' || item.category == _selectedCategory;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.table_restaurant, color: AppColors.primaryAmber),
            const SizedBox(width: 8),
            Text('ការកម្មង់ - តុ ${widget.table.number}'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Category Chips Filter
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: MenuProvider.categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = MenuProvider.categories[index];
                final isSelected = _selectedCategory == cat;

                return ChoiceChip(
                  showCheckmark: false,
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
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

          // Menu Grid for selecting items
          Expanded(
            flex: 5,
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: filteredFoods.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.5,
              ),
              itemBuilder: (context, index) {
                final food = filteredFoods[index];
                return Card(
                  child: InkWell(
                    onTap: () {
                      orderProvider.addToCart(widget.table.id!, food);
                      tableProvider.updateTableStatus(widget.table.id!, TableStatus.occupied);
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            food.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            food.category,
                            style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                          ),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '\$${food.price.toStringAsFixed(2)}',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryAmber, fontSize: 14),
                              ),
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryAmber,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.add, size: 16, color: Colors.black),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const Divider(height: 1, color: AppColors.cardBorder),

          // Order Items Cart Panel
          Expanded(
            flex: 4,
            child: Container(
              color: AppColors.cardBackground,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    color: AppColors.cardElevated,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('បញ្ជីអាហារកុម្មង់ (Order Summary):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        Text('${cartItems.fold(0, (s, i) => s + i.qty)} មុខ', style: const TextStyle(color: AppColors.primaryAmber, fontWeight: FontWeight.bold, fontSize: 13)),
                      ],
                    ),
                  ),

                  Expanded(
                    child: cartItems.isEmpty
                        ? const Center(
                            child: Text(
                              'សូមជ្រើសរើសមុខម្ហូបខាងលើដើម្បីបន្ថែម',
                              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(12),
                            itemCount: cartItems.length,
                            separatorBuilder: (_, __) => const Divider(color: AppColors.cardBorder, height: 1),
                            itemBuilder: (context, index) {
                              final item = cartItems[index];
                              return Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                        Text('\$${item.price.toStringAsFixed(2)} x ${item.qty}', style: const TextStyle(fontSize: 11, color: AppColors.primaryAmber)),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.remove_circle_outline, size: 18, color: AppColors.textMuted),
                                        onPressed: () => orderProvider.updateQuantity(widget.table.id!, item.foodId, -1),
                                      ),
                                      Text('${item.qty}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                      IconButton(
                                        icon: const Icon(Icons.add_circle_outline, size: 18, color: AppColors.primaryAmber),
                                        onPressed: () => orderProvider.updateQuantity(widget.table.id!, item.foodId, 1),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            },
                          ),
                  ),

                  // Footer Checkout Bar
                  if (cartItems.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(
                        color: AppColors.cardElevated,
                        border: Border(top: BorderSide(color: AppColors.cardBorder)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('សរុប: \$${totalUsd.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primaryAmber)),
                                Text('${currencyFormat.format(totalKhr)} ៛', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                              ],
                            ),
                          ),

                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryAmber,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            ),
                            onPressed: () async {
                              final confirmed = await showDialog<bool>(
                                context: context,
                                builder: (context) => ConfirmDialog(
                                  title: 'បញ្ជាក់ការគិតប្រាក់ (Checkout)?',
                                  content: 'តើអ្នកពិតជាចង់គិតប្រាក់ចំនួន \$${totalUsd.toStringAsFixed(2)} សម្រាប់តុ ${widget.table.number} នេះមែនទេ?',
                                  confirmText: 'គិតប្រាក់ (Checkout)',
                                  confirmColor: AppColors.accentGreen,
                                ),
                              );

                              if (confirmed == true) {
                                final orderId = await orderProvider.checkoutOrder(
                                  table: widget.table,
                                  total: totalUsd,
                                );

                                if (mounted && orderId != null) {
                                  await tableProvider.fetchTables();
                                  Navigator.pop(context);

                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Row(
                                        children: [
                                          Icon(Icons.check_circle, color: AppColors.accentGreen),
                                          SizedBox(width: 8),
                                          Text('គិតប្រាក់ជោគជ័យ! (Checkout Successful)'),
                                        ],
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                            icon: const Icon(Icons.shopping_bag_outlined, size: 20),
                            label: const Text('Checkout', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
