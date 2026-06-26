import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models.dart';
import '../routes.dart';
import '../services/auth_service.dart';
import '../services/permission.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/shared.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// Libellé français du rôle de session — même correspondance que le drawer.
  String _libelleRole(UserRole role) => switch (role) {
        UserRole.admin => 'Administrateur',
        UserRole.manager => 'Manager',
        UserRole.employee => 'Employé',
      };

  /// Éclat (étoile + qualité) affiché sous le nom selon le rôle.
  String _accrocheRole(UserRole role) => switch (role) {
        UserRole.admin => '★ ADMINISTRATEUR · FONDATEUR',
        UserRole.manager => '◆ MANAGER · ATELIER',
        UserRole.employee => '● EMPLOYÉ · PRODUCTION',
      };

  /// Retrouve le compte de démonstration correspondant au profil connecté,
  /// par initiales puis par nom. Renvoie `null` si aucun ne correspond
  /// (ex. e-mail libre accepté en mode démo) : on évite alors d'inventer
  /// un e-mail.
  String? _emailDuCompte() {
    for (final entree in AuthService.comptesDemo.entries) {
      if (entree.value.initiales == AppState.userInitials &&
          entree.value.nom == AppState.userName) {
        return entree.key;
      }
    }
    // Le nom d'un e-mail libre est l'identifiant lui-même (cf. AuthService).
    if (AppState.userName.contains('@')) return AppState.userName;
    return null;
  }

  /// Affiche un message « Bientôt disponible » pour les actions non câblées.
  void _bientotDisponible() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bientôt disponible')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = _emailDuCompte();
    return AppShell(
      currentRoute: AppRoutes.settings,
      child: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.only(top: 100, bottom: 24),
          children: [
            const PageHeader(
                eyebrowText: 'Profil & préférences', title: 'Paramètres'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: MoneCard(
                goldEdge: true,
                child: Row(children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                          colors: [MoneTokens.gold, MoneTokens.goldDark]),
                      border: Border.all(
                          color: MoneTokens.gold.withOpacity(0.6), width: 2),
                    ),
                    child: Center(
                        child: Text(AppState.userInitials,
                            style: MoneFonts.sans(
                                size: 20,
                                weight: FontWeight.w700,
                                color: const Color(0xFF1A1305)))),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppState.userName, style: MoneFonts.serif(size: 20)),
                      const SizedBox(height: 2),
                      Text(_accrocheRole(AppState.role),
                          style: MoneFonts.sans(
                              size: 10,
                              color: MoneTokens.gold,
                              letterSpacing: 2)),
                      if (email != null) ...[
                        const SizedBox(height: 4),
                        Text(email,
                            style: MoneFonts.mono(
                                size: 11, color: MoneTokens.steel)),
                      ],
                    ],
                  )),
                ]),
              ),
            ),
            const SectionHeader('Compte'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: MoneCard(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(children: [
                  _SetRow(Icons.person_outline, 'Informations personnelles',
                      _libelleRole(AppState.role),
                      onTap: _bientotDisponible),
                  _SetRow(Icons.lock_outline, 'Sécurité & mot de passe',
                      'Gérer mon accès',
                      onTap: _bientotDisponible),
                  _SetRow(Icons.chat, 'Numéro WhatsApp Business',
                      'Configurer',
                      last: true, onTap: _bientotDisponible),
                ]),
              ),
            ),
            // Administration : réservé à l'administrateur (RBAC).
            if (Permission.canEdit('types')) ...[
              const SectionHeader('Administration'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: MoneCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Column(children: [
                    _SetRow(Icons.category_outlined, 'Types & taxonomies',
                        'Valeurs des menus déroulants',
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.types)),
                    _SetRow(Icons.group_outlined, 'Utilisateurs',
                        'Comptes & rôles',
                        last: true,
                        onTap: () =>
                            Navigator.pushNamed(context, AppRoutes.utilisateurs)),
                  ]),
                ),
              ),
            ],
            const SectionHeader('Préférences'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: MoneCard(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(children: [
                  _Pref('Langue', 'Français', 'EN / FR / FANG',
                      onTap: _bientotDisponible),
                  _Pref('Devise', 'FCFA · XAF', 'XAF / EUR / USD',
                      onTap: _bientotDisponible),
                  _Pref('Fuseau horaire', 'WAT · GMT+1', 'Yaoundé',
                      onTap: _bientotDisponible),
                  _Pref('Format de date', 'JJ/MM/AAAA', null,
                      last: true, onTap: _bientotDisponible),
                ]),
              ),
            ),
            const SectionHeader('Connexion'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: MoneCard(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(children: [
                  _ToggleControle(
                    label: 'Mode hors-ligne',
                    sousTitre: AppState.horsLigne
                        ? 'Ventes mises en file, synchro au retour réseau'
                        : 'Synchronisation en temps réel active',
                    valeur: AppState.horsLigne,
                    onChanged: (actif) =>
                        setState(() => AppState.horsLigne = actif),
                    last: true,
                  ),
                ]),
              ),
            ),
            const SectionHeader('Notifications'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: MoneCard(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(children: const [
                  _Toggle('Alertes stock critique', true),
                  _Toggle('Rappels WhatsApp événements', true),
                  _Toggle('Bilan financier mensuel', true),
                  _Toggle('Messages chat', true),
                  _Toggle('Sons système', false, last: true),
                ]),
              ),
            ),
            const SectionHeader('À propos'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: MoneCard(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Column(children: [
                  const _Pref('Version', 'APK 2.6.1', null),
                  _Pref('Mentions légales', '↗', null, onTap: _bientotDisponible),
                  _Pref('Politique de confidentialité', '↗', null,
                      last: true, onTap: _bientotDisponible),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () async {
                    await authService.deconnecter();
                    if (context.mounted) {
                      Navigator.pushNamedAndRemoveUntil(
                          context, AppRoutes.login, (route) => false);
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: MoneTokens.redSoft,
                    side: BorderSide(color: MoneTokens.loss.withOpacity(0.5)),
                    backgroundColor: MoneTokens.loss.withOpacity(0.15),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text('Se déconnecter',
                      style: MoneFonts.sans(
                          size: 13,
                          weight: FontWeight.w600,
                          color: MoneTokens.redSoft)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SetRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;
  final bool last;
  final VoidCallback? onTap;
  const _SetRow(this.icon, this.title, this.sub, {this.last = false, this.onTap});
  @override
  Widget build(BuildContext context) {
    final ligne = Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: last
            ? null
            : Border(bottom: BorderSide(color: Colors.white.withOpacity(0.06))),
      ),
      child: Row(children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.white.withOpacity(0.05),
          ),
          child: Icon(icon, size: 18, color: MoneTokens.gold),
        ),
        const SizedBox(width: 12),
        Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: MoneFonts.sans(size: 13)),
          const SizedBox(height: 2),
          Text(sub, style: MoneFonts.sans(size: 11, color: MoneTokens.steel)),
        ])),
        const Icon(Icons.arrow_forward_ios, size: 12, color: MoneTokens.steel),
      ]),
    );
    if (onTap == null) return ligne;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: ligne,
    );
  }
}

class _Pref extends StatelessWidget {
  final String label;
  final String value;
  final String? sub;
  final bool last;
  final VoidCallback? onTap;
  const _Pref(this.label, this.value, this.sub, {this.last = false, this.onTap});
  @override
  Widget build(BuildContext context) {
    final ligne = Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: last
            ? null
            : Border(bottom: BorderSide(color: Colors.white.withOpacity(0.06))),
      ),
      child: Row(children: [
        Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: MoneFonts.sans(size: 13)),
          if (sub != null) ...[
            const SizedBox(height: 2),
            Text(sub!, style: MoneFonts.sans(size: 10, color: MoneTokens.steel)),
          ],
        ])),
        MonePill.gold(value),
      ]),
    );
    if (onTap == null) return ligne;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: ligne,
    );
  }
}

class _Toggle extends StatefulWidget {
  final String label;
  final bool initial;
  final bool last;
  const _Toggle(this.label, this.initial, {this.last = false});
  @override
  State<_Toggle> createState() => _ToggleState();
}

class _ToggleState extends State<_Toggle> {
  late bool _on = widget.initial;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: widget.last
              ? null
              : Border(
                  bottom: BorderSide(color: Colors.white.withOpacity(0.06))),
        ),
        child: Row(children: [
          Expanded(child: Text(widget.label, style: MoneFonts.sans(size: 13))),
          Switch(
            value: _on,
            activeColor: MoneTokens.gold,
            inactiveThumbColor: MoneTokens.steel,
            inactiveTrackColor: Colors.white.withOpacity(0.1),
            onChanged: (v) => setState(() => _on = v),
          ),
        ]),
      );
}

/// Bascule contrôlée par le parent (valeur + sous-titre fournis), utilisée
/// pour les réglages qui pilotent un véritable état applicatif (ex. mode
/// hors-ligne via [AppState]).
class _ToggleControle extends StatelessWidget {
  final String label;
  final String sousTitre;
  final bool valeur;
  final ValueChanged<bool> onChanged;
  final bool last;
  const _ToggleControle({
    required this.label,
    required this.sousTitre,
    required this.valeur,
    required this.onChanged,
    this.last = false,
  });
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: last
              ? null
              : Border(
                  bottom: BorderSide(color: Colors.white.withOpacity(0.06))),
        ),
        child: Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(label, style: MoneFonts.sans(size: 13)),
                const SizedBox(height: 2),
                Text(sousTitre,
                    style: MoneFonts.sans(size: 10, color: MoneTokens.steel)),
              ])),
          Switch(
            value: valeur,
            activeColor: MoneTokens.gold,
            inactiveThumbColor: MoneTokens.steel,
            inactiveTrackColor: Colors.white.withOpacity(0.1),
            onChanged: onChanged,
          ),
        ]),
      );
}
