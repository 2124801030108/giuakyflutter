import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:badges/badges.dart' as badges;
import '../store/app_provider.dart';

class CartIconBadge extends StatelessWidget {
  const CartIconBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<AppProvider>().cartItems.length;

    return IconButton(
      icon: badges.Badge(
        showBadge: cartCount > 0,
        badgeContent: Text(
          cartCount.toString(),
          style: const TextStyle(color: Colors.white, fontSize: 10),
        ),
        child: const Icon(Icons.shopping_cart),
      ),
      onPressed: () {
        Navigator.pushNamed(context, '/cart');
      },
    );
  }
}
