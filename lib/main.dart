import 'package:flutter/material.dart';

import 'screens/menu.dart';
import 'screens/sign_in.dart';
import 'state.dart';

void main() => runApp(const BeanlineApp());

class BeanlineApp extends StatefulWidget {
  const BeanlineApp({super.key});

  @override
  State<BeanlineApp> createState() => _BeanlineAppState();
}

class _BeanlineAppState extends State<BeanlineApp> {
  final _state = AppState();

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: 'Beanline',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF6F4E37),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        home: ListenableBuilder(
          listenable: _state,
          builder: (context, _) =>
              _state.signedIn ? const MenuScreen() : const SignInScreen(),
        ),
      ),
    );
  }
}
