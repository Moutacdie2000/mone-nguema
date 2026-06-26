import 'package:flutter/material.dart';

import 'screens/splash.dart';
import 'screens/login.dart';
import 'screens/dashboard.dart';
import 'screens/stock.dart';
import 'screens/stock_detail.dart';
import 'screens/finances.dart';
import 'screens/calendrier.dart';
import 'screens/event_detail.dart';
import 'screens/personnel.dart';
import 'screens/payslip.dart';
import 'screens/performances.dart';
import 'screens/profile.dart';
import 'screens/points_vente.dart';
import 'screens/store_detail.dart';
import 'screens/chat.dart';
import 'screens/chat_thread.dart';
import 'screens/notifications.dart';
import 'screens/settings.dart';
import 'screens/caisse.dart';
import 'screens/production.dart';
import 'screens/search.dart';
import 'screens/sitemap.dart';
import 'screens/types.dart';
import 'screens/utilisateurs.dart';

/// Table de routes de l'application.
class AppRoutes {
  static const splash        = '/';
  static const login         = '/login';
  static const dashboard     = '/dashboard';
  static const stock         = '/stock';
  static const stockDetail   = '/stock/detail';
  static const finances      = '/finances';
  static const calendar      = '/calendar';
  static const eventDetail   = '/calendar/event';
  static const personnel     = '/personnel';
  static const payslip       = '/personnel/payslip';
  static const performances  = '/performances';
  static const profile       = '/performances/profile';
  static const pdv           = '/stores';
  static const storeDetail   = '/stores/detail';
  static const chat          = '/chat';
  static const chatThread    = '/chat/thread';
  static const notifications = '/notifications';
  static const settings      = '/settings';
  static const caisse        = '/caisse';
  static const production    = '/production';
  static const search        = '/search';
  static const sitemap       = '/sitemap';
  static const types         = '/settings/types';
  static const utilisateurs  = '/admin/users';

  static Route<dynamic> onGenerateRoute(RouteSettings routeSettings) {
    final builders = <String, WidgetBuilder>{
      splash:        (_) => const SplashScreen(),
      login:         (_) => const LoginScreen(),
      dashboard:     (_) => const DashboardScreen(),
      stock:         (_) => const StockScreen(),
      stockDetail:   (_) => const StockDetailScreen(),
      finances:      (_) => const FinancesScreen(),
      calendar:      (_) => const CalendrierScreen(),
      eventDetail:   (_) => const EventDetailScreen(),
      personnel:     (_) => const PersonnelScreen(),
      payslip:       (_) => const PayslipScreen(),
      performances:  (_) => const PerformancesScreen(),
      profile:       (_) => const EmployeeProfileScreen(),
      pdv:           (_) => const PointsVenteScreen(),
      storeDetail:   (_) => const StoreDetailScreen(),
      chat:          (_) => const ChatScreen(),
      chatThread:    (_) => const ChatThreadScreen(),
      notifications: (_) => const NotificationsScreen(),
      settings:      (_) => const SettingsScreen(),
      caisse:        (_) => const CaisseScreen(),
      production:    (_) => const ProductionScreen(),
      search:        (_) => const SearchScreen(),
      sitemap:       (_) => const SitemapScreen(),
      types:         (_) => const TypesScreen(),
      utilisateurs:  (_) => const UtilisateursScreen(),
    };
    final builder = builders[routeSettings.name];
    if (builder == null) {
      return MaterialPageRoute(
        builder: (_) => Scaffold(
          body: Center(child: Text('Route inconnue : ${routeSettings.name}')),
        ),
      );
    }
    return MaterialPageRoute(builder: builder, settings: routeSettings);
  }
}
