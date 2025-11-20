import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/cart_item.dart';
import '../services/menu_service.dart';
import '../services/order_service.dart';
import '../widgets/menu_item_card.dart';
import '../widgets/category_chip.dart';
import 'cart_screen.dart';
import 'reports_screen.dart';

class MenuScreen extends StatefulWidget {
  @override
  _MenuScreenState createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final menuService = Provider.of<MenuService>(context);
    final orderService = Provider.of<OrderService>(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Café Delicia Menu')
            .animate()
            .fadeIn(duration: 500.ms)
            .slideX(begin: -0.5),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Stack(
            children: [
              // Contoh perbaikan untuk scale effect
              IconButton(
                icon: Icon(Icons.shopping_cart),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => CartScreen()),
                  ).then((_) => setState(() {}));
                },
              )
                  .animate()
                  .fadeIn(delay: 200.ms)
                  .scale(begin: const Offset(0.8, 0.8)),
              if (orderService.cartItems.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      orderService.cartItems.length.toString(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          IconButton(
            icon: Icon(Icons.bar_chart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ReportsScreen()),
              );
            },
          )
              .animate()
              .fadeIn(delay: 400.ms)
              .scale(begin: const Offset(0.8, 0.8)),
        ],
      ),
      body: Column(
        children: [
          // Categories
          Container(
            height: 60,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: menuService.categories.length,
              itemBuilder: (context, index) {
                final category = menuService.categories[index];
                return CategoryChip(
                  category: category,
                  isSelected: menuService.selectedCategory == category,
                  onTap: () => menuService.setCategory(category),
                ).animate().fadeIn(delay: (100 * index).ms).slideX(begin: 0.5);
              },
            ),
          ),

          // Today's Revenue
          Container(
            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: Theme.of(context).primaryColor.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pendapatan Hari Ini',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).primaryColorDark,
                          ),
                    ),
                    Text(
                      'Rp ${orderService.getTodayRevenue().toStringAsFixed(0)}',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: Theme.of(context).primaryColorDark,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                  ],
                ),
                Icon(
                  Icons.attach_money,
                  color: Theme.of(context).primaryColor,
                  size: 40,
                ),
              ],
            ),
          ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.5),

          // Menu Items
          Expanded(
            child: menuService.isLoading
                ? Center(
                    child: CircularProgressIndicator(
                        color: Theme.of(context).primaryColor),
                  )
                : GridView.builder(
                    padding: EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: size.width > 600 ? 3 : 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: menuService.filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = menuService.filteredItems[index];
                      return MenuItemCard(
                        menuItem: item,
                        onAddToCart: (quantity, notes) {
                          orderService.addToCart(
                            CartItem(
                              menuItem: item,
                              quantity: quantity,
                              notes: notes,
                            ),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content:
                                  Text('${item.name} ditambahkan ke keranjang'),
                              backgroundColor: Theme.of(context).primaryColor,
                            ),
                          );
                        },
                      )
                          .animate()
                          .fadeIn(delay: (100 * index).ms)
                          .scale(begin: const Offset(0.8, 0.8));
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
