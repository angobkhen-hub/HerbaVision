import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_animations.dart';
import '../theme/herba_ui.dart';
import 'login_screen.dart';

const double _kWide = 900;

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _goLogin(BuildContext context) => Navigator.of(context)
      .push(MaterialPageRoute(builder: (_) => const LoginScreen()));

  void _goRegister(BuildContext context) => Navigator.of(context)
      .push(MaterialPageRoute(
          builder: (_) => const LoginScreen(startInRegister: true)));

  void _goGuest(BuildContext context) =>
      context.read<AuthState>().continueAsGuest();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: HerbaBackdrop(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) {
              final wide = c.maxWidth >= _kWide;
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                    horizontal: wide ? 40 : 20, vertical: 20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _topBar(context),
                        SizedBox(height: wide ? 60 : 36),
                        _hero(context, wide),
                        SizedBox(height: wide ? 60 : 40),
                        _steps(wide),
                        SizedBox(height: wide ? 80 : 50),
                        _choice(context, wide),
                        const SizedBox(height: 40),
                        Center(
                          child: Text(
                            'For general information only. Not medical advice.',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.textMuted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    return Row(
      children: [
        HerbaLogo(size: 52),
        const SizedBox(width: 14),
        Text(
          'HerbaVision',
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            color: AppColors.textPrimary,
          ),
        ),
        const Spacer(),
        TextButton(
          onPressed: () => _goLogin(context),
          child: const Text('Sign in'),
        ),
      ],
    );
  }

  Widget _hero(BuildContext context, bool wide) {
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: const [
            HerbaPill('Real-time', icon: Icons.bolt_rounded),
          ],
        ),
        const SizedBox(height: 22),
        Text(
          'Identify herbal plants\nwith a single leaf photo.',
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: wide ? 52 : 34,
            height: 1.08,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.6,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520), 
          child: Text(
            'Upload a photo of a leaf and HerbaVision tells you what it is, '
            'whether it is herbal, and what it is traditionally used for.',
            style: TextStyle(
              fontSize: 16,
              height: 1.55,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 28),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            NeonButton(
              onPressed: () => _goLogin(context),
              icon: Icons.login_rounded,
              label: 'Sign in',
            ),
            OutlinedButton(
              onPressed: () => _goGuest(context),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 18,
                ),
              ),
              child: const Text('Continue as guest'),
            ),
          ],
        ),
      ],
    );

    final visual = Center(
      child: ScanReticle(
        size: wide ? 320 : 220,
        color: AppColors.emerald,
      ),
    );

    return FadeSlideIn(
      child: wide
          ? Row(
              children: [
                Expanded(flex: 3, child: texts),
                const SizedBox(width: 30),
                Expanded(flex: 2, child: visual),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                texts,
                const SizedBox(height: 30),
                visual,
              ],
            ),
    );
  }

  Widget _choice(BuildContext context, bool wide) {
    final guest = _ChoiceCard(
      icon: Icons.person_outline_rounded,
      color: AppColors.cyan,
      title: 'Continue as guest',
      subtitle: 'Try it now. No account needed.',
      perks: const [
        _Perk('Scan and identify leaves', true),
        _Perk('Browse the herb library', true),
        _Perk('Scan history saved', false),
        _Perk('Dashboard stats and weekly activity', false),
      ],
      buttonLabel: 'Continue as guest',
      outlined: true,
      onPressed: () => _goGuest(context),
    );

    final account = _ChoiceCard(
      icon: Icons.verified_user_outlined,
      color: AppColors.lime,
      title: 'Sign in or sign up',
      subtitle: 'Get the full experience.',
      badge: 'Recommended',
      perks: const [
        _Perk('Scan and identify leaves', true),
        _Perk('Browse the herb library', true),
        _Perk('Every scan saved to your history', true),
        _Perk('Stats: total scans, species, avg. confidence', true),
        _Perk('Weekly scan activity chart', true),
      ],
      buttonLabel: 'Sign in',
      secondaryLabel: 'Create account',
      onPressed: () => _goLogin(context),
      onSecondary: () => _goRegister(context),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Choose how to start'),
        const SizedBox(height: 18),
        wide
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: guest),
                    const SizedBox(width: 20),
                    Expanded(child: account),
                  ],
                ),
              )
            : Column(
                children: [
                  account,
                  const SizedBox(height: 14),
                  guest,
                ],
              ),
      ],
    );
  }

  Widget _steps(bool wide) {
    const steps = [
      _Step(
        '01',
        'Upload',
        'Choose a clear photo of a single leaf.',
      ),
      _Step(
        '02',
        'Analyze',
        'The vision core compares it with known species.',
      ),
      _Step(
        '03',
        'Learn',
        'See the name, confidence and plant information.',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('How it works'),
        const SizedBox(height: 18),
        wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < steps.length; i++) ...[
                    if (i > 0) const SizedBox(width: 16),
                    Expanded(child: steps[i]),
                  ],
                ],
              )
            : Column(
                children: [
                  for (final s in steps)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: s,
                    ),
                ],
              ),
      ],
    );
  }

  Widget _sectionTitle(String text) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 18,
          decoration: BoxDecoration(
            gradient: AppColors.brandGradient,
            borderRadius: BorderRadius.circular(100),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          text,
          style: TextStyle(
            fontFamily: 'Sora',
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _Perk {
  final String text;
  final bool included;

  const _Perk(this.text, this.included);
}

class _ChoiceCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String? badge;
  final List<_Perk> perks;
  final String buttonLabel;
  final String? secondaryLabel;
  final bool outlined;
  final VoidCallback onPressed;
  final VoidCallback? onSecondary;

  const _ChoiceCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.perks,
    required this.buttonLabel,
    required this.onPressed,
    this.badge,
    this.secondaryLabel,
    this.outlined = false,
    this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: color.withAlpha(badge != null ? 120 : 50),
          width: badge != null ? 1.4 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withAlpha(28),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 22,
                ),
              ),
              const Spacer(),
              if (badge != null)
                HerbaPill(badge!, color: color),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 13.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          for (final p in perks)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    p.included
                        ? Icons.check_circle_rounded
                        : Icons.remove_circle_outline_rounded,
                    size: 18,
                    color: p.included
                        ? color
                        : AppColors.textMuted,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      p.text,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.4,
                        color: p.included
                            ? AppColors.textPrimary
                            : AppColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: outlined
                ? OutlinedButton(
                    onPressed: onPressed,
                    child: Text(buttonLabel),
                  )
                : ElevatedButton(
                    onPressed: onPressed,
                    child: Text(buttonLabel),
                  ),
          ),
          if (secondaryLabel != null) ...[
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: onSecondary,
                child: Text(secondaryLabel!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final String number;
  final String title;
  final String text;

  const _Step(this.number, this.title, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          number,
          style: TextStyle(
            fontFamily: 'JetBrainsMono',
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: AppColors.lime,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                text,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}