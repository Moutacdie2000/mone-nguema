import 'package:flutter/material.dart';

import '../models.dart';
import '../routes.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets/crown_mark.dart';
import '../widgets/shared.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  UserRole _role = UserRole.admin;

  // Pré-rempli avec le compte administrateur par défaut (A2-AUTH) pour une
  // connexion immédiate au premier lancement.
  final TextEditingController _email =
      TextEditingController(text: AdminParDefaut.email);
  final TextEditingController _motDePasse =
      TextEditingController(text: AdminParDefaut.motDePasse);

  static const _roleInfo = {
    UserRole.admin:    ('Administrateur', 'Gouvernance absolue', Icons.emoji_events_outlined),
    UserRole.manager:  ('Manager',        'Supervision d\'équipe', Icons.people_alt_outlined),
    UserRole.employee: ('Employé',        'Accès lecture seule', Icons.inventory_2_outlined),
  };

  @override
  void dispose() {
    _email.dispose();
    _motDePasse.dispose();
    super.dispose();
  }

  /// Met en avant un rôle et pré-remplit le formulaire avec le compte
  /// administrateur par défaut (seul compte amorcé localement — A2-AUTH).
  /// Le rôle effectif de la session provient du compte trouvé à la connexion.
  void _choisirRole(UserRole role) {
    setState(() {
      _role = role;
      _email.text = AdminParDefaut.email;
      _motDePasse.text = AdminParDefaut.motDePasse;
    });
  }

  /// Tente la connexion via [AuthService.login] puis route vers le tableau de bord.
  Future<void> _seConnecter() async {
    final ok = await authService.login(_email.text, _motDePasse.text);
    if (!context.mounted) return;
    if (ok) {
      Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Identifiants invalides — utilisez un compte démo',
            style: MoneFonts.sans(size: 13, color: Colors.white),
          ),
          backgroundColor: MoneTokens.loss,
        ),
      );
    }
  }

  /// Champ de saisie stylé MONE (cf. EXAMPLES.md §14).
  Widget _champ({
    required TextEditingController controleur,
    required String label,
    required IconData icone,
    bool masque = false,
  }) {
    return TextField(
      controller: controleur,
      obscureText: masque,
      style: MoneFonts.sans(size: 14, color: Colors.white),
      cursorColor: MoneTokens.gold,
      keyboardType: masque ? TextInputType.text : TextInputType.emailAddress,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white.withOpacity(0.04),
        labelText: label,
        labelStyle: MoneFonts.sans(size: 13, color: MoneTokens.steel),
        prefixIcon: Icon(icone, color: MoneTokens.steel, size: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.10)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.10)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: MoneTokens.gold),
        ),
      ),
    );
  }

  /// Carte d'aide affichant le compte administrateur par défaut (A2-AUTH),
  /// amorcé en local au premier lancement.
  Widget _carteComptesDemo() {
    return MoneCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Compte administrateur par défaut',
            style: MoneFonts.sans(
              size: 10, weight: FontWeight.w600,
              color: MoneTokens.gold, letterSpacing: 2,
            )),
          const SizedBox(height: 8),
          Text('E-mail · ${AdminParDefaut.email}',
            style: MoneFonts.mono(size: 11, color: MoneTokens.steel)),
          const SizedBox(height: 3),
          Text('Mot de passe · ${AdminParDefaut.motDePasse}',
            style: MoneFonts.mono(size: 11, color: MoneTokens.steel)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoneTokens.ink,
      body: MoneBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 40, 28, 40),
            child: Column(
              children: [
                const CrownMark(size: 130),
                const SizedBox(height: 10),
                Text('MONE',
                  style: MoneFonts.serif(size: 32, weight: FontWeight.w600, color: Colors.white, letterSpacing: 3)),
                const SizedBox(height: 6),
                Text('NGUEMA · MAISON DE CONFISERIE',
                  style: MoneFonts.sans(size: 11, color: MoneTokens.gold, letterSpacing: 4)),
                const SizedBox(height: 30),
                _champ(
                  controleur: _email,
                  label: 'Adresse e-mail',
                  icone: Icons.alternate_email,
                ),
                const SizedBox(height: 12),
                _champ(
                  controleur: _motDePasse,
                  label: 'Mot de passe',
                  icone: Icons.lock_outline,
                  masque: true,
                ),
                const SizedBox(height: 16),
                _carteComptesDemo(),
                const SizedBox(height: 16),
                ..._roleInfo.entries.map((e) {
                  final selected = e.key == _role;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: selected ? MoneTokens.gold.withOpacity(0.10) : Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => _choisirRole(e.key),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected ? MoneTokens.gold : Colors.white.withOpacity(0.08),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40, height: 40,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: MoneTokens.gold.withOpacity(0.15),
                                ),
                                child: Icon(e.value.$3, size: 20, color: MoneTokens.gold),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(e.value.$1, style: MoneFonts.serif(size: 18)),
                                    const SizedBox(height: 2),
                                    Text(e.value.$2,
                                      style: MoneFonts.sans(size: 11, color: MoneTokens.steel)),
                                  ],
                                ),
                              ),
                              Container(
                                width: 20, height: 20,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: selected ? MoneTokens.gold : MoneTokens.steel,
                                    width: selected ? 6 : 1,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: MoneButton(
                    label: 'Entrer dans l\'atelier',
                    onPressed: _seConnecter,
                  ),
                ),
                const SizedBox(height: 24),
                Text('E2E ENCRYPTED · BUILD 2.6.1',
                  style: MoneFonts.mono(size: 9, color: MoneTokens.steel.withOpacity(0.5), letterSpacing: 2)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
