import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../models/table_model.dart';
import '../order/order_screen.dart';
import 'add_table_dialog.dart';
import 'table_provider.dart';

class TablesScreen extends StatelessWidget {
  const TablesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tableProvider = Provider.of<TableProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: const [
            Icon(Icons.temple_buddhist, color: AppColors.accentGold, size: 20),
            SizedBox(width: 8),
            Text('គ្រប់គ្រងតុ (Table Management)'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => const AddTableDialog(),
          );
        },
        backgroundColor: AppColors.accentGold,
        foregroundColor: AppColors.brandGreen,
        icon: const Icon(Icons.add),
        label: const Text('បន្ថែមតុ (Add Table)', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // Compact 3-Across Summary Cards
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: _compactStatCard('តុសរុប', '${tableProvider.totalTables}', AppColors.textPrimary),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _compactStatCard('ទំនេរ', '${tableProvider.availableTablesCount}', AppColors.statusAvailable),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _compactStatCard('មានភ្ញៀវ', '${tableProvider.occupiedTablesCount}', AppColors.statusOccupied),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // Grid View of Table Cards
          Expanded(
            child: tableProvider.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.accentGold))
                : tableProvider.tables.isEmpty
                    ? EmptyStateWidget(
                        icon: Icons.table_restaurant_outlined,
                        title: 'No tables yet — add one to get started',
                        subtitle: 'សូមចុចប៊ូតុង "បន្ថែមតុ" ខាងក្រោមដើម្បីបង្កើតតុថ្មី',
                        actionButton: ElevatedButton.icon(
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => const AddTableDialog(),
                            );
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('បន្ថែមតុថ្មី'),
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 80),
                        itemCount: tableProvider.tables.length,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 1.15,
                        ),
                        itemBuilder: (context, index) {
                          final table = tableProvider.tables[index];
                          final isOccupied = table.status == TableStatus.occupied;
                          final statusColor = isOccupied ? AppColors.statusOccupied : AppColors.statusAvailable;

                          // Context mock for occupied tables
                          final guestCount = (index % 3) + 2;
                          final elapsedTime = ((index + 1) * 12) % 45 + 5;

                          return Container(
                            decoration: BoxDecoration(
                              color: AppColors.bgSurface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.cardBorder, width: 1),
                            ),
                            child: Stack(
                              children: [
                                // 3px Left-Edge Accent Bar in Status Color
                                Positioned(
                                  top: 0,
                                  bottom: 0,
                                  left: 0,
                                  child: Container(
                                    width: 3,
                                    decoration: BoxDecoration(
                                      color: statusColor,
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(12),
                                        bottomLeft: Radius.circular(12),
                                      ),
                                    ),
                                  ),
                                ),

                                InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => OrderScreen(table: table),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              'តុ ${table.number}',
                                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                                            ),

                                            // Muted Trash Icon
                                            IconButton(
                                              padding: EdgeInsets.zero,
                                              constraints: const BoxConstraints(),
                                              icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.textMuted),
                                              onPressed: () async {
                                                final confirmed = await showDialog<bool>(
                                                  context: context,
                                                  builder: (context) => ConfirmDialog(
                                                    title: 'លុបតុ?',
                                                    content: 'តើអ្នកពិតជាចង់លុប តុ ${table.number} នេះមែនទេ?',
                                                  ),
                                                );
                                                if (confirmed == true && table.id != null) {
                                                  await tableProvider.deleteTable(table.id!);
                                                }
                                              },
                                            ),
                                          ],
                                        ),

                                        const SizedBox(height: 6),

                                        // Soft Pill Badge with Dot
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: statusColor.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Container(
                                                width: 6,
                                                height: 6,
                                                decoration: BoxDecoration(
                                                  color: statusColor,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                              const SizedBox(width: 5),
                                              Text(
                                                isOccupied ? 'មានភ្ញៀវ' : 'ទំនេរ',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                  color: statusColor,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        const Spacer(),

                                        // Extra Context for Occupied Tables
                                        if (isOccupied)
                                          Text(
                                            '$guestCount នាក់ · $elapsedTime នាទី',
                                            style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                                          )
                                        else
                                          const Text(
                                            'ទំនេរស្អាត',
                                            style: TextStyle(fontSize: 10, color: AppColors.textMuted),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _compactStatCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
