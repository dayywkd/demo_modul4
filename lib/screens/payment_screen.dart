import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../services/order_service.dart';

class PaymentScreen extends StatefulWidget {
  @override
  _PaymentScreenState createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedPaymentMethod = 'cash';
  final _customerNameController = TextEditingController();

  final List<Map<String, dynamic>> _paymentMethods = [
    {'value': 'cash', 'label': 'Tunai', 'icon': Icons.money},
    {'value': 'qris', 'label': 'QRIS', 'icon': Icons.qr_code},
    {'value': 'debit', 'label': 'Kartu Debit', 'icon': Icons.credit_card},
    {'value': 'credit', 'label': 'Kartu Kredit', 'icon': Icons.credit_score},
  ];

  @override
  Widget build(BuildContext context) {
    final orderService = Provider.of<OrderService>(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        title: Text('Pembayaran')
            .animate()
            .fadeIn(duration: 500.ms)
            .slideX(begin: -0.5),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Summary
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ringkasan Pesanan',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.5),
                    SizedBox(height: 12),
                    ...orderService.cartItems
                        .map((item) => Padding(
                              padding: EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${item.menuItem.name} (${item.quantity}x)',
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  Text(
                                    'Rp ${item.totalPrice.toStringAsFixed(0)}',
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ))
                        .toList(), // Tambahkan .toList() di sini
                    Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total:',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                color: Theme.of(context).primaryColorDark,
                              ),
                        ),
                        Text(
                          'Rp ${orderService.cartTotal.toStringAsFixed(0)}',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium
                              ?.copyWith(
                                color: Theme.of(context).primaryColorDark,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    )
                        .animate()
                        .fadeIn(delay: 300.ms)
                        .scale(begin: const Offset(0.9, 0.9)), // Diperbaiki
                  ],
                ),
              ),
            ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.5),

            SizedBox(height: 20),

            // Customer Name
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nama Pelanggan (Opsional)',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ).animate().fadeIn(delay: 400.ms),
                    SizedBox(height: 12),
                    TextField(
                      controller: _customerNameController,
                      decoration: InputDecoration(
                        hintText: 'Masukkan nama pelanggan...',
                        border: OutlineInputBorder(),
                      ),
                    ).animate().fadeIn(delay: 500.ms).slideX(begin: 0.5),
                  ],
                ),
              ),
            ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.5),

            SizedBox(height: 20),

            // Payment Method
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Metode Pembayaran',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ).animate().fadeIn(delay: 600.ms),
                    SizedBox(height: 12),
                    ..._paymentMethods
                        .map((method) => RadioListTile(
                              value: method['value'] as String,
                              groupValue: _selectedPaymentMethod,
                              onChanged: (value) {
                                setState(() {
                                  _selectedPaymentMethod = value.toString();
                                });
                              },
                              title: Row(
                                children: [
                                  Icon(method['icon'] as IconData,
                                      color: Theme.of(context).primaryColor),
                                  SizedBox(width: 8),
                                  Text(method['label'] as String),
                                ],
                              ),
                            ))
                        .toList(), // Tambahkan .toList() di sini
                  ],
                ),
              ),
            ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.5),

            SizedBox(height: 30),

            // Pay Button
            ElevatedButton(
              onPressed: () async {
                await orderService.createOrder(
                  paymentMethod: _selectedPaymentMethod,
                  customerName: _customerNameController.text.isEmpty
                      ? null
                      : _customerNameController.text,
                );

                // Show success dialog
                await showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green),
                        SizedBox(width: 8),
                        Text('Pembayaran Berhasil'),
                      ],
                    ),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pesanan telah berhasil diproses.'),
                        SizedBox(height: 8),
                        Text(
                          'Total: Rp ${orderService.cartTotal.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.of(context)
                              .popUntil((route) => route.isFirst);
                        },
                        child: Text('Kembali ke Menu'),
                      ),
                    ],
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Colors.white,
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                minimumSize: Size(size.width, 55),
              ),
              child: Text(
                'Konfirmasi Pembayaran',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            )
                .animate()
                .fadeIn(delay: 800.ms)
                .scale(begin: const Offset(0.9, 0.9)), // Diperbaiki
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    super.dispose();
  }
}
