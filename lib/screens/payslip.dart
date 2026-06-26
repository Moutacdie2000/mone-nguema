import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../data/repositories/employee_repository.dart';
import '../services/payroll.dart';
import '../services/pdf_generator.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/crown_mark.dart';
import '../widgets/shared.dart';

class PayslipScreen extends StatefulWidget {
  const PayslipScreen({super.key});

  @override
  State<PayslipScreen> createState() => _PayslipScreenState();
}

class _PayslipScreenState extends State<PayslipScreen> {
  late final String _id;
  late Future<FichePaie> _futur;

  /// Mois courant au format 'AAAA-MM' (transmis à l'API pour la fiche).
  String get _moisCourant {
    final maintenant = DateTime.now();
    return '${maintenant.year.toString().padLeft(4, '0')}-'
        '${maintenant.month.toString().padLeft(2, '0')}';
  }

  /// Libellé du virement : le 02 du mois suivant le mois de la fiche.
  /// Dérivé de [_moisCourant] ('AAAA-MM'), p. ex. « Virement le 02/06/2026 »
  /// pour une fiche de mai.
  String get _libelleVirement {
    final parts = _moisCourant.split('-');
    var annee = int.parse(parts[0]);
    var mois = int.parse(parts[1]) + 1;
    if (mois > 12) {
      mois = 1;
      annee += 1;
    }
    final moisLabel = mois.toString().padLeft(2, '0');
    return 'Virement le 02/$moisLabel/$annee';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _id = ModalRoute.of(context)!.settings.arguments as String;
    _futur = employeeRepository.fichePaie(_id, mois: _moisCourant);
  }

  void _recharger() => setState(
      () => _futur = employeeRepository.fichePaie(_id, mois: _moisCourant));

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      ctx: 'Module 05 · Fiche de paie',
      child: SafeArea(
        top: false,
        child: FutureBuilder<FichePaie>(
          future: _futur,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const MoneLoading();
            }
            if (snap.hasError) {
              return MoneErrorView(
                message: messageErreurApi(snap.error), onRetry: _recharger);
            }
            final fiche = snap.data!;
            return _contenu(context, fiche);
          },
        ),
      ),
    );
  }

  /// Mise en page du bulletin à partir des valeurs réelles de [fiche].
  Widget _contenu(BuildContext context, FichePaie fiche) {
    final employe = fiche.employe;
    final temoin = fiche.scenarioTemoin;
    // Empreinte abrégée pour l'affichage (premiers/derniers caractères).
    final signature = fiche.signatureSha256.length > 8
        ? '${fiche.signatureSha256.substring(0, 4)}…'
            '${fiche.signatureSha256.substring(fiche.signatureSha256.length - 4)}'
        : fiche.signatureSha256;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 100, 18, 24),
      children: [
        MoneCard(
          goldEdge: true,
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [
                    MoneTokens.gold.withOpacity(0.18), MoneTokens.gold.withOpacity(0.03)]),
                  border: Border(bottom: BorderSide(color: MoneTokens.gold.withOpacity(0.25))),
                ),
                child: Row(
                  children: [
                    const CrownMark(size: 48),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('FICHE DE PAIE',
                            style: MoneFonts.serif(size: 18, weight: FontWeight.w600, color: Colors.white, letterSpacing: 2)),
                          const SizedBox(height: 4),
                          Text('${fiche.periodeLabel.toUpperCase()} · MAISON MONE NGUEMA',
                            style: MoneFonts.sans(size: 10, color: MoneTokens.gold, letterSpacing: 2)),
                        ],
                      ),
                    ),
                    if (temoin != null) MonePill.gold('Témoin $temoin'),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              eyebrow('Salariée'),
                              const SizedBox(height: 4),
                              Text(employe.nom,
                                style: MoneFonts.serif(size: 20, weight: FontWeight.w600, color: Colors.white)),
                              const SizedBox(height: 2),
                              Text('${employe.poste} · ID #EMP-${employe.id}',
                                style: MoneFonts.sans(size: 11, color: MoneTokens.steel)),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            eyebrow('Période'),
                            const SizedBox(height: 4),
                            Text(fiche.periodeLabel, style: MoneFonts.sans(size: 12)),
                            const SizedBox(height: 2),
                            Text('Mensuel', style: MoneFonts.mono(size: 10, color: MoneTokens.steel)),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(),
                    _line('Salaire de base', formatFCFA(fiche.base)),
                    _line('Performance mensuelle', '${fiche.performance.toStringAsFixed(0)} %', muted: true),
                    _line('Prime de rendement', formatFCFA(fiche.bonus),
                      sub: 'Formule : (perf − 100) × 10 FCFA'),
                    _line('Cotisations sociales (15%)', '−${formatFCFA(fiche.cotisations)}', color: MoneTokens.redSoft),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: MoneTokens.gold.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: MoneTokens.gold.withOpacity(0.35)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              eyebrow('Net à payer'),
                              const SizedBox(height: 4),
                              Text(_libelleVirement,
                                style: MoneFonts.sans(size: 10, color: MoneTokens.steel)),
                            ],
                          ),
                          Text(formatFCFA(fiche.net),
                            style: MoneFonts.serif(size: 30, weight: FontWeight.w600, color: MoneTokens.gold)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '${temoin != null ? 'SCÉNARIO TÉMOIN $temoin — VALIDÉ ✓\n' : ''}'
                      '${fiche.base.toStringAsFixed(0)} + ${fiche.bonus.toStringAsFixed(0)} − ${fiche.cotisations.toStringAsFixed(0)} = ${formatFCFA(fiche.net)}\n\n'
                      'RÉF · ${fiche.ref}\n'
                      'SIGNATURE NUMÉRIQUE · SHA256 $signature',
                      style: MoneFonts.mono(size: 9, color: MoneTokens.steel, letterSpacing: 1.2),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  border: Border(top: BorderSide(color: MoneTokens.gold.withOpacity(0.15))),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('★ ARTISANAT D\'AFRIQUE ★',
                      style: MoneFonts.sans(size: 8, color: MoneTokens.gold, letterSpacing: 3)),
                    Text('yaoundé · cameroun',
                      style: MoneFonts.sans(size: 8, color: MoneTokens.steel, letterSpacing: 2)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: MoneButton(
            label: 'Envoyer', icon: Icons.chat, primary: false,
            onPressed: () => _envoyerWhatsapp(context))),
          const SizedBox(width: 8),
          Expanded(child: MoneButton(
            label: 'PDF', icon: Icons.download,
            onPressed: () => _exporterPdf(context, fiche))),
        ]),
      ],
    );
  }

  Widget _line(String l, String v, {String? sub, Color? color, bool muted = false}) =>
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l, style: MoneFonts.sans(size: 12)),
                if (sub != null) ...[
                  const SizedBox(height: 3),
                  Text(sub, style: MoneFonts.mono(size: 9, color: MoneTokens.steel)),
                ],
              ],
            ),
          ),
          Text(v, style: MoneFonts.mono(
            size: 13,
            color: color ?? (muted ? MoneTokens.steel : Colors.white),
            weight: FontWeight.w500,
          )),
        ],
      ),
    );

  /// Envoie la fiche de paie du mois via WhatsApp (Twilio côté serveur).
  Future<void> _envoyerWhatsapp(BuildContext context) async {
    try {
      await employeeRepository.envoyerPaieWhatsapp(_id, mois: _moisCourant);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fiche envoyée par WhatsApp')));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(messageErreurApi(e))));
    }
  }

  /// Génère et partage la fiche de paie en PDF (Jalon 5).
  Future<void> _exporterPdf(BuildContext context, FichePaie fiche) async {
    // Reconstruit le bulletin attendu par [PdfGenerator] depuis les valeurs réelles.
    final bulletin = Payslip(
      base: fiche.base,
      performance: fiche.performance,
      bonus: fiche.bonus,
      cotisations: fiche.cotisations,
      net: fiche.net,
    );
    try {
      final octets = await PdfGenerator.generatePayslip(
        fiche.employe, bulletin,
        mois: fiche.periodeLabel,
        reference: fiche.ref,
        dateVirement: _libelleVirement,
      );
      await Printing.sharePdf(
        bytes: octets, filename: 'fiche-paie-${fiche.employe.id}-$_moisCourant.pdf');
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Échec de la génération du PDF : $e')));
      }
    }
  }
}
