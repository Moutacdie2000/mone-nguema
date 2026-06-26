import 'package:flutter/material.dart';

import '../data/repositories/notification_repository.dart';
import '../routes.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/shared.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<GroupeNotif>> _futur;

  @override
  void initState() {
    super.initState();
    _futur = notificationRepository.liste();
  }

  void _recharger() => setState(() => _futur = notificationRepository.liste());

  /// Marque toutes les notifications comme lues puis recharge la liste.
  Future<void> _toutMarquerLu() async {
    try {
      await notificationRepository.toutMarquerLu();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Toutes les notifications sont marquées comme lues')),
      );
      _recharger();
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(messageErreurApi(err))),
      );
    }
  }

  /// Ouvre l'écran lié au type de notification [kind].
  /// Les types sans destination dédiée laissent l'utilisateur sur place.
  void _ouvrirPourKind(String kind) {
    final route = switch (kind) {
      'stock_alert' => AppRoutes.stock,
      'payslip' => AppRoutes.personnel,
      'whatsapp' => AppRoutes.chat,
      'delivery' => AppRoutes.calendar,
      _ => null,
    };
    if (route != null) Navigator.pushNamed(context, route);
  }

  /// Icône associée au type de notification [kind].
  IconData _iconePourKind(String kind) => switch (kind) {
        'delivery' => Icons.local_shipping_outlined,
        'payslip' => Icons.payments_outlined,
        'stock_alert' => Icons.inventory_2_outlined,
        'whatsapp' => Icons.chat,
        _ => Icons.notifications_none,
      };

  /// Couleur d'accent associée au type de notification [kind].
  Color _couleurPourKind(String kind) => switch (kind) {
        'stock_alert' => MoneTokens.redSoft,
        'delivery' => MoneTokens.greenSoft,
        'payslip' => MoneTokens.gold,
        'whatsapp' => MoneTokens.greenSoft,
        _ => MoneTokens.blueLight,
      };

  /// Horodatage relatif simple à partir d'une date ISO 8601 [iso].
  String _horodatage(String iso) {
    final quand = DateTime.tryParse(iso)?.toLocal();
    if (quand == null) return '';
    final ecart = DateTime.now().difference(quand);
    if (ecart.inMinutes < 1) return 'à l\'instant';
    if (ecart.inMinutes < 60) return 'il y a ${ecart.inMinutes} min';
    if (ecart.inHours < 24) return 'il y a ${ecart.inHours} h';
    if (ecart.inDays < 7) return 'il y a ${ecart.inDays} j';
    final jj = quand.day.toString().padLeft(2, '0');
    final mm = quand.month.toString().padLeft(2, '0');
    return '$jj/$mm';
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      ctx: 'Centre de notifications',
      child: SafeArea(
        top: false,
        child: FutureBuilder<List<GroupeNotif>>(
          future: _futur,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const MoneLoading();
            }
            if (snap.hasError) {
              return MoneErrorView(message: messageErreurApi(snap.error), onRetry: _recharger);
            }
            final groupes = snap.data ?? const <GroupeNotif>[];
            if (groupes.isEmpty) {
              return const MoneEmptyState(
                icone: Icons.notifications_none,
                titre: 'Aucune notification',
                sousTitre: 'Vous êtes à jour.',
              );
            }
            final total = groupes.fold<int>(0, (s, g) => s + g.items.length);
            final nonLues = groupes.fold<int>(
              0,
              (s, g) => s + g.items.where((i) => !i.lu).length,
            );

            return ListView(
              padding: const EdgeInsets.only(top: 100, bottom: 24),
              children: [
                PageHeader(
                  eyebrowText: '$nonLues nouvelles · $total au total',
                  title: 'Notifications',
                ),
                ...groupes.expand((g) => [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 6),
                    child: Text(g.label.toUpperCase(),
                      style: MoneFonts.sans(size: 9, color: MoneTokens.gold, letterSpacing: 3)),
                  ),
                  ...g.items.map((n) => Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                    child: MoneCard(
                      goldEdge: !n.lu,
                      onTap: () => _ouvrirPourKind(n.kind),
                      padding: const EdgeInsets.all(12),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.white.withOpacity(0.04),
                          ),
                          child: Icon(_iconePourKind(n.kind), size: 18, color: _couleurPourKind(n.kind)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              if (!n.lu) ...[
                                Container(
                                  margin: const EdgeInsets.only(top: 5, right: 6),
                                  width: 6, height: 6,
                                  decoration: const BoxDecoration(
                                    color: MoneTokens.gold, shape: BoxShape.circle),
                                ),
                              ],
                              Expanded(child: Text(n.titre,
                                style: MoneFonts.sans(
                                  size: 12,
                                  weight: n.lu ? FontWeight.w400 : FontWeight.w600,
                                  color: n.lu ? MoneTokens.light : Colors.white,
                                ))),
                              if (n.tag != null) ...[
                                const SizedBox(width: 8),
                                Text(n.tag!,
                                  style: MoneFonts.sans(size: 8, color: MoneTokens.steel, letterSpacing: 1.5)),
                              ],
                            ]),
                            const SizedBox(height: 4),
                            Text(
                              [
                                if (n.sousTitre != null) n.sousTitre!,
                                _horodatage(n.le),
                              ].where((s) => s.isNotEmpty).join(' · '),
                              style: MoneFonts.sans(size: 11, color: MoneTokens.steel),
                            ),
                          ],
                        )),
                      ]),
                    ),
                  )),
                ]),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: SizedBox(width: double.infinity,
                    child: MoneButton(
                      label: 'Tout marquer comme lu',
                      primary: false,
                      onPressed: nonLues > 0 ? _toutMarquerLu : null,
                    )),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
