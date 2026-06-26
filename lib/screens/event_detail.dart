import 'package:flutter/material.dart';
import '../data/repositories/event_repository.dart';
import '../data/repositories/types_repository.dart';
import '../models.dart';
import '../services/permission.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/form_entite.dart';
import '../widgets/shared.dart';

/// Détail d'un événement du calendrier (Module 04).
///
/// Contrat de route : reçoit l'`id` (String) de l'événement en argument
/// (`AppRoutes.eventDetail`). Charge la liste via `eventRepository.aVenir()`
/// puis sélectionne l'événement correspondant ; gère proprement l'absence.
class EventDetailScreen extends StatefulWidget {
  const EventDetailScreen({super.key});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  late final String _id;
  late Future<List<CalendarEvent>> _futur;

  /// Garde-fou contre les doubles appuis pendant un renvoi en cours.
  bool _envoiEnCours = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _id = ModalRoute.of(context)!.settings.arguments as String;
    _futur = eventRepository.aVenir();
  }

  void _recharger() => setState(() => _futur = eventRepository.aVenir());

  /// Renvoie le rappel WhatsApp de l'événement [e] via le dépôt.
  Future<void> _renvoyerRappel(CalendarEvent e) async {
    if (_envoiEnCours) return;
    setState(() => _envoiEnCours = true);
    final messager = ScaffoldMessenger.of(context);
    try {
      await eventRepository.renvoyerWhatsapp(e.id);
      if (!mounted) return;
      messager.showSnackBar(
        const SnackBar(content: Text('Rappel WhatsApp renvoyé aux destinataires')),
      );
    } catch (err) {
      if (!mounted) return;
      messager.showSnackBar(SnackBar(content: Text(messageErreurApi(err))));
    } finally {
      if (mounted) setState(() => _envoiEnCours = false);
    }
  }

  /// Couleur d'accent associée au code couleur de l'événement.
  Color _accent(String couleur) => switch (couleur) {
        'blue' => MoneTokens.blueSoft,
        'red' => MoneTokens.redSoft,
        _ => MoneTokens.gold,
      };

  /// Charge les options du menu déroulant des types d'événement.
  Future<List<OptionMenu>> _optionsTypeEvenement() async {
    final refs = await typeRepository.parCategorie(CategoriesType.typeEvenement);
    return [
      for (final r in refs) OptionMenu(valeur: r.code, libelle: r.libelle),
    ];
  }

  /// Extrait le lieu du libellé `quand` (« HH:mm · Lieu » ou « Lieu »).
  String _lieuDepuisQuand(String quand) {
    final parties = quand.split('·').map((p) => p.trim()).toList();
    if (parties.isEmpty) return '';
    // La première partie est l'heure (HH:mm) si elle correspond au motif.
    final premier = parties.first;
    final estHeure = RegExp(r'^\d{1,2}:\d{2}$').hasMatch(premier);
    final reste = estHeure ? parties.sublist(1) : parties;
    return reste.join(' · ');
  }

  /// Extrait l'heure du libellé `quand` (`HH:mm`), ou chaîne vide.
  String _heureDepuisQuand(String quand) {
    final premier = quand.split('·').first.trim();
    return RegExp(r'^\d{1,2}:\d{2}$').hasMatch(premier) ? premier : '';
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

  /// Ouvre le formulaire d'édition pré-rempli de l'événement [e].
  Future<void> _modifier(CalendarEvent e) async {
    final types = await _optionsTypeEvenement();
    if (!mounted) return;
    final heure = _heureDepuisQuand(e.quand);
    final ok = await ouvrirFormulaireEntite(
      context: context,
      eyebrow: 'Édition de l\'événement',
      titre: e.titre,
      labelBouton: 'Enregistrer',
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
        'titre': e.titre,
        'jour': '${e.day}',
        'lieu': _lieuDepuisQuand(e.quand),
        'agenda': e.agenda.join('\n'),
      },
      onSubmit: (v) async {
        final jour = int.tryParse((v['jour'] ?? '').trim());
        // Reconstitue une date ISO sur le mois courant si une heure était
        // connue, afin de préserver l'horaire affiché (le modèle ne porte pas
        // le mois/année réels de l'événement).
        String? debutIso;
        if (jour != null && heure.isNotEmpty) {
          final maintenant = DateTime.now();
          final hm = heure.split(':');
          debutIso = DateTime(
            maintenant.year, maintenant.month, jour,
            int.tryParse(hm[0]) ?? 0, int.tryParse(hm[1]) ?? 0,
          ).toIso8601String();
        }
        await eventRepository.modifier(
          id: e.id,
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
      messageSucces(context, 'Événement mis à jour');
    }
  }

  /// Supprime l'événement [e] après confirmation, puis revient à l'écran
  /// précédent (le calendrier se rechargera à son retour au premier plan).
  Future<void> _supprimer(CalendarEvent e) async {
    final confirme = await confirmerSuppression(context, libelle: e.titre);
    if (!confirme || !mounted) return;
    final navigateur = Navigator.of(context);
    final messager = ScaffoldMessenger.of(context);
    try {
      await eventRepository.supprimer(e.id);
      if (!mounted) return;
      navigateur.pop();
    } catch (err) {
      if (!mounted) return;
      messager.showSnackBar(SnackBar(content: Text(messageErreurApi(err))));
    }
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      ctx: 'Module 04 · Événement',
      child: SafeArea(
        top: false,
        child: FutureBuilder<List<CalendarEvent>>(
          future: _futur,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const MoneLoading();
            }
            if (snap.hasError) {
              return MoneErrorView(
                message: messageErreurApi(snap.error), onRetry: _recharger);
            }
            final evts = snap.data ?? const <CalendarEvent>[];
            final index = evts.indexWhere((x) => x.id == _id);
            if (index < 0) {
              return MoneErrorView(
                message: 'Événement introuvable.', onRetry: _recharger);
            }
            return _contenu(evts[index]);
          },
        ),
      ),
    );
  }

  /// Mise en page du détail à partir des valeurs réelles de [e].
  Widget _contenu(CalendarEvent e) {
    final accent = _accent(e.couleur);
    final peutEditer = Permission.canEdit('events');
    final peutSupprimer = Permission.canDelete('events');
    return ListView(
      padding: const EdgeInsets.only(top: 100, bottom: 24),
      children: [
        PageHeader(
          eyebrowText: 'Agenda · Jour ${e.day}',
          title: e.titre,
          subtitle: e.quand,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: MoneCard(
            goldEdge: true,
            child: Row(
              children: [
                Container(
                  width: 64, height: 64,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: LinearGradient(colors: [
                      accent.withOpacity(0.25), accent.withOpacity(0.05)]),
                    border: Border.all(color: accent.withOpacity(0.4)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('JOUR',
                        style: MoneFonts.sans(size: 9, color: accent, letterSpacing: 2)),
                      Text('${e.day}',
                        style: MoneFonts.serif(size: 28, weight: FontWeight.w600, color: Colors.white)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ligne(Icons.access_time, e.quand),
                      const SizedBox(height: 4),
                      _ligne(Icons.campaign_outlined, e.via),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SectionHeader('Ordre du jour'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: MoneCard(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: e.agenda.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text('Aucun point à l\'ordre du jour.',
                      style: MoneFonts.sans(size: 13, color: MoneTokens.steel)),
                  )
                : Column(
                    children: e.agenda.asMap().entries.map((ligne) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 28, height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.05),
                            ),
                            child: Center(
                              child: Text('${ligne.key + 1}',
                                style: MoneFonts.serif(size: 14, color: MoneTokens.gold)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Text(ligne.value, style: MoneFonts.sans(size: 13))),
                        ],
                      ),
                    )).toList(),
                  ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 24, 18, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Rappel WhatsApp',
                style: MoneFonts.serif(size: 22, weight: FontWeight.w600)),
              MonePill.green('● ${e.via}'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: MoneCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.chat, size: 16, color: MoneTokens.greenSoft),
                  const SizedBox(width: 8),
                  Text('TEMPLATE MONE NGUEMA',
                    style: MoneFonts.sans(
                      size: 11, color: MoneTokens.greenSoft, letterSpacing: 1.5)),
                ]),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '"Rappel automatique MONE Nguema :\n${e.titre} — ${e.quand}. ★"',
                    style: MoneFonts.mono(
                      size: 10, color: MoneTokens.goldSoft, letterSpacing: 0.3),
                  ),
                ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Row(children: [
                if (peutEditer) ...[
                  Expanded(
                    child: MoneButton(
                      label: 'Modifier',
                      icon: Icons.edit_outlined,
                      primary: false,
                      onPressed: () => _modifier(e),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: MoneButton(
                    label: _envoiEnCours ? 'Envoi en cours…' : 'Renvoyer WhatsApp',
                    // null pendant l'envoi → bouton désactivé (anti double-appui).
                    onPressed: _envoiEnCours ? null : () => _renvoyerRappel(e),
                  ),
                ),
              ]),
              if (peutSupprimer) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: MoneButton(
                    label: 'Supprimer l\'événement',
                    icon: Icons.delete_outline,
                    primary: false,
                    onPressed: () => _supprimer(e),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _ligne(IconData icone, String texte) => Row(children: [
    Icon(icone, size: 14, color: MoneTokens.gold),
    const SizedBox(width: 6),
    Expanded(child: Text(texte, style: MoneFonts.sans(size: 12))),
  ]);
}
