import 'dart:async';

import 'package:flutter/material.dart';
import '../routes.dart';
import '../theme.dart';
import '../data/repositories/search_repository.dart';
import '../widgets/app_shell.dart';
import '../widgets/shared.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _ctrl = TextEditingController();
  Timer? _debounce;

  String _requete = '';
  Future<List<ResultatRecherche>>? _futur;

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  /// Relance la recherche après un court délai pour limiter les appels réseau.
  void _surFrappe(String valeur) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () => _lancerRecherche(valeur));
  }

  /// Soumet immédiatement la requête courante (touche « entrée »).
  void _soumettre(String valeur) {
    _debounce?.cancel();
    _lancerRecherche(valeur);
  }

  void _lancerRecherche(String valeur) {
    final terme = valeur.trim();
    setState(() {
      _requete = terme;
      _futur = terme.isEmpty ? null : searchRepository.rechercher(terme);
    });
  }

  /// Icône associée au type de résultat [type].
  IconData _iconePourType(String type) => switch (type) {
        'stock' => Icons.inventory_2_outlined,
        'store' => Icons.location_on_outlined,
        'employee' => Icons.person_outline,
        'event' => Icons.calendar_month_outlined,
        _ => Icons.search,
      };

  /// Libellé de section associé au type de résultat [type].
  String _libellePourType(String type) => switch (type) {
        'stock' => 'Stock',
        'store' => 'Boutiques',
        'employee' => 'Personnel',
        'event' => 'Agenda',
        _ => 'Autres',
      };

  /// Navigue vers l'écran de détail correspondant au type du résultat [r].
  void _ouvrir(ResultatRecherche r) {
    final route = switch (r.type) {
      'stock' => AppRoutes.stockDetail,
      'store' => AppRoutes.storeDetail,
      'employee' => AppRoutes.profile,
      'event' => AppRoutes.eventDetail,
      _ => null,
    };
    if (route != null) {
      Navigator.pushNamed(context, route, arguments: r.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentRoute: AppRoutes.search,
      child: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.only(top: 100, bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white.withOpacity(0.05),
                  border: Border.all(color: MoneTokens.gold.withOpacity(0.35)),
                ),
                child: Row(children: [
                  const Icon(Icons.search, size: 18, color: MoneTokens.gold),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      style: MoneFonts.sans(size: 14),
                      textInputAction: TextInputAction.search,
                      onChanged: _surFrappe,
                      onSubmitted: _soumettre,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Rechercher…',
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: Colors.white.withOpacity(0.1)),
                    ),
                    child: Text('⌘K',
                      style: MoneFonts.mono(size: 9, color: MoneTokens.steel, letterSpacing: 1.5)),
                  ),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
              child: Wrap(spacing: 6, runSpacing: 6, children: [
                MonePill.gold('Tout'),
                const MonePill(label: 'Stock'),
                const MonePill(label: 'Production'),
                const MonePill(label: 'Personnel'),
                const MonePill(label: 'Chat'),
                const MonePill(label: 'Boutiques'),
              ]),
            ),
            _corps(),
          ],
        ),
      ),
    );
  }

  /// Corps dynamique : invite, chargement, erreur ou résultats groupés.
  Widget _corps() {
    final futur = _futur;
    if (futur == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(18, 40, 18, 0),
        child: Center(
          child: Text('Saisissez un terme pour lancer la recherche',
            style: MoneFonts.sans(size: 13, color: MoneTokens.steel)),
        ),
      );
    }
    return FutureBuilder<List<ResultatRecherche>>(
      future: futur,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const MoneLoading();
        }
        if (snap.hasError) {
          return MoneErrorView(
            message: messageErreurApi(snap.error),
            onRetry: () => _lancerRecherche(_requete),
          );
        }
        final resultats = snap.data ?? const <ResultatRecherche>[];
        if (resultats.isEmpty) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(18, 40, 18, 0),
            child: Center(
              child: Text('Aucun résultat pour « ${_requete.toUpperCase()} »',
                style: MoneFonts.sans(size: 13, color: MoneTokens.steel)),
            ),
          );
        }

        // Regroupe les résultats par type pour conserver la mise en page par section.
        final groupes = <String, List<ResultatRecherche>>{};
        for (final r in resultats) {
          groupes.putIfAbsent(r.type, () => []).add(r);
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 6, 18, 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('${resultats.length} RÉSULTATS POUR « ${_requete.toUpperCase()} »',
                  style: MoneFonts.mono(size: 10, color: MoneTokens.steel, letterSpacing: 1.5)),
              ),
            ),
            ...groupes.entries.expand((g) => [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
                child: Row(children: [
                  Text(_libellePourType(g.key).toUpperCase(),
                    style: MoneFonts.sans(size: 10, color: MoneTokens.gold, letterSpacing: 2)),
                  const SizedBox(width: 8),
                  Expanded(child: Container(height: 1, color: MoneTokens.gold.withOpacity(0.3))),
                  const SizedBox(width: 8),
                  Text('${g.value.length}',
                    style: MoneFonts.sans(size: 10, color: MoneTokens.steel)),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: MoneCard(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    children: g.value.map((it) => Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () => _ouvrir(it),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                          child: Row(children: [
                            Icon(_iconePourType(it.type), size: 18, color: MoneTokens.gold),
                            const SizedBox(width: 12),
                            Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(it.titre, style: MoneFonts.sans(size: 13)),
                                const SizedBox(height: 2),
                                Text(it.sousTitre, style: MoneFonts.sans(size: 11, color: MoneTokens.steel)),
                              ],
                            )),
                            Text(it.tag,
                              style: MoneFonts.sans(size: 8, color: MoneTokens.steel, letterSpacing: 1.5)),
                          ]),
                        ),
                      ),
                    )).toList(),
                  ),
                ),
              ),
            ]),
          ],
        );
      },
    );
  }
}
