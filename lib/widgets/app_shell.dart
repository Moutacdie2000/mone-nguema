import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme.dart';
import '../routes.dart';
import '../app_state.dart';
import '../models.dart';
import '../data/local_db.dart';
import '../data/repositories/notification_repository.dart';
import '../services/sync_service.dart';
import 'shared.dart';

/// Shell standard — fond bleu MONE, AppBar transparent edge-to-edge,
/// drawer latéral, bouton recherche + notifications, bottom nav 5 onglets.
class AppShell extends StatelessWidget {
  final String currentRoute;
  final Widget child;
  final bool showAppBar;
  final FloatingActionButton? fab;

  const AppShell({
    super.key,
    required this.currentRoute,
    required this.child,
    this.showAppBar = true,
    this.fab,
  });

  static const _bottomTabs = <(String, IconData, String)>[
    ('Accueil',  Icons.dashboard_outlined,        AppRoutes.dashboard),
    ('Stock',    Icons.inventory_2_outlined,      AppRoutes.stock),
    ('Finances', Icons.payments_outlined,         AppRoutes.finances),
    ('Chat',     Icons.chat_bubble_outline,       AppRoutes.chat),
  ];

  static DateTime? _dernierAppuiRetour;

  @override
  Widget build(BuildContext context) {
    final inBottomTabs = _bottomTabs.any((t) => t.$3 == currentRoute);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) => _gererRetour(context, didPop),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        extendBody: true,
        backgroundColor: MoneTokens.ink,
        drawer: AppDrawer(currentRoute: currentRoute),
        appBar: showAppBar
            ? PreferredSize(
                preferredSize: const Size.fromHeight(84),
                child: _MoneTopBar(),
              )
            : null,
        body: MoneBackground(child: child),
        floatingActionButton: fab,
        bottomNavigationBar: showAppBar ? _MoneBottomBar(
          currentRoute: currentRoute,
          inBottomTabs: inBottomTabs,
        ) : null,
      ),
    );
  }

  /// Retour Android : tant qu'il reste des écrans empilés, on dépile page par
  /// page (retour à l'écran précédent) ; arrivé à la racine (le tableau de
  /// bord, rien à dépiler), double-appui (< 2 s) pour quitter l'app.
  void _gererRetour(BuildContext context, bool didPop) {
    if (didPop) return;
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
      return;
    }
    final maintenant = DateTime.now();
    if (_dernierAppuiRetour == null ||
        maintenant.difference(_dernierAppuiRetour!) > const Duration(seconds: 2)) {
      _dernierAppuiRetour = maintenant;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Appuyez à nouveau pour quitter'),
        duration: Duration(seconds: 2),
      ));
    } else {
      SystemNavigator.pop();
    }
  }
}

class _MoneBottomBar extends StatelessWidget {
  final String currentRoute;
  final bool inBottomTabs;
  const _MoneBottomBar({required this.currentRoute, required this.inBottomTabs});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 30, offset: const Offset(0, 12)),
            ],
          ),
          // Effet « liquid glass » : flou de l'arrière-plan sous la barre flottante.
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: MoneTokens.ink.withOpacity(0.55),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: MoneTokens.gold.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    for (final t in AppShell._bottomTabs)
                      _BottomTab(
                        label: t.$1,
                        icon: t.$2,
                        active: currentRoute == t.$3,
                        onTap: () {
                          // Empile la route demandée (sauf si on y est déjà)
                          // pour permettre un retour page par page.
                          if (currentRoute != t.$3) {
                            Navigator.pushNamed(context, t.$3);
                          }
                        },
                      ),
                    _BottomTab(
                      label: 'Plus',
                      custom: const _PlusDots(),
                      active: !inBottomTabs,
                      onTap: () => Scaffold.of(context).openDrawer(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomTab extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Widget? custom;
  final bool active;
  final VoidCallback onTap;
  const _BottomTab({required this.label, this.icon, this.custom, required this.active, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final color = active ? MoneTokens.gold : MoneTokens.steel;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: active ? MoneTokens.gold.withOpacity(0.08) : Colors.transparent,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                custom ?? Icon(icon, size: 18, color: color),
                const SizedBox(height: 2),
                Text(label, style: MoneFonts.sans(size: 9, color: color, letterSpacing: 0.5)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlusDots extends StatelessWidget {
  const _PlusDots();
  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < 3; i++) ...[
        Container(width: 4, height: 4, decoration: const BoxDecoration(
          color: MoneTokens.gold, shape: BoxShape.circle)),
        if (i < 2) const SizedBox(width: 2),
      ],
    ]);
  }
}

class _MoneTopBar extends StatefulWidget {
  @override
  State<_MoneTopBar> createState() => _MoneTopBarState();
}

class _MoneTopBarState extends State<_MoneTopBar> {
  // Chargé une seule fois : indique s'il existe au moins une notif non lue.
  late final Future<bool> _aNonLues;

  // Cache de la balance de l'utilisateur (somme de ses ventes), rafraîchi quand
  // l'état de synchronisation change (nouveau `enAttente`).
  Future<double>? _balanceFuture;
  int? _dernierEnAttente;

  @override
  void initState() {
    super.initState();
    _aNonLues = _chargerNonLues();
  }

  /// Renvoie vrai si au moins une notification a `lu == false`.
  Future<bool> _chargerNonLues() async {
    final groupes = await notificationRepository.liste();
    return groupes.any((g) => g.items.any((n) => !n.lu));
  }

  /// Balance permanente de l'utilisateur connecté : somme de ses ventes
  /// encaissées. Le `FutureBuilder` est re-déclenché lorsque `enAttente`
  /// change (après une passe de synchronisation), via le cache [_balanceFuture].
  Widget _balancePermanente(({bool enLigne, int enAttente}) etat) {
    if (_balanceFuture == null || _dernierEnAttente != etat.enAttente) {
      _dernierEnAttente = etat.enAttente;
      _balanceFuture = _chargerBalance();
    }
    return FutureBuilder<double>(
      future: _balanceFuture,
      builder: (context, snap) {
        final montant = snap.data ?? 0;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: MoneTokens.gold.withOpacity(0.10),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: MoneTokens.gold.withOpacity(0.35)),
          ),
          child: Text(
            formatFCFA(montant),
            maxLines: 1,
            overflow: TextOverflow.fade,
            softWrap: false,
            style: MoneFonts.sans(
              size: 11, weight: FontWeight.w600,
              color: MoneTokens.gold, letterSpacing: 0.4,
            ),
          ),
        );
      },
    );
  }

  /// Lit la somme des ventes de l'utilisateur courant depuis la base locale.
  Future<double> _chargerBalance() async {
    final parCaissier = await baseLocale.daoVentes.totalParCaissier();
    return parCaissier[AppState.userId] ?? 0;
  }

  /// Bandeau fin sous le header, TOUJOURS visible : état de synchro explicite
  /// (à gauche) + balance permanente de l'utilisateur (à droite).
  Widget _bandeauSync() {
    return ValueListenableBuilder<({bool enLigne, int enAttente})>(
      valueListenable: syncService.etat,
      builder: (context, etat, _) {
        return Container(
          height: 28,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Colors.white.withOpacity(0.06)),
            ),
          ),
          child: Row(
            children: [
              _PuceConnexion(etat: etat),
              const Spacer(),
              _balancePermanente(etat),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: Colors.transparent,
      // Header transparent : le fond bleu MONE (MoneBackground) traverse en edge-to-edge.
      leading: Builder(
        builder: (ctx) => IconButton(
          icon: const Icon(Icons.menu, color: MoneTokens.light, size: 22),
          onPressed: () => Scaffold.of(ctx).openDrawer(),
        ),
      ),
      centerTitle: true,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 30, height: 30,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: MoneTokens.gold.withOpacity(0.55)),
              gradient: LinearGradient(
                colors: [MoneTokens.gold.withOpacity(0.18), MoneTokens.gold.withOpacity(0.02)],
              ),
            ),
            child: Center(
              child: Text('M',
                style: MoneFonts.serif(
                  size: 16, color: MoneTokens.gold,
                  style: FontStyle.italic, weight: FontWeight.w600,
                )),
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('MONE', style: MoneFonts.serif(size: 17, weight: FontWeight.w600, color: MoneTokens.light, letterSpacing: 1.5)),
              Text('NGUEMA',
                style: MoneFonts.sans(size: 8, color: MoneTokens.gold, letterSpacing: 3, weight: FontWeight.w600)),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.search, color: MoneTokens.light, size: 20),
          onPressed: () => Navigator.pushNamed(context, AppRoutes.search),
        ),
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_none, color: MoneTokens.light, size: 22),
              onPressed: () => Navigator.pushNamed(context, AppRoutes.notifications),
            ),
            // Pastille dorée affichée uniquement s'il reste des notifs non lues.
            // Le Positioned reste enfant direct du Stack ; le FutureBuilder est
            // à l'intérieur pour basculer entre la pastille et un widget vide.
            Positioned(
              top: 12, right: 10,
              child: FutureBuilder<bool>(
                future: _aNonLues,
                builder: (context, snap) {
                  if (snap.data != true) return const SizedBox.shrink();
                  return Container(
                    width: 7, height: 7,
                    decoration: const BoxDecoration(
                      color: MoneTokens.gold,
                      shape: BoxShape.circle,
                      border: Border.fromBorderSide(BorderSide(color: MoneTokens.ink, width: 1)),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
      // Bandeau fin TOUJOURS visible sous le header : état de synchro + balance.
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(28),
        child: _bandeauSync(),
      ),
    );
  }
}

/// Puce d'état de connexion (header) : `● En ligne` (vert) si connecté au
/// backend, sinon `○ Hors-ligne` (gris). Suffixe « · n ⟳ » si des opérations
/// restent en file. Tap → déclenche une synchronisation manuelle.
class _PuceConnexion extends StatelessWidget {
  final ({bool enLigne, int enAttente}) etat;
  const _PuceConnexion({required this.etat});

  @override
  Widget build(BuildContext context) {
    final enLigne = etat.enLigne;
    final couleur = enLigne ? MoneTokens.greenSoft : MoneTokens.steel;
    final glyphe = enLigne ? '●' : '○';
    final libelle = enLigne ? 'En ligne' : 'Hors-ligne';
    final suffixe = etat.enAttente > 0
        ? ' · ${etat.enAttente} ⟳'
        : (enLigne ? ' · à jour' : '');
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(100),
        onTap: () => syncService.synchroniser(),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: couleur.withOpacity(0.10),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: couleur.withOpacity(0.40)),
          ),
          child: Text(
            '$glyphe $libelle$suffixe',
            maxLines: 1,
            overflow: TextOverflow.fade,
            softWrap: false,
            style: MoneFonts.sans(
              size: 10, weight: FontWeight.w600,
              color: couleur, letterSpacing: 0.6,
            ),
          ),
        ),
      ),
    );
  }
}

/// Drawer / sidebar — 8 modules + 5 outils.
class AppDrawer extends StatelessWidget {
  final String currentRoute;
  const AppDrawer({super.key, required this.currentRoute});

  static const _modules = [
    _DrawerItem('Tableau de bord',  AppRoutes.dashboard,    Icons.dashboard_outlined,    '01'),
    _DrawerItem('Stock Réserve',    AppRoutes.stock,        Icons.inventory_2_outlined,  '02'),
    _DrawerItem('Chiffre d\'Affaires', AppRoutes.finances,  Icons.payments_outlined,     '03'),
    _DrawerItem('Calendrier',       AppRoutes.calendar,     Icons.calendar_month_outlined, '04'),
    _DrawerItem('Personnel & Paies',AppRoutes.personnel,    Icons.people_alt_outlined,   '05'),
    _DrawerItem('Performances',     AppRoutes.performances, Icons.emoji_events_outlined, '06'),
    _DrawerItem('Points de Vente',  AppRoutes.pdv,          Icons.location_on_outlined,  '07'),
    _DrawerItem('Chat',             AppRoutes.chat,         Icons.chat_bubble_outline,   '08'),
  ];

  static const _outils = [
    _DrawerItem('Production',         AppRoutes.production, Icons.factory_outlined,    'Suivi des lots'),
    _DrawerItem('Caisse / POS',       AppRoutes.caisse,     Icons.shopping_cart_outlined,'Nouvelle vente'),
    _DrawerItem('Recherche',          AppRoutes.search,     Icons.search,              'Index global'),
    _DrawerItem('Paramètres',         AppRoutes.settings,   Icons.settings_outlined,   'Mon compte'),
    _DrawerItem('Plan développeur',   AppRoutes.sitemap,    Icons.account_tree_outlined,'Routes & API'),
  ];

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF08123A),
      width: MediaQuery.of(context).size.width * 0.78,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile header
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 60, 22, 18),
            child: InkWell(
              onTap: () {
                Navigator.pop(context);
                // Évite d'empiler deux fois la page « Paramètres ».
                if (currentRoute != AppRoutes.settings) {
                  Navigator.pushNamed(context, AppRoutes.settings);
                }
              },
              child: Row(
                children: [
                  Container(
                    width: 46, height: 46,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [MoneTokens.gold, MoneTokens.goldDark],
                      ),
                      border: Border.all(color: MoneTokens.gold.withOpacity(0.6)),
                    ),
                    child: Center(
                      child: Text(AppState.userInitials,
                        style: MoneFonts.serif(
                          size: 18, weight: FontWeight.w700,
                          color: const Color(0xFF1A1305),
                        )),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppState.userName, style: MoneFonts.serif(size: 17)),
                        const SizedBox(height: 2),
                        Text(_roleLabel(AppState.role).toUpperCase(),
                          style: MoneFonts.sans(size: 10, color: MoneTokens.gold, letterSpacing: 2)),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios, size: 14, color: MoneTokens.steel),
                ],
              ),
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _section('Modules'),
                ..._modules.map((m) => _itemTile(context, m)),
                const SizedBox(height: 14),
                _section('Outils'),
                ..._outils.map((m) => _itemTile(context, m)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
            child: Text('MONE NGUEMA · V2.6 · APK BUILD',
              style: MoneFonts.mono(size: 9, color: MoneTokens.steel, letterSpacing: 2)),
          ),
        ],
      ),
    );
  }

  Widget _section(String label) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 0, 14, 6),
    child: Text(label.toUpperCase(),
      style: MoneFonts.sans(size: 9, color: MoneTokens.goldDark, letterSpacing: 2.5, weight: FontWeight.w600)),
  );

  Widget _itemTile(BuildContext context, _DrawerItem m) {
    final active = currentRoute == m.route;
    final isLocked = AppState.role == UserRole.employee &&
        (m.route == AppRoutes.finances || m.route == AppRoutes.personnel);
    return Stack(
      children: [
        Material(
          color: active ? MoneTokens.gold.withOpacity(0.10) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              Navigator.pop(context);
              if (isLocked) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text('Accès restreint · ${_roleLabel(AppState.role)}',
                    style: MoneFonts.sans(size: 12)),
                  backgroundColor: MoneTokens.loss.withOpacity(0.85),
                ));
                return;
              }
              // Empile la route choisie (sauf si déjà active) pour conserver
              // une pile de navigation et un retour page par page.
              if (!active) Navigator.pushNamed(context, m.route);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 32, height: 32,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: active
                          ? MoneTokens.gold.withOpacity(0.2)
                          : Colors.white.withOpacity(0.05),
                    ),
                    child: Icon(m.icon, size: 16, color: MoneTokens.gold),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.label, style: MoneFonts.sans(size: 14, color: isLocked ? MoneTokens.steel : MoneTokens.light)),
                        const SizedBox(height: 2),
                        Text(m.subtitle,
                          style: MoneFonts.mono(size: 9, color: MoneTokens.steel, letterSpacing: 1.2)),
                      ],
                    ),
                  ),
                  if (isLocked)
                    const Icon(Icons.lock_outline, size: 14, color: MoneTokens.steel),
                ],
              ),
            ),
          ),
        ),
        if (active)
          Positioned(
            left: 0, top: 12, bottom: 12,
            child: Container(
              width: 3,
              decoration: const BoxDecoration(
                color: MoneTokens.gold,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(3),
                  bottomRight: Radius.circular(3),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

String _roleLabel(UserRole r) => switch (r) {
  UserRole.admin => 'Administrateur',
  UserRole.manager => 'Manager',
  UserRole.employee => 'Employé',
};

class _DrawerItem {
  final String label;
  final String route;
  final IconData icon;
  final String subtitle;
  const _DrawerItem(this.label, this.route, this.icon, this.subtitle);
}

/// Barre de retour pour les écrans de détail (sans drawer, avec back button).
class DetailScaffold extends StatelessWidget {
  final String ctx;
  final Widget child;
  final List<Widget>? actions;
  const DetailScaffold({
    super.key,
    required this.ctx,
    required this.child,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoneTokens.ink,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: MoneTokens.light),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(ctx.toUpperCase(),
          style: MoneFonts.sans(size: 10, color: MoneTokens.gold, letterSpacing: 2)),
        centerTitle: true,
        actions: actions,
      ),
      body: MoneBackground(child: child),
    );
  }
}
