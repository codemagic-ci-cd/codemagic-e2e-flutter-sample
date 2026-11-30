class Drink {
  const Drink(this.id, this.name, this.note, this.cents);
  final String id;
  final String name;
  final String note;
  final int cents;
}

const drinks = <Drink>[
  Drink('espresso', 'Espresso', 'Double shot, dark roast', 300),
  Drink('flat-white', 'Flat white', 'Velvety milk, two shots', 420),
  Drink('cortado', 'Cortado', 'Equal parts espresso and milk', 380),
  Drink('cold-brew', 'Cold brew', 'Steeped for 18 hours', 450),
  Drink('matcha', 'Matcha latte', 'Ceremonial grade, oat milk', 500),
];

Drink drinkById(String id) => drinks.firstWhere((d) => d.id == id);

String money(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';

/// The sign-in code. A real app emails this; the sample shows it on screen
/// so the tests and the agent need no mail server.
const demoCode = '424242';
