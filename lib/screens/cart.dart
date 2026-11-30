import 'package:flutter/material.dart';

import '../data.dart';
import '../semantics.dart';
import '../state.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final ids = state.cart.keys.toList();
    return Scaffold(
      appBar: AppBar(title: const Text('your cart')),
      body: ids.isEmpty
          ? Center(child: tid('cart-empty', const Text('your cart is empty.')))
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    children: [
                      for (final id in ids)
                        tid(
                          'line-$id',
                          ListTile(
                            title: Text(drinkById(id).name),
                            subtitle: Text(money(drinkById(id).cents)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                tidButton(
                                  'dec-$id',
                                  IconButton(
                                    onPressed: () => state.remove(id),
                                    icon: const Icon(Icons.remove),
                                    tooltip: 'remove one ${drinkById(id).name}',
                                  ),
                                ),
                                tid('qty-$id', Text('${state.cart[id]}')),
                                tidButton(
                                  'inc-$id',
                                  IconButton(
                                    onPressed: () => state.add(id),
                                    icon: const Icon(Icons.add),
                                    tooltip: 'add one ${drinkById(id).name}',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('total'),
                          tid('cart-total', Text(money(state.totalCents))),
                        ],
                      ),
                      const SizedBox(height: 12),
                      tidButton(
                        'place-order',
                        FilledButton(
                          onPressed: () {
                            final n = state.placeOrder();
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                  builder: (_) => ConfirmationScreen(number: n)),
                            );
                          },
                          child: const Text('place order'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({super.key, required this.number});
  final int number;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle,
                  size: 64, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 16),
              tid('order-confirmation',
                  Text('order #$number is on its way',
                      style: Theme.of(context).textTheme.titleLarge)),
              const SizedBox(height: 24),
              tidButton(
                'back-to-menu',
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('back to menu'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
