import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../services/order_service.dart';

class ReportsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final orderService = Provider.of<OrderService>(context);
    final todayOrders = orderService.getTodayOrders();
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: Text('Laporan Penjualan')
            .animate()
            .fadeIn(duration: 500.ms)
            .slideX(begin: -0.5),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: orderService.isLoading
          ? Center(
              child: CircularProgressIndicator(
                  color: Theme.of(context).primaryColor),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary Cards
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryCard(
                          context,
                          'Total Pesanan Hari Ini',
                          todayOrders.length.toString(),
                          Icons.receipt_long,
                        ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.5),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _buildSummaryCard(
                          context,
                          'Total Pendapatan',
                          'Rp ${orderService.getTodayRevenue().toStringAsFixed(0)}',
                          Icons.attach_money,
                        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.5),
                      ),
                    ],
                  ),

                  SizedBox(height: 20),

                  // Today's Orders
                  Text(
                    'Pesanan Hari Ini',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ).animate().fadeIn(delay: 300.ms).slideX(begin: -0.5),

                  SizedBox(height: 12),

                  if (todayOrders.isEmpty)
                    Container(
                      padding: EdgeInsets.all(40),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border:
                            Border.all(color: Colors.grey[300] ?? Colors.grey),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.receipt_long,
                            size: 60,
                            color: Colors.grey[400],
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Belum ada pesanan hari ini',
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                          ),
                        ],
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 400.ms)
                        .scale(begin: Offset(0.8, 0.8))
                  else
                    ...todayOrders
                        .map((order) => Card(
                              margin: EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Order #${order.id.substring(order.id.length - 6)}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineMedium
                                              ?.copyWith(
                                                color: Theme.of(context)
                                                    .primaryColorDark,
                                              ),
                                        ),
                                        Text(
                                          order.formattedTime,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                color: Colors.grey[600],
                                              ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8),
                                    if (order.customerName != null)
                                      Text(
                                        'Pelanggan: ${order.customerName}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium,
                                      ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Metode: ${_getPaymentMethodText(order.paymentMethod)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                    SizedBox(height: 8),
                                    ...order.items.take(2).map((item) => Text(
                                          '• ${item.menuItem.name} (${item.quantity}x) - Rp ${item.totalPrice.toStringAsFixed(0)}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium,
                                        )),
                                    if (order.items.length > 2)
                                      Text(
                                        '... dan ${order.items.length - 2} item lainnya',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: Colors.grey[600],
                                            ),
                                      ),
                                    SizedBox(height: 8),
                                    Divider(),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Total:',
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineMedium,
                                        ),
                                        Text(
                                          'Rp ${order.totalAmount.toStringAsFixed(0)}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .headlineMedium
                                              ?.copyWith(
                                                color: Theme.of(context)
                                                    .primaryColorDark,
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            )
                                .animate(
                                    delay:
                                        (400 + todayOrders.indexOf(order) * 100)
                                            .ms)
                                .fadeIn()
                                .slideX(begin: 0.5))
                        .toList(),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryCard(
      BuildContext context, String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  color: Theme.of(context).primaryColor,
                  size: 30,
                ),
                Text(
                  value,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Theme.of(context).primaryColorDark,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
        ),
      ),
    );
  }

  String _getPaymentMethodText(String? method) {
    switch (method) {
      case 'cash':
        return 'Tunai';
      case 'qris':
        return 'QRIS';
      case 'debit':
        return 'Kartu Debit';
      case 'credit':
        return 'Kartu Kredit';
      default:
        return 'Tunai';
    }
  }
}
