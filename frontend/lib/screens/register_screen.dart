import 'package:flutter/material.dart';

import 'login_screen.dart';

/// "Create account" is not a separate page any more. It opens the same screen
/// as Log in, with the card already switched to Create account, so both paths
/// look and behave exactly the same.
///
/// Kept as a thin wrapper so existing `RegisterScreen()` call sites still work.
class RegisterScreen extends StatelessWidget {
  /// Kept for compatibility; the shared screen is always shown as a full page.
  final bool popup;

  const RegisterScreen({super.key, this.popup = false});

  @override
  Widget build(BuildContext context) {
    return const LoginScreen(startInRegister: true);
  }
}
