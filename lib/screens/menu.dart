import 'package:flutter/material.dart';

import '../data.dart';
import '../semantics.dart';
import '../state.dart';
import 'cart.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: tid('welcome', Text('hi, ${state.name}')),
        actions: [
          tidButton(
            'sign-out',
            TextButton(
              onPressed: state.signOut,
              child: const Text('sign out'),
            ),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.only(bottom: 96),
        itemCount: drinks.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final d = drinks[i];
          final count = state.cart[d.id] ?? 0;
          return tid(
            'item-${d.id}',
            ListTile(
              title: Text(d.name),
              subtitle: Text('${d.note} · ${money(d.cents)}'),
              trailing: tidButton(
                'add-${d.id}',
                IconButton.filledTonal(
                  onPressed: () => state.add(d.id),
                  icon: Badge(
                    isLabelVisible: count > 0,
                    label: Text('$count'),
                    child: const Icon(Icons.add),
                  ),
                  tooltip: 'add ${d.name}',
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: tidButton(
        'cart-button',
        FloatingActionButton.extended(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const CartScreen()),
          ),
          icon: const Icon(Icons.shopping_bag_outlined),
          label: Text(state.itemCount == 0
              ? 'view cart'
              : 'view cart · ${state.itemCount}'),
        ),
      ),
    );
  }
}
