import 'package:flutter/material.dart';

import '../data/repositories/event_repository.dart';
import '../data/repositories/types_repository.dart';
import '../models.dart';
import '../routes.dart';
import '../services/permission.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/form_entite.dart';
import '../widgets/shared.dart';

class CalendrierScreen extends StatefulWidget {
  const CalendrierScreen({super.key});

  @override
  State<CalendrierScreen> createState() => _CalendrierScreenState();
}

class _CalendrierScreenState extends State<CalendrierScreen> {
  /// Noms de mois en français (index 1..12).
  static const _moisFr = [
    '', 'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
    'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre',
  ];

  /// Abréviations de mois (3 lettres) pour la pastille de date.
  static const _moisAbrev = [
    '', 'JAN', 'FÉV', 'MAR', 'AVR', 'MAI', 'JUI',
    'JUIL', 'AOÛ', 'SEP', 'OCT', 'NOV', 'DÉC',
  ];

  /// Mois actuellement affiché dans la grille (jour ignoré ; ramené au 1er).
  late DateTime _moisAffiche;

  /// Jour sélectionné dans la grille pour filtrer la liste « À venir » ;
  /// `null` = aucun filtre (tous les événements du mois).
  int? _jourSelectionne;

  late Future<List<CalendarEvent>> _futurEvts;

  @override
  void initState() {
    super.initState();
    final maintenant = DateTime.now();
    _moisAffiche = DateTime(maintenant.year, maintenant.month);
    _futurEvts = eventRepository.aVenir(mois: _moisIso(_moisAffiche));
  }

  /// Format `YYYY-MM` attendu par le repository.
  String _moisIso(DateTime mois) =>
      '${mois.year.toString().padLeft(4, '0')}-${mois.month.toString().padLeft(2, '0')}';

  void _recharger() => setState(
        () => _futurEvts = eventRepository.aVenir(mois: _moisIso(_moisAffiche)),
      );

  /// Change de mois ([delta] en nombre de mois) ; réinitialise le filtre jour
  /// puis recharge les événements du mois ciblé.
  void _changerMois(int delta) {
    setState(() {
      _moisAffiche = DateTime(_moisAffiche.year, _moisAffiche.month + delta);
      _jourSelectionne = null;
      _futurEvts = eventRepository.aVenir(mois: _moisIso(_moisAffiche));
    });
  }

  /// Revient au mois courant et efface le filtre jour.
  void _revenirAujourdhui() {
    final maintenant = DateTime.now();
    setState(() {
      _moisAffiche = DateTime(maintenant.year, maintenant.month);
      _jourSelectionne = null;
      _futurEvts = eventRepository.aVenir(mois: _moisIso(_moisAffiche));
    });
  }

  /// Sélectionne / désélectionne un jour pour filtrer la liste « À venir ».
  void _selectionnerJour(int jour) {
    setState(() => _jourSelectionne = _jourSelectionne == jour ? null : jour);
  }

  /// Charge les options du menu déroulant des types d'événement.
  Future<List<OptionMenu>> _optionsTypeEvenement() async {
    final refs = await typeRepository.parCategorie(CategoriesType.typeEvenement);
    return [
      for (final r in refs) OptionMenu(valeur: r.code, libelle: r.libelle),
    ];
  }

  /// Découpe une saisie multi-lignes d'agenda en lignes non vides.
  List<String> _agendaDepuisSaisie(String? texte) {
    final brut = texte ?? '';
    return brut
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
  }

  /// Ouvre le formulaire de création d'un nouvel événement pour le mois affiché.
  Future<void> _creer() async {
    final types = await _optionsTypeEvenement();
    if (!mounted) return;
    final ok = await ouvrirFormulaireEntite(
      context: context,
      eyebrow: 'Nouvel événement',
      titre: 'Planifier — ${_moisFr[_moisAffiche.month]} ${_moisAffiche.year}',
      labelBouton: 'Créer l\'événement',
      champs: [
        const ChampTexte(
          cle: 'titre',
          label: 'Titre de l\'événement',
          icone: Icons.event_outlined,
          requis: true,
        ),
        const ChampNombre(
          cle: 'jour',
          label: 'Jour du mois',
          icone: Icons.today_outlined,
          entier: true,
          requis: true,
        ),
        const ChampTexte(
          cle: 'lieu',
          label: 'Lieu',
          icone: Icons.place_outlined,
        ),
        ChampMenu(
          cle: 'type',
          label: 'Type d\'événement',
          icone: Icons.label_outline,
          options: types,
        ),
        const ChampTexte(
          cle: 'agenda',
          label: 'Ordre du jour (une ligne par point)',
          icone: Icons.list_alt_outlined,
        ),
      ],
      valeursInitiales: {
        if (_jourSelectionne != null) 'jour': '$_jourSelectionne',
      },
      onSubmit: (v) async {
        final jour = int.tryParse((v['jour'] ?? '').trim());
        // Date ISO reconstituée à partir du mois affiché + jour saisi (minuit).
        final debutIso = jour == null
            ? null
            : DateTime(_moisAffiche.year, _moisAffiche.month, jour)
                .toIso8601String();
        await eventRepository.creer(
          titre: v['titre'] ?? '',
          debutIso: debutIso,
          lieu: v['lieu'],
          type: (v['type'] ?? '').isEmpty ? null : v['type'],
          jour: jour,
          agenda: _agendaDepuisSaisie(v['agenda']),
        );
      },
    );
    if (ok == true && mounted) {
      _recharger();
      messageSucces(context, 'Événement créé');
    }
  }

  @override
  Widget build(BuildContext context) {
    final peutEditer = Permission.canEdit('events');
    final moisLabel = '${_moisFr[_moisAffiche.month]} ${_moisAffiche.year}';

    return AppShell(
      currentRoute: AppRoutes.calendar,
      child: SafeArea(
        top: false,
        child: FutureBuilder<List<CalendarEvent>>(
          future: _futurEvts,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const MoneLoading();
            }
            if (snap.hasError) {
              return MoneErrorView(
                message: messageErreurApi(snap.error), onRetry: _recharger);
            }
            final evts = snap.data ?? const <CalendarEvent>[];

            // Regroupe les événements du mois par jour (nombre par jour).
            final evtsParJour = <int, int>{};
            for (final e in evts) {
              evtsParJour[e.day] = (evtsParJour[e.day] ?? 0) + 1;
            }

            // Liste « À venir » filtrée éventuellement sur le jour sélectionné.
            final evtsAffiches = _jourSelectionne == null
                ? evts
                : evts.where((e) => e.day == _jourSelectionne).toList();

            return ListView(
              padding: const EdgeInsets.only(top: 100, bottom: 110),
              children: [
                PageHeader(
                  eyebrowText: 'Module 04',
                  title: 'Calendrier',
                  subtitle: '$moisLabel · Logistique & rappels automatisés',
                ),
                _barreNavigation(moisLabel),
                _grille(evtsParJour),
                const SectionHeader('À venir'),
                _sectionEvenements(evtsAffiches, peutEditer),
                const SizedBox(height: 12),
                if (peutEditer)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: SizedBox(
                      width: double.infinity,
                      child: MoneButton(
                        label: 'Nouvel événement',
                        icon: Icons.add,
                        onPressed: _creer,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Bandeau : libellé du mois + navigation ‹ / Aujourd'hui / ›.
  Widget _barreNavigation(String moisLabel) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(moisLabel,
              style: MoneFonts.serif(size: 22, weight: FontWeight.w600)),
          ),
          Row(children: [
            _boutonNav('‹', () => _changerMois(-1)),
            const SizedBox(width: 6),
            InkWell(
              borderRadius: BorderRadius.circular(100),
              onTap: _revenirAujourdhui,
              child: MonePill.gold('Aujourd\'hui'),
            ),
            const SizedBox(width: 6),
            _boutonNav('›', () => _changerMois(1)),
          ]),
        ],
      ),
    );
  }

  /// Pastille tactile de navigation (chevron) au style MONE.
  Widget _boutonNav(String glyphe, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(100),
      onTap: onTap,
      child: MonePill(label: glyphe),
    );
  }

  /// Grille du mois : en-têtes de jours + cellules cliquables avec pastille
  /// d'événements et mise en évidence du jour courant / sélectionné.
  Widget _grille(Map<int, int> evtsParJour) {
    final nbJours = DateTime(_moisAffiche.year, _moisAffiche.month + 1, 0).day;
    // weekday : Lun=1 … Dim=7 ; index 0-based pour une grille commençant lundi.
    final decalage = DateTime(_moisAffiche.year, _moisAffiche.month, 1).weekday - 1;
    final maintenant = DateTime.now();
    final estMoisCourant =
        _moisAffiche.year == maintenant.year && _moisAffiche.month == maintenant.month;

    final cells = <int?>[];
    for (var i = 0; i < decalage; i++) {
      cells.add(null);
    }
    for (var d = 1; d <= nbJours; d++) {
      cells.add(d);
    }
    while (cells.length % 7 != 0) {
      cells.add(null);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: [
          Row(
            children: ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim']
                .map((d) => Expanded(
                      child: Center(
                        child: Text(d,
                          style: MoneFonts.sans(
                            size: 10, color: MoneTokens.steel, letterSpacing: 1.5)),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 6),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 4,
            mainAxisSpacing: 4,
            childAspectRatio: 1,
            children: cells.map((d) {
              if (d == null) return const SizedBox.shrink();
              final estAujourdhui = estMoisCourant && d == maintenant.day;
              final estSelectionne = d == _jourSelectionne;
              final ne = evtsParJour[d] ?? 0;
              final enEvidence = estAujourdhui || estSelectionne;
              return InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => _selectionnerJour(d),
                child: Container(
                  decoration: BoxDecoration(
                    color: enEvidence
                        ? MoneTokens.gold.withOpacity(0.18)
                        : Colors.white.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(10),
                    border: estSelectionne
                        ? Border.all(color: MoneTokens.gold, width: 2)
                        : (estAujourdhui ? Border.all(color: MoneTokens.gold) : null),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('$d',
                        style: MoneFonts.serif(size: 14, color: Colors.white)),
                      if (ne > 0) ...[
                        const SizedBox(height: 3),
                        Container(
                          width: ne > 1 ? 16 : 4, height: 3,
                          decoration: BoxDecoration(
                            color: MoneTokens.gold,
                            borderRadius: BorderRadius.circular(ne > 1 ? 2 : 100),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  /// Section « À venir » : cartes d'événements ou état vide.
  Widget _sectionEvenements(List<CalendarEvent> evts, bool peutEditer) {
    if (evts.isEmpty) {
      return MoneEmptyState(
        icone: Icons.event_busy_outlined,
        titre: _jourSelectionne == null
            ? 'Aucun événement'
            : 'Rien le $_jourSelectionne',
        sousTitre: _jourSelectionne == null
            ? (peutEditer
                ? 'Planifiez le premier événement du mois.'
                : 'Aucun événement programmé ce mois-ci.')
            : 'Aucun événement pour ce jour. Touchez-le de nouveau pour tout afficher.',
        labelAction: (_jourSelectionne == null && peutEditer) ? 'Nouvel événement' : null,
        onAction: (_jourSelectionne == null && peutEditer) ? _creer : null,
      );
    }
    final abrev = _moisAbrev[_moisAffiche.month];
    return Column(
      children: evts.map((e) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
          child: MoneCard(
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.eventDetail,
              arguments: e.id,
            ),
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 50, height: 50,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: MoneTokens.gold.withOpacity(0.10),
                    border: Border.all(color: MoneTokens.gold.withOpacity(0.3)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(abrev,
                        style: MoneFonts.sans(
                          size: 9, color: MoneTokens.gold, letterSpacing: 1.5)),
                      Text('${e.day}',
                        style: MoneFonts.serif(
                          size: 22, weight: FontWeight.w600, color: Colors.white)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.titre,
                        style: MoneFonts.sans(size: 13, weight: FontWeight.w500)),
                      const SizedBox(height: 3),
                      Text(e.quand.isEmpty ? 'Heure à définir' : e.quand,
                        style: MoneFonts.sans(size: 10, color: MoneTokens.steel)),
                      const SizedBox(height: 3),
                      Row(children: [
                        const Icon(Icons.chat, size: 12, color: MoneTokens.greenSoft),
                        const SizedBox(width: 4),
                        Text(e.via,
                          style: MoneFonts.sans(size: 10, color: MoneTokens.greenSoft)),
                      ]),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
