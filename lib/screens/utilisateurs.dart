import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/repositories/types_repository.dart';
import '../data/repositories/user_repository.dart';
import '../services/permission.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/form_entite.dart';
import '../widgets/shared.dart';

/// Écran d'administration des comptes utilisateurs (B2-USERS).
///
/// Réservé à l'administrateur (`Permission.canEdit('users')`). La table
/// `Utilisateurs` fusionne le compte de connexion et la fiche employé : chaque
/// ligne créée ici devient une identité capable de se connecter.
class UtilisateursScreen extends StatefulWidget {
  const UtilisateursScreen({super.key});

  @override
  State<UtilisateursScreen> createState() => _UtilisateursScreenState();
}

class _UtilisateursScreenState extends State<UtilisateursScreen> {
  late Future<List<CompteUtilisateur>> _futur;

  /// Options fixes du menu « Rôle ».
  static const _optionsRole = <OptionMenu>[
    OptionMenu(valeur: 'admin', libelle: 'Administrateur'),
    OptionMenu(valeur: 'manager', libelle: 'Manager'),
    OptionMenu(valeur: 'employee', libelle: 'Employé'),
  ];

  @override
  void initState() {
    super.initState();
    _futur = userRepository.liste();
  }

  void _recharger() => setState(() => _futur = userRepository.liste());

  /// Libellé lisible d'un rôle technique.
  String _libelleRole(String role) => switch (role) {
        'admin' => 'Administrateur',
        'manager' => 'Manager',
        _ => 'Employé',
      };

  /// Charge la liste des postes depuis le référentiel typé pour alimenter le
  /// menu déroulant ; renvoie une liste d'options (vide si aucun poste défini).
  Future<List<OptionMenu>> _optionsPostes() async {
    final postes = await typeRepository.parCategorie(CategoriesType.poste);
    return [
      for (final p in postes) OptionMenu(valeur: p.code, libelle: p.libelle),
    ];
  }

  /// Construit la liste des champs du formulaire (création ou édition).
  ///
  /// En édition, le mot de passe est facultatif (laissé vide = inchangé).
  List<ChampForm> _champs({
    required bool edition,
    required List<OptionMenu> postes,
  }) {
    return [
      const ChampTexte(
        cle: 'nom',
        label: 'Nom complet',
        icone: Icons.person_outline,
        requis: true,
      ),
      const ChampTexte(
        cle: 'email',
        label: 'Adresse e-mail',
        icone: Icons.alternate_email,
        clavier: TextInputType.emailAddress,
        requis: true,
      ),
      ChampTexte(
        cle: 'motDePasse',
        label: edition ? 'Mot de passe (vide = inchangé)' : 'Mot de passe',
        icone: Icons.lock_outline,
        requis: !edition,
      ),
      const ChampMenu(
        cle: 'role',
        label: 'Rôle',
        icone: Icons.shield_outlined,
        options: _optionsRole,
        requis: true,
      ),
      ChampMenu(
        cle: 'poste',
        label: 'Poste',
        icone: Icons.badge_outlined,
        options: postes,
      ),
      const ChampTelephone(cle: 'telephone', label: 'Téléphone'),
      const ChampNombre(cle: 'salaireBase', label: 'Salaire de base (FCFA)'),
      const ChampNombre(cle: 'performanceMois', label: 'Performance du mois (%)'),
    ];
  }

  /// Parse un nombre décimal tolérant (virgule ou point), 0 par défaut.
  double _nombre(String? texte) =>
      double.tryParse((texte ?? '').replaceAll(',', '.')) ?? 0;

  /// Ouvre le formulaire de création d'un compte.
  Future<void> _creer() async {
    final postes = await _optionsPostes();
    if (!mounted) return;
    final ok = await ouvrirFormulaireEntite(
      context: context,
      eyebrow: 'Nouveau compte',
      titre: 'Créer un compte',
      labelBouton: 'Créer le compte',
      champs: _champs(edition: false, postes: postes),
      onSubmit: (v) => userRepository.creer(
        nom: v['nom'] ?? '',
        email: v['email'] ?? '',
        motDePasse: v['motDePasse'] ?? '',
        role: v['role'] ?? 'employee',
        poste: v['poste'] ?? '',
        telephone: v['telephone'] ?? '',
        salaireBase: _nombre(v['salaireBase']),
        performanceMois: _nombre(v['performanceMois']),
      ),
    );
    if (ok == true && mounted) {
      _recharger();
      messageSucces(context, 'Compte créé');
    }
  }

  /// Ouvre le formulaire d'édition d'un compte existant.
  Future<void> _editer(CompteUtilisateur compte) async {
    final postes = await _optionsPostes();
    if (!mounted) return;
    final ok = await ouvrirFormulaireEntite(
      context: context,
      eyebrow: 'Édition du compte',
      titre: compte.nom,
      labelBouton: 'Enregistrer',
      champs: _champs(edition: true, postes: postes),
      valeursInitiales: {
        'nom': compte.nom,
        'email': compte.email,
        'role': compte.role,
        'poste': compte.poste,
        'telephone': compte.telephone,
        'salaireBase': compte.salaireBase == 0
            ? ''
            : compte.salaireBase.toStringAsFixed(0),
        'performanceMois': compte.performanceMois == 0
            ? ''
            : compte.performanceMois.toStringAsFixed(0),
      },
      onSubmit: (v) {
        final mdp = (v['motDePasse'] ?? '').trim();
        return userRepository.modifier(
          id: compte.id,
          nom: v['nom'] ?? '',
          email: v['email'] ?? '',
          motDePasse: mdp.isEmpty ? null : mdp,
          role: v['role'] ?? 'employee',
          poste: v['poste'] ?? '',
          telephone: v['telephone'] ?? '',
          salaireBase: _nombre(v['salaireBase']),
          performanceMois: _nombre(v['performanceMois']),
        );
      },
    );
    if (ok == true && mounted) {
      _recharger();
      messageSucces(context, 'Compte mis à jour');
    }
  }

  /// Supprime (désactive) un compte, après confirmation et garde-fous :
  /// interdit de supprimer son propre compte ou le dernier administrateur actif.
  Future<void> _supprimer(
    CompteUtilisateur compte,
    List<CompteUtilisateur> tous,
  ) async {
    if (compte.id == AppState.userId) {
      messageSucces(context, 'Impossible de supprimer votre propre compte');
      return;
    }
    final adminsActifs =
        tous.where((c) => c.role == 'admin' && c.actif).length;
    if (compte.role == 'admin' && adminsActifs <= 1) {
      messageSucces(context, 'Impossible de supprimer le dernier administrateur');
      return;
    }

    final confirme =
        await confirmerSuppression(context, libelle: 'le compte de ${compte.nom}');
    if (!confirme || !mounted) return;

    await userRepository.supprimer(compte.id);
    if (!mounted) return;
    _recharger();
    messageSucces(context, 'Compte supprimé');
  }

  /// Affiche la feuille d'actions (éditer / supprimer) sur appui long.
  Future<void> _actions(
    CompteUtilisateur compte,
    List<CompteUtilisateur> tous,
  ) async {
    final choix = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: MoneTokens.ink,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.edit_outlined, color: MoneTokens.gold),
              title: Text('Modifier',
                  style: MoneFonts.sans(size: 14, color: Colors.white)),
              onTap: () => Navigator.pop(context, 'editer'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: MoneTokens.redSoft),
              title: Text('Supprimer',
                  style: MoneFonts.sans(size: 14, color: MoneTokens.redSoft)),
              onTap: () => Navigator.pop(context, 'supprimer'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (choix == 'editer') {
      await _editer(compte);
    } else if (choix == 'supprimer') {
      await _supprimer(compte, tous);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Écran strictement réservé à l'administrateur.
    if (!Permission.canEdit('users')) {
      return DetailScaffold(
        ctx: 'Administration · Comptes',
        child: SafeArea(
          child: MoneEmptyState(
            icone: Icons.lock_outline,
            titre: 'Accès restreint',
            sousTitre: Permission.restrictionMessage(),
          ),
        ),
      );
    }

    return DetailScaffold(
      ctx: 'Administration · Comptes',
      child: SafeArea(
        child: FutureBuilder<List<CompteUtilisateur>>(
          future: _futur,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const MoneLoading();
            }
            if (snap.hasError) {
              return MoneErrorView(
                message: messageErreurApi(snap.error),
                onRetry: _recharger,
              );
            }
            final comptes = snap.data ?? const <CompteUtilisateur>[];

            return ListView(
              padding: const EdgeInsets.only(top: 90, bottom: 110),
              children: [
                const PageHeader(
                  eyebrowText: 'Administration',
                  title: 'Comptes utilisateurs',
                  subtitle: 'Identités de connexion · Rôles & accès',
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: MoneButton(
                      label: 'Créer un compte',
                      icon: Icons.person_add_alt,
                      onPressed: _creer,
                    ),
                  ),
                ),
                if (comptes.isEmpty)
                  MoneEmptyState(
                    icone: Icons.group_outlined,
                    titre: 'Aucun compte',
                    sousTitre: 'Créez le premier compte utilisateur.',
                    labelAction: 'Créer un compte',
                    onAction: _creer,
                  )
                else
                  ...comptes.map((c) => Padding(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                        child: _CarteCompte(
                          compte: c,
                          libelleRole: _libelleRole(c.role),
                          estMoi: c.id == AppState.userId,
                          onTap: () => _editer(c),
                          onLongPress: () => _actions(c, comptes),
                        ),
                      )),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Carte d'un compte : avatar (initiales), nom, e-mail mono et pastille rôle.
class _CarteCompte extends StatelessWidget {
  final CompteUtilisateur compte;
  final String libelleRole;
  final bool estMoi;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _CarteCompte({
    required this.compte,
    required this.libelleRole,
    required this.estMoi,
    required this.onTap,
    required this.onLongPress,
  });

  /// Pastille colorée selon le rôle (or pour admin, par défaut sinon).
  Widget get _pastilleRole => compte.role == 'admin'
      ? MonePill.gold(libelleRole)
      : MonePill(label: libelleRole);

  @override
  Widget build(BuildContext context) {
    // `MoneCard` ne gère pas l'appui long : on enveloppe nous-mêmes le contenu
    // dans un `InkWell` qui prend en charge le tap (éditer) et l'appui long
    // (feuille d'actions).
    return MoneCard(
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(18),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [MoneTokens.blueSoft, MoneTokens.blue],
                ),
              ),
              child: Center(
                child: Text(compte.initiales,
                    style: MoneFonts.sans(
                        size: 13,
                        weight: FontWeight.w600,
                        color: Colors.white)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(compte.nom,
                            overflow: TextOverflow.ellipsis,
                            style: MoneFonts.serif(size: 17, color: Colors.white)),
                      ),
                      if (estMoi) ...[
                        const SizedBox(width: 8),
                        MonePill.gold('Vous'),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(compte.email,
                      overflow: TextOverflow.ellipsis,
                      style: MoneFonts.mono(size: 11, color: MoneTokens.steel)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            _pastilleRole,
          ],
        ),
      ),
    );
  }
}
