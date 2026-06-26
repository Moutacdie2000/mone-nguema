import 'package:flutter/material.dart';
import '../theme.dart';
import '../routes.dart';
import '../widgets/app_shell.dart';
import '../widgets/shared.dart';

class SitemapScreen extends StatelessWidget {
  const SitemapScreen({super.key});

  static const _arch = [
    ('00',   'Splash',              AppRoutes.splash,        '◉', 'Boot · animations · 800ms', 'GET /app/version'),
    ('00',   'Connexion',           AppRoutes.login,         '◐', 'RBAC · sélection rôle', 'POST /auth/login'),
    ('01',   'Tableau de bord',     AppRoutes.dashboard,     '◈', 'KPIs · activité · accès rapide', 'GET /dashboard/summary'),
    ('02',   'Stock Réserve',       AppRoutes.stock,         '◇', 'Liste matières · ratios', 'GET /stock'),
    ('02.D', '↳ Fiche matière',     AppRoutes.stockDetail,   '·', 'Mouvements · fournisseur', 'GET /stock/{id}'),
    ('03',   'Chiffre d\'Affaires', AppRoutes.finances,      '◐', 'Registre 6 mois · charte logique', 'GET /finances/period'),
    ('04',   'Calendrier',          AppRoutes.calendar,      '◉', 'Événements · rappels auto', 'GET /events'),
    ('04.D', '↳ Détail événement',  AppRoutes.eventDetail,   '·', 'Ordre du jour · destinataires WhatsApp', 'GET /events/{id}'),
    ('05',   'Personnel & Paies',   AppRoutes.personnel,     '◈', 'Registre RH · algorithme paie', 'GET /employees'),
    ('05.D', '↳ Fiche de paie',     AppRoutes.payslip,       '·', 'PDF · signature SHA256 · WhatsApp', 'GET /employees/{id}/payslip'),
    ('06',   'Performances',        AppRoutes.performances,  '◐', 'Classement · gamification · badges', 'GET /performance/leaderboard'),
    ('06.D', '↳ Profil employé',    AppRoutes.profile,       '·', 'Distinctions · activité · évolution', 'GET /employees/{id}/profile'),
    ('07',   'Points de Vente',     AppRoutes.pdv,           '◇', 'Carte · 7 boutiques · CA', 'GET /stores'),
    ('07.D', '↳ Détail boutique',   AppRoutes.storeDetail,   '·', 'Inventaire · équipe · ventes 7j', 'GET /stores/{id}'),
    ('07.F', '↳ Caisse / POS',      AppRoutes.caisse,        '·', 'Panier · paiement · ticket', 'POST /sales'),
    ('08',   'Chat',                AppRoutes.chat,          '◉', 'Canaux · DM · E2E', 'GET /chat/channels'),
    ('08.D', '↳ Conversation',      AppRoutes.chatThread,    '·', 'Messages temps réel · WebSocket', 'WS /chat/{id}'),
    ('PRD',  'Production',          AppRoutes.production,    '◈', 'Lots actifs · consommation', 'GET /production/batches'),
    ('SRC',  'Recherche globale',   AppRoutes.search,        '◐', 'Index multi-modules', 'GET /search?q='),
    ('NTF',  'Notifications',       AppRoutes.notifications, '◇', 'Push · WhatsApp · email', 'GET /notifications'),
    ('CFG',  'Paramètres',          AppRoutes.settings,      '◈', 'Profil · langue · sécurité', 'GET /me'),
  ];

  static const _tokens = [
    ('Bleu Roi', '#102A6F', 'Fond principal', MoneTokens.blue),
    ('Doré', '#C5A059', 'Accents prestige', MoneTokens.gold),
    ('Gris Clair', '#E0E0E0', 'Titres', MoneTokens.light),
    ('Gris Acier', '#A0A0A0', 'Texte secondaire', MoneTokens.steel),
    ('Vert · Profit', '#006D4E', '> 4 000 FCFA', MoneTokens.profitHigh),
    ('Bleu · Stable', '#3B69B9', '2 000–4 000 FCFA', MoneTokens.blueSoft),
    ('Rouge · Perte', '#8B1F2D', '< 2 000 FCFA', MoneTokens.loss),
    ('Surface', '#1D1B20', 'Mode sombre', MoneTokens.surfaceDark),
  ];

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentRoute: AppRoutes.sitemap,
      child: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.only(top: 100, bottom: 24),
          children: [
            const PageHeader(
              eyebrowText: 'Architecture · 21 écrans',
              title: 'Plan développeur',
              subtitle: 'Routes · endpoints · navigation',
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(children: [
                Expanded(child: MoneCard(padding: const EdgeInsets.all(12),
                  child: KpiTile(label: 'Écrans', value: '21', align: TextAlign.center, valueSize: 22))),
                const SizedBox(width: 12),
                Expanded(child: MoneCard(padding: const EdgeInsets.all(12),
                  child: KpiTile(label: 'Modules', value: '8', valueColor: MoneTokens.gold, align: TextAlign.center, valueSize: 22))),
                const SizedBox(width: 12),
                Expanded(child: MoneCard(padding: const EdgeInsets.all(12),
                  child: KpiTile(label: 'Rôles RBAC', value: '3', align: TextAlign.center, valueSize: 22))),
              ]),
            ),
            const SectionHeader('Tous les écrans'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: MoneCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: _arch.asMap().entries.map((entry) {
                    final i = entry.key;
                    final r = entry.value;
                    final isChild = r.$1.contains('.');
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => Navigator.pushNamed(context, r.$3),
                        child: Container(
                          padding: EdgeInsets.fromLTRB(14 + (isChild ? 12 : 0), 12, 14, 12),
                          decoration: BoxDecoration(
                            color: isChild ? Colors.white.withOpacity(0.015) : Colors.transparent,
                            border: i < _arch.length - 1
                              ? Border(bottom: BorderSide(color: Colors.white.withOpacity(0.06)))
                              : null,
                          ),
                          child: Row(children: [
                            SizedBox(width: 38, child: Text(r.$1,
                              style: MoneFonts.mono(size: 9, color: MoneTokens.gold, letterSpacing: 1))),
                            SizedBox(width: 14, child: Text(r.$4,
                              style: const TextStyle(color: MoneTokens.gold, fontSize: 14))),
                            const SizedBox(width: 8),
                            Expanded(child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.$2, style: MoneFonts.sans(size: 12, weight: FontWeight.w500)),
                                const SizedBox(height: 2),
                                Text(r.$5, style: MoneFonts.sans(size: 9, color: MoneTokens.steel)),
                                const SizedBox(height: 2),
                                Text(r.$6, style: MoneFonts.mono(size: 9, color: MoneTokens.goldDark)),
                              ],
                            )),
                            const Icon(Icons.arrow_forward_ios, size: 10, color: MoneTokens.steel),
                          ]),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SectionHeader('Tokens de la charte'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 3.0,
                children: _tokens.map((t) => MoneCard(
                  padding: const EdgeInsets.all(10),
                  child: Row(children: [
                    Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: t.$4,
                        border: Border.all(color: Colors.white.withOpacity(0.1)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t.$1, style: MoneFonts.sans(size: 10, weight: FontWeight.w500)),
                      Text(t.$2, style: MoneFonts.mono(size: 9, color: MoneTokens.gold)),
                    ])),
                  ]),
                )).toList(),
              ),
            ),
            const SectionHeader('Intégrations'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: MoneCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.chat, size: 16, color: MoneTokens.greenSoft),
                      const SizedBox(width: 8),
                      Text('WhatsApp Business · Twilio',
                        style: MoneFonts.sans(size: 12, weight: FontWeight.w500)),
                    ]),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'final svc = WhatsAppService.fromEnv();\nawait svc.sendReminder(\n  employeePhone: "+237699020812",\n  eventLabel: "Réunion 14:30",\n);',
                        style: MoneFonts.mono(size: 10, color: MoneTokens.goldSoft, letterSpacing: 0.3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: SizedBox(width: double.infinity,
                child: MoneButton(label: 'Exporter spec APK', icon: Icons.download)),
            ),
          ],
        ),
      ),
    );
  }
}
