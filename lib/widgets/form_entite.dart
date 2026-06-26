import 'package:flutter/material.dart';

import '../theme.dart';
import 'shared.dart';

/// Formulaire générique réutilisable pour créer ou éditer n'importe quelle
/// entité, dans une feuille modale au style MONE (cf. `_FormulaireBoutique`
/// de `points_vente.dart`).
///
/// Les écrans décrivent leurs champs via des [ChampForm] puis appellent
/// [ouvrirFormulaireEntite]. Les valeurs saisies sont remontées sous forme de
/// `Map<String, String>` indexée par la clé de chaque champ ; c'est à l'écran
/// appelant de les parser (num, dates, etc.).

// ─────────────────────────────── Descripteurs ───────────────────────────────

/// Description d'un champ du formulaire générique.
sealed class ChampForm {
  /// Clé d'indexation de la valeur dans la map remontée à `onSubmit`.
  final String cle;

  /// Libellé affiché dans le champ.
  final String label;

  const ChampForm({required this.cle, required this.label});
}

/// Champ texte libre.
class ChampTexte extends ChampForm {
  final IconData? icone;
  final bool requis;
  final TextInputType clavier;
  final String? Function(String?)? validateur;

  const ChampTexte({
    required super.cle,
    required super.label,
    this.icone,
    this.requis = false,
    this.clavier = TextInputType.text,
    this.validateur,
  });
}

/// Champ numérique. Si [entier] est vrai, n'accepte qu'un entier strictement
/// positif ; sinon n'importe quel nombre décimal positif.
class ChampNombre extends ChampForm {
  final IconData? icone;
  final bool entier;
  final bool requis;

  const ChampNombre({
    required super.cle,
    required super.label,
    this.icone,
    this.entier = false,
    this.requis = false,
  });
}

/// Champ numéro de téléphone (clavier téléphone, icône dédiée).
class ChampTelephone extends ChampForm {
  final bool requis;

  const ChampTelephone({
    required super.cle,
    required super.label,
    this.requis = false,
  });
}

/// Champ liste déroulante stylée.
class ChampMenu extends ChampForm {
  final IconData? icone;
  final List<OptionMenu> options;
  final bool requis;

  const ChampMenu({
    required super.cle,
    required super.label,
    required this.options,
    this.icone,
    this.requis = false,
  });
}

/// Option d'un [ChampMenu]. [couleur] habille le libellé (ex. statut).
class OptionMenu {
  final String valeur;
  final String libelle;
  final Color? couleur;

  const OptionMenu({
    required this.valeur,
    required this.libelle,
    this.couleur,
  });
}

// ─────────────────────────────── Point d'entrée ─────────────────────────────

/// Ouvre la feuille modale du formulaire générique et renvoie `true` au succès
/// (`onSubmit` exécuté sans exception), `null` si l'utilisateur l'a refermée.
///
/// En cas d'exception levée par [onSubmit], la feuille reste ouverte et une
/// SnackBar d'erreur (via [messageErreurApi]) est affichée.
Future<bool?> ouvrirFormulaireEntite({
  required BuildContext context,
  required String eyebrow,
  required String titre,
  required List<ChampForm> champs,
  Map<String, String> valeursInitiales = const {},
  required Future<void> Function(Map<String, String> valeurs) onSubmit,
  String labelBouton = 'Enregistrer',
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _FormulaireEntite(
      eyebrowTexte: eyebrow,
      titre: titre,
      champs: champs,
      valeursInitiales: valeursInitiales,
      onSubmit: onSubmit,
      labelBouton: labelBouton,
    ),
  );
}

// ─────────────────────────────── Implémentation ─────────────────────────────

class _FormulaireEntite extends StatefulWidget {
  final String eyebrowTexte;
  final String titre;
  final List<ChampForm> champs;
  final Map<String, String> valeursInitiales;
  final Future<void> Function(Map<String, String> valeurs) onSubmit;
  final String labelBouton;

  const _FormulaireEntite({
    required this.eyebrowTexte,
    required this.titre,
    required this.champs,
    required this.valeursInitiales,
    required this.onSubmit,
    required this.labelBouton,
  });

  @override
  State<_FormulaireEntite> createState() => _FormulaireEntiteState();
}

class _FormulaireEntiteState extends State<_FormulaireEntite> {
  final _cleFormulaire = GlobalKey<FormState>();

  /// Contrôleurs des champs textuels/numériques, indexés par clé de champ.
  final Map<String, TextEditingController> _controleurs = {};

  /// Valeurs sélectionnées des champs menu, indexées par clé de champ.
  final Map<String, String?> _selections = {};

  bool _envoiEnCours = false;

  @override
  void initState() {
    super.initState();
    for (final champ in widget.champs) {
      final valeur = widget.valeursInitiales[champ.cle];
      if (champ is ChampMenu) {
        _selections[champ.cle] = valeur;
      } else {
        _controleurs[champ.cle] = TextEditingController(text: valeur ?? '');
      }
    }
  }

  @override
  void dispose() {
    for (final controleur in _controleurs.values) {
      controleur.dispose();
    }
    super.dispose();
  }

  /// Valide le formulaire puis exécute `onSubmit` avec les valeurs saisies.
  Future<void> _soumettre() async {
    if (!_cleFormulaire.currentState!.validate()) return;
    setState(() => _envoiEnCours = true);

    final valeurs = <String, String>{};
    for (final champ in widget.champs) {
      if (champ is ChampMenu) {
        valeurs[champ.cle] = _selections[champ.cle] ?? '';
      } else {
        valeurs[champ.cle] = _controleurs[champ.cle]!.text.trim();
      }
    }

    try {
      await widget.onSubmit(valeurs);
      if (mounted) Navigator.pop(context, true);
    } catch (err) {
      if (!mounted) return;
      setState(() => _envoiEnCours = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(messageErreurApi(err),
            style: MoneFonts.sans(size: 13, color: Colors.white)),
          backgroundColor: MoneTokens.loss,
        ),
      );
    }
  }

  /// Validateur numérique : exige un nombre (entier strictement positif si
  /// [entier]). Champ facultatif accepté vide.
  String? _validerNombre(String? valeur, {required bool entier, required bool requis}) {
    final texte = valeur?.trim() ?? '';
    if (texte.isEmpty) return requis ? 'Champ requis' : null;
    final normalise = texte.replaceAll(',', '.');
    if (entier) {
      final n = int.tryParse(normalise);
      if (n == null) return 'Entier attendu';
      if (n <= 0) return 'Doit être supérieur à 0';
    } else {
      final n = double.tryParse(normalise);
      if (n == null) return 'Nombre attendu';
      if (n < 0) return 'Doit être positif';
    }
    return null;
  }

  /// Décoration commune des champs (cf. login.dart / points_vente.dart).
  InputDecoration _decoration(String label, IconData? icone) {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white.withOpacity(0.04),
      labelText: label,
      labelStyle: MoneFonts.sans(size: 13, color: MoneTokens.steel),
      prefixIcon: icone != null
          ? Icon(icone, color: MoneTokens.steel, size: 18)
          : null,
      errorStyle: MoneFonts.sans(size: 11, color: MoneTokens.redSoft),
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
    );
  }

  /// Construit le widget d'un champ selon son type.
  Widget _construireChamp(ChampForm champ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: switch (champ) {
        ChampTexte() => TextFormField(
            controller: _controleurs[champ.cle],
            style: MoneFonts.sans(size: 14, color: Colors.white),
            cursorColor: MoneTokens.gold,
            keyboardType: champ.clavier,
            validator: champ.validateur ??
                (champ.requis
                    ? (v) => (v == null || v.trim().isEmpty) ? 'Champ requis' : null
                    : null),
            decoration: _decoration(champ.label, champ.icone),
          ),
        ChampNombre() => TextFormField(
            controller: _controleurs[champ.cle],
            style: MoneFonts.sans(size: 14, color: Colors.white),
            cursorColor: MoneTokens.gold,
            keyboardType: TextInputType.numberWithOptions(decimal: !champ.entier),
            validator: (v) =>
                _validerNombre(v, entier: champ.entier, requis: champ.requis),
            decoration: _decoration(champ.label, champ.icone),
          ),
        ChampTelephone() => TextFormField(
            controller: _controleurs[champ.cle],
            style: MoneFonts.sans(size: 14, color: Colors.white),
            cursorColor: MoneTokens.gold,
            keyboardType: TextInputType.phone,
            validator: champ.requis
                ? (v) => (v == null || v.trim().isEmpty) ? 'Champ requis' : null
                : null,
            decoration: _decoration(champ.label, Icons.phone_outlined),
          ),
        ChampMenu() => DropdownButtonFormField<String>(
            initialValue: _selections[champ.cle],
            isExpanded: true,
            dropdownColor: MoneTokens.ink,
            iconEnabledColor: MoneTokens.steel,
            style: MoneFonts.sans(size: 14, color: Colors.white),
            decoration: _decoration(champ.label, champ.icone),
            validator: champ.requis
                ? (v) => (v == null || v.isEmpty) ? 'Champ requis' : null
                : null,
            items: [
              for (final option in champ.options)
                DropdownMenuItem<String>(
                  value: option.valeur,
                  child: Text(option.libelle,
                    style: MoneFonts.sans(
                      size: 14, color: option.couleur ?? Colors.white)),
                ),
            ],
            onChanged: (v) => setState(() => _selections[champ.cle] = v),
          ),
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final basClavier = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: basClavier),
      child: Container(
        decoration: const BoxDecoration(
          color: MoneTokens.ink,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
        child: SingleChildScrollView(
          child: Form(
            key: _cleFormulaire,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                eyebrow(widget.eyebrowTexte),
                const SizedBox(height: 6),
                Text(widget.titre,
                  style: MoneFonts.serif(
                    size: 22, weight: FontWeight.w600, color: Colors.white)),
                const SizedBox(height: 18),
                ...widget.champs.map(_construireChamp),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: MoneButton(
                    label: _envoiEnCours ? 'Enregistrement…' : widget.labelBouton,
                    icon: Icons.check,
                    onPressed: _envoiEnCours ? null : _soumettre,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
