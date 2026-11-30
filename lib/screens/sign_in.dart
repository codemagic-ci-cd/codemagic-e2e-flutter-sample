import 'package:flutter/material.dart';

import '../data.dart';
import '../semantics.dart';
import '../state.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  bool _codeSent = false;
  String? _emailError;
  String? _codeError;

  void _sendCode() {
    final value = _email.text.trim();
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
    setState(() {
      _emailError = ok ? null : 'enter a valid email.';
      _codeSent = ok;
    });
  }

  void _verify() {
    if (_code.text.trim() == demoCode) {
      AppScope.of(context).signIn(_email.text.trim());
    } else {
      setState(() => _codeError = 'that code is not right.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.coffee, size: 56, color: theme.colorScheme.primary),
                  const SizedBox(height: 12),
                  Semantics(
                    header: true,
                    child: Text('Beanline',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineLarge),
                  ),
                  const SizedBox(height: 4),
                  Text('Coffee, ordered ahead.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 32),
                  tid(
                    'email',
                    TextField(
                      controller: _email,
                      enabled: !_codeSent,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'email',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  if (_emailError != null) ...[
                    const SizedBox(height: 8),
                    tid(
                      'email-error',
                      Text(_emailError!,
                          style: TextStyle(color: theme.colorScheme.error)),
                    ),
                  ],
                  const SizedBox(height: 16),
                  if (!_codeSent)
                    tidButton(
                      'send-code',
                      FilledButton(
                          onPressed: _sendCode, child: const Text('send code')),
                    )
                  else ...[
                    tid(
                      'code-hint',
                      Text('We sent a code to ${_email.text.trim()}. '
                          'Demo code: $demoCode'),
                    ),
                    const SizedBox(height: 12),
                    tid(
                      'code',
                      TextField(
                        controller: _code,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'code',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    if (_codeError != null) ...[
                      const SizedBox(height: 8),
                      tid(
                        'code-error',
                        Text(_codeError!,
                            style: TextStyle(color: theme.colorScheme.error)),
                      ),
                    ],
                    const SizedBox(height: 16),
                    tidButton(
                      'verify',
                      FilledButton(
                          onPressed: _verify, child: const Text('verify')),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
