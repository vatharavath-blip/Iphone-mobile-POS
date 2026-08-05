import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
import 'order_detail_dialog.dart';
import 'report_provider.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reportProvider = Provider.of<ReportProvider>(context);
    final currencyFormat = NumberFormat('#,##0', 'en_US');
    final dateFormat = DateFormat('yyyy-MM-dd HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: const [
            Icon(Icons.bar_chart, color: AppColors.accentGold),
            SizedBox(width: 8),
            Text('របាយការណ៍លក់ (Sales Reports)'),
          ],
        ),
        actions: [
          if (reportProvider.salesOrders.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep, color: AppColors.accentRed),
              tooltip: 'Clear History (លុបប្រវត្តិ)',
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => const ConfirmDialog(
                    title: 'Clear History (លុបប្រវត្តិលក់)?',
                    content: 'តើអ្នកពិតជាចង់លុបប្រវត្តិលក់ទាំងអស់ចេញពីប្រព័ន្ធមែនទេ? (Are you sure you want to clear all sales history?)',
                    confirmText: 'Yes (លុប)',
                    cancelText: 'No (បោះបង់)',
                    confirmColor: AppColors.accentRed,
                  ),
                );

                if (confirmed == true) {
                  final success = await reportProvider.clearSalesHistory();
                  if (context.mounted && success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Row(
                          children: [
                            Icon(Icons.check_circle, color: AppColors.statusAvailable),
                            SizedBox(width: 8),
                            Text('បានលុបប្រវត្តិលក់ទាំងអស់រួចរាល់ (Sales History Cleared)'),
                          ],
                        ),
                      ),
                    );
                  }
                }
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // KPI Summary Cards
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.cardBackground,
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _kpiCard(
                        'លក់ថ្ងៃនេះ (Today)',
                        '\$${reportProvider.totalSalesToday.toStringAsFixed(2)}',
                        Icons.payments_outlined,
                        AppColors.accentGold,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _kpiCard(
                        'ចំនួនកុម្មង់ (Orders)',
                        '${reportProvider.totalOrdersFiltered}',
                        Icons.receipt_long,
                        AppColors.accentBlue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _kpiCard(
                  'មុខម្ហូបលក់ដាច់បំផុត (Best Selling Item)',
                  reportProvider.bestSellingItem,
                  Icons.star_outline,
                  AppColors.statusAvailable,
                  fullWidth: true,
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Date Filter & Clear History Header Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'ប្រវត្តិលក់ (Sales History):',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<DateRangeFilter>(
                  value: reportProvider.selectedFilter,
                  dropdownColor: AppColors.cardElevated,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(value: DateRangeFilter.today, child: Text('ថ្ងៃនេះ (Today)')),
                    DropdownMenuItem(value: DateRangeFilter.thisWeek, child: Text('សប្តាហ៍នេះ (This Week)')),
                    DropdownMenuItem(value: DateRangeFilter.thisMonth, child: Text('ខែនេះ (This Month)')),
                    DropdownMenuItem(value: DateRangeFilter.allTime, child: Text('ទាំងអស់ (All Time)')),
                  ],
                  onChanged: (val) {
                    if (val != null) reportProvider.setFilter(val);
                  },
                ),
              ],
            ),
          ),

          const Divider(color: AppColors.cardBorder),

          // Sales History Orders List
          Expanded(
            child: reportProvider.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.accentGold))
                : reportProvider.filteredOrders.isEmpty
                    ? const EmptyStateWidget(
                        icon: Icons.history,
                        title: 'គ្មានប្រវត្តិលក់ក្នុងកាលបរិច្ឆេទនេះទេ',
                        subtitle: 'ប្រវត្តិការលក់ដែលបានគិតប្រាក់រួចនឹងបង្ហាញនៅទីនេះ',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: reportProvider.filteredOrders.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final order = reportProvider.filteredOrders[index];
                          final khrTotal = (order.total * 4100).round();

                          return Card(
                            child: ListTile(
                              onTap: () {
                                showDialog(
                                  context: context,
                                  builder: (context) => OrderDetailDialog(order: order),
                                );
                              },
                              leading: CircleAvatar(
                                backgroundColor: AppColors.cardElevated,
                                child: Text(
                                  'តុ${order.tableNumber}',
                                  style: const TextStyle(fontSize: 11, color: AppColors.accentGold, fontWeight: FontWeight.bold),
                                ),
                              ),
                              title: Text(
                                'Order #${order.id} • \$${order.total.toStringAsFixed(2)}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                              subtitle: Text(
                                '${dateFormat.format(order.createdAt)} • ${order.items.length} មុខ',
                                style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                              ),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '\$${order.total.toStringAsFixed(2)}',
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.accentGold),
                                  ),
                                  Text(
                                    '${currencyFormat.format(khrTotal)} ៛',
                                    style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _kpiCard(String title, String value, IconData icon, Color color, {bool fullWidth = false}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardElevated,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
