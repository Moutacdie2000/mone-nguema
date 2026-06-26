import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'routes.dart';
import 'services/auth_service.dart';
import 'services/sync_service.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Restaure la session persistée (rôle + utilisateur + jeton) avant le premier rendu — Jalon 1.
  await authService.restaurerSession();
  // Amorce le compte administrateur par défaut au 1er lancement (A2-AUTH).
  await authService.assurerAdminParDefaut();
  // Démarre la synchronisation réelle (passe immédiate + minuteur 20 s).
  syncService.demarrer();
  // Edge-to-edge — la barre d'état Android est transparente,
  // les icônes claires se posent par-dessus le fond bleu MONE.
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: MoneTokens.ink,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const MoneApp());
}

class MoneApp extends StatefulWidget {
  const MoneApp({super.key});

  @override
  State<MoneApp> createState() => _MoneAppState();
}

class _MoneAppState extends State<MoneApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Relance une synchronisation au retour au premier plan : l'appareil a pu
  /// retrouver le réseau pendant que l'application était en arrière-plan.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      syncService.synchroniser();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MONE Nguema',
      debugShowCheckedModeBanner: false,
      theme: buildMoneTheme(),
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
