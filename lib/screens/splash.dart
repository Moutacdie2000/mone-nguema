import 'package:flutter/material.dart';
import '../app_state.dart';
import '../routes.dart';
import '../theme.dart';
import '../widgets/crown_mark.dart';
import '../widgets/shared.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..forward();
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) {
        // Restauration faite dans main() : on saute le login si déjà connecté.
        Navigator.pushReplacementNamed(
          context, AppState.connecte ? AppRoutes.dashboard : AppRoutes.login);
      }
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoneTokens.ink,
      body: MoneBackground(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CrownMark(size: 170),
              const SizedBox(height: 14),
              Text('MONE', style: MoneFonts.serif(size: 38, weight: FontWeight.w600, color: Colors.white, letterSpacing: 6)),
              const SizedBox(height: 4),
              Text('Nguema · Maison de confiserie',
                style: MoneFonts.serif(size: 14, color: MoneTokens.goldSoft, style: FontStyle.italic)),
              const SizedBox(height: 28),
              Container(
                width: 140, height: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, MoneTokens.gold, Colors.transparent],
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Container(
                width: 200,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  color: Colors.white.withOpacity(0.08),
                ),
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (_, __) => FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: _ctrl.value,
                    child: Container(
                      height: 3,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(100),
                        gradient: const LinearGradient(
                          colors: [MoneTokens.gold, MoneTokens.goldSoft],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              AnimatedBuilder(
                animation: _ctrl,
                builder: (_, __) => Text(
                  'CHARGEMENT · ${(_ctrl.value * 100).toInt()}%',
                  style: MoneFonts.mono(size: 9, color: MoneTokens.steel.withOpacity(0.6), letterSpacing: 3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
