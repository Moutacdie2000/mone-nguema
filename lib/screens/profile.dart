import 'package:flutter/material.dart';
import '../data/local_db.dart';
import '../data/repositories/performance_repository.dart';
import '../data/repositories/types_repository.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/form_entite.dart';
import '../widgets/shared.dart';

class EmployeeProfileScreen extends StatefulWidget {
  const EmployeeProfileScreen({super.key});

  @override
  State<EmployeeProfileScreen> createState() => _EmployeeProfileScreenState();
}

/// Détail des ventes encaissées par un caissier — type renvoyé par
/// `daoVentes.detailCaissier` (signature figée par le contrat de données).
typedef DetailCaissier = ({
  int nombre,
  double total,
  double aujourdhui,
  double semaine,
  double mois,
});

class _EmployeeProfileScreenState extends State<EmployeeProfileScreen> {
  late final String _id;
  late Future<ProfilEmploye> _futur;
  // Détail du calcul de la balance (ventilation des ventes encaissées).
  late Future<DetailCaissier> _futurDetail;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _id = ModalRoute.of(context)!.settings.arguments as String;
    _futur = performanceRepository.profil(_id);
    _futurDetail = baseLocale.daoVentes.detailCaissier(_id);
  }

  void _recharger() => setState(() {
    _futur = performanceRepository.profil(_id);
    _futurDetail = baseLocale.daoVentes.detailCaissier(_id);
  });

  /// Décerne un badge à l'employé : choisit le type de badge dans le référentiel
  /// (catégorie `badge`), appelle [PerformanceRepository.decerner] puis
  /// rafraîchit le profil et confirme par une SnackBar.
  Future<void> _decernerBadge(ProfilEmploye profil) async {
    // Référentiel des badges paramétrables ; on retire ceux déjà acquis.
    final types = await typeRepository.parCategorie(CategoriesType.badge);
    final dejaAcquis = profil.badgesAcquis.toSet();
    final disponibles =
        types.where((t) => !dejaAcquis.contains(t.code)).toList();

    if (!mounted) return;
    if (disponibles.isEmpty) {
      messageSucces(context, 'Aucun badge disponible à décerner.');
      return;
    }

    final options = [
      for (final type in disponibles)
        OptionMenu(valeur: type.code, libelle: type.libelle),
    ];

    final resultat = await ouvrirFormulaireEntite(
      context: context,
      eyebrow: 'Distinction',
      titre: 'Décerner un badge',
      labelBouton: 'Décerner',
      champs: [
        ChampMenu(
          cle: 'badge',
          label: 'Badge',
          icone: Icons.military_tech_outlined,
          requis: true,
          options: options,
        ),
      ],
      onSubmit: (valeurs) async {
        await performanceRepository.decerner(
          employeId: _id,
          badge: valeurs['badge'] ?? '',
        );
      },
    );

    if (resultat == true && mounted) {
      _recharger();
      messageSucces(context, 'Badge décerné.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      ctx: 'Module 06 · Profil',
      child: SafeArea(
        top: false,
        child: FutureBuilder<ProfilEmploye>(
          future: _futur,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const MoneLoading();
            }
            if (snap.hasError) {
              return MoneErrorView(
                message: messageErreurApi(snap.error), onRetry: _recharger);
            }
            final profil = snap.data!;
            return _contenu(profil);
          },
        ),
      ),
    );
  }

  /// Mise en page du profil à partir des données réelles de [profil].
  Widget _contenu(ProfilEmploye profil) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 100, 18, 24),
      children: [
        MoneCard(
          goldEdge: true,
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [MoneTokens.gold, MoneTokens.goldDark]),
                  border: Border.all(color: MoneTokens.goldSoft.withOpacity(0.6), width: 2),
                  boxShadow: [BoxShadow(color: MoneTokens.gold.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8))],
                ),
                child: Center(child: Text(profil.initiales,
                  style: MoneFonts.sans(size: 24, weight: FontWeight.w700, color: const Color(0xFF1A1305)))),
              ),
              const SizedBox(height: 10),
              Text(profil.nom, style: MoneFonts.serif(size: 22, color: Colors.white)),
              const SizedBox(height: 2),
              Text('★ ${profil.poste.toUpperCase()}',
                textAlign: TextAlign.center,
                style: MoneFonts.sans(size: 10, color: MoneTokens.gold, letterSpacing: 2)),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _Stat('Rôle', _libelleRole(profil.role)),
                  Container(width: 1, height: 30, color: Colors.white.withOpacity(0.1)),
                  _Stat('Points', _formaterPoints(profil.points), color: MoneTokens.gold),
                  Container(width: 1, height: 30, color: Colors.white.withOpacity(0.1)),
                  _Stat('Perf.', '${profil.performanceMois.toStringAsFixed(0)}%',
                    color: profil.performanceMois >= 100 ? MoneTokens.greenSoft : MoneTokens.redSoft),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        MoneCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              eyebrow('Balance encaissée'),
              Text(formatFCFA(profil.balance),
                style: MoneFonts.mono(
                  size: 16, color: MoneTokens.gold, weight: FontWeight.w600)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _carteCalculBalance(),
        SectionHeader('Évolution ${profil.historique.length} mois'),
        MoneCard(
          child: profil.historique.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text('Aucune donnée de tendance',
                    style: MoneFonts.sans(size: 12, color: MoneTokens.steel))),
                )
              : Sparkline(data: profil.historique, color: MoneTokens.gold, height: 68),
        ),
        const SectionHeader('Distinctions'),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.05,
          children: [
            for (final badge in profil.badgesAcquis)
              _BadgeCard(i: '◉', n: _libelleBadge(badge), d: 'Acquis'),
            for (final verrou in profil.badgesVerrouilles)
              _BadgeCard(
                i: '＋',
                n: verrou.label,
                d: '${verrou.progres}/${verrou.cible}',
                locked: true,
              ),
          ],
        ),
        const SectionHeader('Activité récente'),
        MoneCard(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: profil.activites.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Center(child: Text('Aucune activité récente',
                    style: MoneFonts.sans(size: 12, color: MoneTokens.steel))),
                )
              : Column(children: [
                  for (var i = 0; i < profil.activites.length; i++)
                    _Activity(
                      profil.activites[i].label,
                      _sousTitreActivite(profil.activites[i]),
                      last: i == profil.activites.length - 1,
                    ),
                ]),
        ),
        const SizedBox(height: 18),
        Row(children: [
          const Expanded(child: MoneButton(label: 'Message', icon: Icons.chat, primary: false)),
          const SizedBox(width: 8),
          Expanded(child: MoneButton(
            label: 'Décerner badge',
            onPressed: () => _decernerBadge(profil),
          )),
        ]),
      ],
    );
  }

  /// Carte « Comment c'est calculé » : explicite la provenance de la balance
  /// (somme des ventes encaissées par l'employé) et sa ventilation temporelle.
  /// Alimentée par `daoVentes.detailCaissier(_id)` — aucune donnée inventée.
  Widget _carteCalculBalance() {
    return FutureBuilder<DetailCaissier>(
      future: _futurDetail,
      builder: (context, snap) {
        return MoneCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.calculate_outlined,
                    size: 14, color: MoneTokens.gold),
                  const SizedBox(width: 8),
                  eyebrow("Comment c'est calculé"),
                ],
              ),
              const SizedBox(height: 12),
              _corpsCalcul(snap),
            ],
          ),
        );
      },
    );
  }

  /// Corps de la carte de calcul selon l'état du chargement du détail.
  Widget _corpsCalcul(AsyncSnapshot<DetailCaissier> snap) {
    if (snap.connectionState != ConnectionState.done) {
      return Text('Calcul en cours…',
        style: MoneFonts.sans(size: 12, color: MoneTokens.steel));
    }
    if (snap.hasError || !snap.hasData) {
      return Text('Détail du calcul indisponible.',
        style: MoneFonts.sans(size: 12, color: MoneTokens.steel));
    }

    final detail = snap.data!;
    // Aucune vente encaissée : la balance ne peut être que nulle.
    if (detail.nombre == 0) {
      return Text('Aucune vente encaissée — la balance est à 0.',
        style: MoneFonts.sans(size: 12, color: MoneTokens.steel));
    }

    final ticketMoyen = detail.total / detail.nombre;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Formule : balance = somme de N ventes = total.
        _LigneFormule(
          nombre: detail.nombre,
          total: detail.total,
        ),
        const SizedBox(height: 10),
        _LigneCalcul(
          label: 'Ticket moyen',
          valeur: formatFCFA(ticketMoyen),
        ),
        Divider(height: 18, color: Colors.white.withOpacity(0.06)),
        // Ventilation temporelle du cumul encaissé.
        _LigneCalcul(
          label: "Aujourd'hui",
          valeur: formatFCFA(detail.aujourdhui),
        ),
        const SizedBox(height: 8),
        _LigneCalcul(
          label: 'Cette semaine',
          valeur: formatFCFA(detail.semaine),
        ),
        const SizedBox(height: 8),
        _LigneCalcul(
          label: 'Ce mois',
          valeur: formatFCFA(detail.mois),
        ),
      ],
    );
  }

  /// Libellé français court du rôle métier.
  String _libelleRole(String role) => switch (role) {
    'admin' => 'Admin',
    'manager' => 'Manager',
    _ => 'Employé',
  };

  /// Points formatés avec séparateur de milliers (espace fine).
  String _formaterPoints(int points) {
    final brut = points.toString();
    final tampon = StringBuffer();
    for (var i = 0; i < brut.length; i++) {
      if (i > 0 && (brut.length - i) % 3 == 0) tampon.write(' ');
      tampon.write(brut[i]);
    }
    return tampon.toString();
  }

  /// Humanise un identifiant de badge (`excellence_x6` → `Excellence X6`).
  String _libelleBadge(String id) => id
      .split('_')
      .where((mot) => mot.isNotEmpty)
      .map((mot) => '${mot[0].toUpperCase()}${mot.substring(1)}')
      .join(' ');

  /// Sous-titre d'activité : horodatage relatif + delta de points.
  String _sousTitreActivite(ActiviteProfil activite) {
    final horodatage = _horodatageLisible(activite.le);
    final delta = '+${activite.deltaPoints} pts';
    return horodatage.isEmpty ? delta : '$horodatage · $delta';
  }

  /// Horodatage relatif lisible (« il y a … ») à partir d'une date ISO 8601.
  String _horodatageLisible(String iso) {
    final date = DateTime.tryParse(iso);
    if (date == null) return '';
    final ecart = DateTime.now().difference(date.toLocal());
    if (ecart.inSeconds < 60) return "à l'instant";
    if (ecart.inMinutes < 60) return 'il y a ${ecart.inMinutes} min';
    if (ecart.inHours < 24) return 'il y a ${ecart.inHours} h';
    if (ecart.inDays < 7) return 'il y a ${ecart.inDays} j';
    return 'il y a ${(ecart.inDays / 7).floor()} sem';
  }
}

class _Stat extends StatelessWidget {
  final String label; final String value; final Color? color;
  const _Stat(this.label, this.value, {this.color});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14),
    child: Column(children: [
      Text(label.toUpperCase(), style: MoneFonts.label()),
      const SizedBox(height: 2),
      Text(value, style: MoneFonts.serif(size: 22, weight: FontWeight.w600, color: color ?? Colors.white)),
    ]),
  );
}

class _BadgeCard extends StatelessWidget {
  final String i; final String n; final String d; final bool locked;
  const _BadgeCard({required this.i, required this.n, required this.d, this.locked = false});
  @override
  Widget build(BuildContext context) => Opacity(
    opacity: locked ? 0.5 : 1,
    child: MoneCard(
      goldEdge: !locked,
      padding: const EdgeInsets.all(10),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(i, style: TextStyle(fontSize: 22, color: locked ? MoneTokens.steel : MoneTokens.gold)),
        const SizedBox(height: 4),
        Text(n, textAlign: TextAlign.center, style: MoneFonts.serif(size: 11)),
        const SizedBox(height: 2),
        Text(d.toUpperCase(), textAlign: TextAlign.center,
          style: MoneFonts.sans(size: 8, color: MoneTokens.steel, letterSpacing: 0.8)),
      ]),
    ),
  );
}

class _Activity extends StatelessWidget {
  final String t; final String s; final bool last;
  const _Activity(this.t, this.s, {this.last = false});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      border: last ? null : Border(bottom: BorderSide(color: Colors.white.withOpacity(0.06))),
    ),
    child: Row(children: [
      const Icon(Icons.star, size: 16, color: MoneTokens.gold),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(t, style: MoneFonts.sans(size: 13)),
        Text(s, style: MoneFonts.sans(size: 11, color: MoneTokens.steel)),
      ])),
    ]),
  );
}

/// Phrase-formule expliquant la composition de la balance :
/// « Balance = somme de N ventes encaissées = total FCFA ».
class _LigneFormule extends StatelessWidget {
  final int nombre;
  final double total;
  const _LigneFormule({required this.nombre, required this.total});

  @override
  Widget build(BuildContext context) {
    final ventes = nombre > 1 ? 'ventes encaissées' : 'vente encaissée';
    return RichText(
      text: TextSpan(
        style: MoneFonts.sans(size: 12, color: MoneTokens.light, height: 1.4),
        children: [
          const TextSpan(text: 'Balance = somme de '),
          TextSpan(text: '$nombre $ventes',
            style: MoneFonts.sans(
              size: 12, color: Colors.white, weight: FontWeight.w600)),
          const TextSpan(text: ' = '),
          TextSpan(text: formatFCFA(total),
            style: MoneFonts.mono(
              size: 12, color: MoneTokens.gold, weight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Ligne label/valeur d'un poste de calcul (ticket moyen, ventilation…).
class _LigneCalcul extends StatelessWidget {
  final String label;
  final String valeur;
  const _LigneCalcul({required this.label, required this.valeur});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: MoneFonts.sans(size: 12, color: MoneTokens.steel)),
      Text(valeur,
        style: MoneFonts.mono(size: 12, color: Colors.white, weight: FontWeight.w600)),
    ],
  );
}
