import 'package:flutter/material.dart';

enum PasswordStrength { weak, fair, good, strong }

class PasswordCheck {
  final PasswordStrength strength;
  final List<String> issues;
  const PasswordCheck(this.strength, this.issues);
  bool get isAcceptable => issues.isEmpty;
}

class PasswordPolicy {
  static const int minLength = 6;
  static const int longLength = 10; // extra point on the meter

  static const _common = {
    'password', 'password1', '12345678', '123456789', '1234567890',
    'qwerty123', 'iloveyou', 'admin123', 'letmein123', 'welcome123',
    '123456', 'qwerty', 'abc123',
  };

  static PasswordCheck evaluate(String password, {String? email}) {
    final issues = <String>[];

    if (password.length < minLength) {
      issues.add('At least $minLength characters');
    }
    if (!RegExp(r'[a-z]').hasMatch(password)) issues.add('A lowercase letter');
    if (!RegExp(r'[A-Z]').hasMatch(password)) issues.add('An uppercase letter');
    if (!RegExp(r'\d').hasMatch(password)) issues.add('A number');
    if (!RegExp(r'[^A-Za-z0-9]').hasMatch(password)) {
      issues.add('A special character');
    }
    if (_common.contains(password.toLowerCase())) {
      issues.add('Not a commonly used password');
    }
    if (RegExp(r'(.)\1{3,}').hasMatch(password)) {
      issues.add('No long runs of the same character');
    }
    if (email != null && email.contains('@')) {
      final local = email.split('@').first.toLowerCase();
      if (local.length >= 3 && password.toLowerCase().contains(local)) {
        issues.add('Must not contain your email name');
      }
    }

    // Score for the meter
    var score = 0;
    if (password.length >= minLength) score++;
    if (password.length >= longLength) score++;
    if (RegExp(r'[a-z]').hasMatch(password) &&
        RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'\d').hasMatch(password)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;
    if (issues.isNotEmpty && score > 2) score = 2;

    final strength = switch (score) {
      <= 1 => PasswordStrength.weak,
      2 => PasswordStrength.fair,
      3 || 4 => PasswordStrength.good,
      _ => PasswordStrength.strong,
    };

    return PasswordCheck(strength, issues);
  }

  /// Use directly as a TextFormField validator.
  static String? validator(String? value, {String? email}) {
    if (value == null || value.isEmpty) return 'Enter a password';
    final check = evaluate(value, email: email);
    return check.isAcceptable ? null : 'Password is too weak';
  }
}

class PasswordStrengthMeter extends StatelessWidget {
  final String password;
  final String? email;

  /// Colour of the requirement lines. Pass `skin.muted` so it is readable on
  /// both the dark mobile sheet and the lime web card.
  final Color? textColor;

  const PasswordStrengthMeter({
    super.key,
    required this.password,
    this.email,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    if (password.isEmpty) return const SizedBox.shrink();

    final check = PasswordPolicy.evaluate(password, email: email);
    final (label, color, filled) = switch (check.strength) {
      PasswordStrength.weak => ('Weak', Colors.red, 1),
      PasswordStrength.fair => ('Fair', Colors.orange, 2),
      PasswordStrength.good => ('Good', Colors.lightGreen, 3),
      PasswordStrength.strong => ('Strong', Colors.green, 4),
    };

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < 4; i++)
                Expanded(
                  child: Container(
                    height: 5,
                    margin: EdgeInsets.only(right: i < 3 ? 4 : 0),
                    decoration: BoxDecoration(
                      color: i < filled ? color : Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          for (final issue in check.issues)
            Text(
              '• $issue',
              style: TextStyle(
                fontSize: 12,
                color: textColor ?? Colors.black54,
              ),
            ),
        ],
      ),
    );
  }
}