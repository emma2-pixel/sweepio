import 'package:flutter/material.dart';

class ShopPage extends StatelessWidget {
  const ShopPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Magasin')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: const [
          _ShopItem(title: 'Tableau', price: 30),
          _ShopItem(title: 'Chandelier', price: 75),
          _ShopItem(title: 'Table', price: 50),
          _ShopItem(title: 'Lit', price: 100),
        ],
      ),
    );
  }
}

class _ShopItem extends StatelessWidget {
  const _ShopItem({required this.title, required this.price});
  final String title;
  final int price;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Center(child: Text('$title\n$price coins', textAlign: TextAlign.center)),
    );
  }
}
