/// Génération du bulletin de paie au format PDF — Jalon 5.
///
/// Reproduit fidèlement l'écran `PayslipScreen` (carte bleu nuit à liseré or)
/// sous forme d'un document A4 prêt à imprimer ou à partager.
///
/// Les polices sont chargées depuis Google Fonts via `PdfGoogleFonts` ; chaque
/// chargement est protégé par un repli sur une police standard PDF afin que la
/// génération fonctionne hors ligne et dans les tests unitaires.

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'package:mone_nguema/models.dart';
import 'package:mone_nguema/services/payroll.dart';

class PdfGenerator {
  /// Formate un montant en FCFA (entier, séparateur de milliers fine espace,
  /// suffixe « FCFA ») — aligné sur `formatFCFA` de l'app.
  static String _fcfa(num v) {
    final n = v.round();
    final s = n.abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(' ');
      buf.write(s[i]);
    }
    return '${n < 0 ? '-' : ''}$buf FCFA';
  }

  // Couleurs identité — alignées sur `MoneTokens` (theme.dart).
  static final PdfColor _bleu = PdfColor.fromInt(0xFF102A6F);
  static final PdfColor _bleuProfond = PdfColor.fromInt(0xFF0A1B4A);
  static final PdfColor _or = PdfColor.fromInt(0xFFC5A059);
  static final PdfColor _rouge = PdfColor.fromInt(0xFF8B1F2D);
  static final PdfColor _acier = PdfColor.fromInt(0xFFA0A0A0);
  static const PdfColor _blanc = PdfColors.white;

  // Teintes or translucides (fonds et bordures).
  static final PdfColor _orFond = PdfColor.fromInt(0x1AC5A059);
  static final PdfColor _orBordure = PdfColor.fromInt(0x59C5A059);

  /// Charge une police distante (Google Fonts) en se repliant sur une police
  /// standard PDF si le chargement échoue (hors ligne, tests…).
  static Future<pw.Font> _police(
    Future<pw.Font> Function() distant,
    pw.Font Function() secours,
  ) async {
    try {
      return await distant();
    } catch (_) {
      return secours();
    }
  }

  /// Produit le bulletin de paie de [employe] pour [mois] au format PDF.
  ///
  /// Renvoie les octets bruts du document (`%PDF-…`), prêts à être écrits sur
  /// disque, partagés ou imprimés.
  static Future<Uint8List> generatePayslip(
    Employee employe,
    Payslip bulletin, {
    String mois = 'Mai 2026',
    String reference = 'MONE-PAY-202605-001',
    String? dateVirement,
  }) async {
    // Libellé du virement : fourni par l'appelant (02 du mois suivant la fiche),
    // sinon repli générique sans date figée.
    final libelleVirement = dateVirement ?? 'Virement le 02 du mois suivant';
    // Polices : serif pour les titres, sans pour l'UI, mono pour les chiffres.
    final serif = await _police(
      PdfGoogleFonts.cormorantGaramondSemiBold,
      pw.Font.timesBold,
    );
    final serifReg = await _police(
      PdfGoogleFonts.cormorantGaramondRegular,
      pw.Font.times,
    );
    final sans = await _police(
      PdfGoogleFonts.interTightRegular,
      pw.Font.helvetica,
    );
    final sansBold = await _police(
      PdfGoogleFonts.interTightSemiBold,
      pw.Font.helveticaBold,
    );
    final mono = await _police(
      PdfGoogleFonts.jetBrainsMonoRegular,
      pw.Font.courier,
    );

    // Détection d'un scénario témoin (A ou B) pour l'affichage du badge.
    final temoin = employe.id == 'A'
        ? 'A'
        : employe.id == 'B'
            ? 'B'
            : null;

    // Signature numérique : empreinte SHA-256 des données de paie.
    final empreinte = sha256
        .convert(utf8.encode(
          '${employe.id}|${employe.nom}|${bulletin.base}|${bulletin.performance}'
          '|${bulletin.bonus}|${bulletin.cotisations}|${bulletin.net}|$mois',
        ))
        .toString();
    final signatureCourte =
        '${empreinte.substring(0, 4)}…${empreinte.substring(empreinte.length - 4)}';

    // Styles réutilisables.
    pw.TextStyle styleSurtitre() => pw.TextStyle(
          font: sans,
          fontSize: 9,
          color: _or,
          letterSpacing: 2,
        );

    // Thème par défaut du document : serif régulier en base, gras pour les
    // titres, mono pour les chiffres. Chaque `pw.Text` précise toutefois sa
    // propre police, ce thème ne sert que de repli.
    final doc = pw.Document(
      theme: pw.ThemeData.withFont(
        base: serifReg,
        bold: serif,
        italic: serifReg,
        boldItalic: serif,
      ),
    );

    // Ligne de détail du bulletin (libellé + valeur, sous-libellé optionnel).
    pw.Widget ligne(
      String label,
      String valeur, {
      String? sous,
      PdfColor? couleur,
      bool attenue = false,
    }) {
      return pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 9),
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    label,
                    style: pw.TextStyle(font: sans, fontSize: 11, color: _blanc),
                  ),
                  if (sous != null) ...[
                    pw.SizedBox(height: 3),
                    pw.Text(
                      sous,
                      style: pw.TextStyle(font: mono, fontSize: 8, color: _acier),
                    ),
                  ],
                ],
              ),
            ),
            pw.Text(
              valeur,
              style: pw.TextStyle(
                font: mono,
                fontSize: 12,
                color: couleur ?? (attenue ? _acier : _blanc),
              ),
            ),
          ],
        ),
      );
    }

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (pw.Context context) {
          return pw.Container(
            decoration: pw.BoxDecoration(
              gradient: pw.LinearGradient(
                begin: pw.Alignment.topLeft,
                end: pw.Alignment.bottomRight,
                colors: [_bleu, _bleuProfond],
              ),
              borderRadius: pw.BorderRadius.circular(16),
              border: pw.Border.all(color: _or, width: 1.2),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                // 1) Bandeau d'en-tête — monogramme or + titre + pastille témoin.
                pw.Container(
                  padding: const pw.EdgeInsets.all(16),
                  decoration: pw.BoxDecoration(
                    border: pw.Border(
                      bottom: pw.BorderSide(color: _orBordure),
                    ),
                  ),
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.Container(
                        width: 44,
                        height: 44,
                        alignment: pw.Alignment.center,
                        decoration: pw.BoxDecoration(
                          shape: pw.BoxShape.circle,
                          border: pw.Border.all(color: _or, width: 1.2),
                        ),
                        child: pw.Text(
                          'M',
                          style: pw.TextStyle(
                            font: serif,
                            fontSize: 24,
                            color: _or,
                          ),
                        ),
                      ),
                      pw.SizedBox(width: 12),
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'FICHE DE PAIE',
                              style: pw.TextStyle(
                                font: serif,
                                fontSize: 20,
                                color: _blanc,
                                letterSpacing: 2,
                              ),
                            ),
                            pw.SizedBox(height: 4),
                            pw.Text(
                              '${mois.toUpperCase()} · MAISON MONE NGUEMA',
                              style: styleSurtitre(),
                            ),
                          ],
                        ),
                      ),
                      if (temoin != null)
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: pw.BoxDecoration(
                            color: _orFond,
                            borderRadius: pw.BorderRadius.circular(20),
                            border: pw.Border.all(color: _orBordure),
                          ),
                          child: pw.Text(
                            'TÉMOIN $temoin',
                            style: pw.TextStyle(
                              font: sansBold,
                              fontSize: 9,
                              color: _or,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // 2) Corps — identité, période, lignes de détail.
                pw.Padding(
                  padding: const pw.EdgeInsets.all(18),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                    children: [
                      pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Expanded(
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text('SALARIÉ(E)', style: styleSurtitre()),
                                pw.SizedBox(height: 4),
                                pw.Text(
                                  employe.nom,
                                  style: pw.TextStyle(
                                    font: serif,
                                    fontSize: 20,
                                    color: _blanc,
                                  ),
                                ),
                                pw.SizedBox(height: 2),
                                pw.Text(
                                  '${employe.poste} · ID #EMP-${employe.id}',
                                  style: pw.TextStyle(
                                    font: sans,
                                    fontSize: 10,
                                    color: _acier,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.end,
                            children: [
                              pw.Text('PÉRIODE', style: styleSurtitre()),
                              pw.SizedBox(height: 4),
                              pw.Text(
                                '01 — 31 $mois',
                                style: pw.TextStyle(
                                  font: sans,
                                  fontSize: 11,
                                  color: _blanc,
                                ),
                              ),
                              pw.SizedBox(height: 2),
                              pw.Text(
                                'Mensuel',
                                style: pw.TextStyle(
                                  font: mono,
                                  fontSize: 9,
                                  color: _acier,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      pw.SizedBox(height: 14),
                      pw.Divider(color: _orBordure, thickness: 0.5, height: 1),
                      ligne(
                        'Salaire de base',
                        _fcfa(bulletin.base),
                      ),
                      ligne(
                        'Performance mensuelle',
                        '${bulletin.performance.toStringAsFixed(0)} %',
                        attenue: true,
                      ),
                      ligne(
                        'Prime de rendement',
                        _fcfa(bulletin.bonus),
                        sous: 'Formule : (perf − 100) × 10 FCFA',
                      ),
                      ligne(
                        'Cotisations sociales (15%)',
                        '−${_fcfa(bulletin.cotisations)}',
                        couleur: _rouge,
                      ),
                      pw.SizedBox(height: 16),

                      // 3) Encadré « Net à payer ».
                      pw.Container(
                        padding: const pw.EdgeInsets.all(14),
                        decoration: pw.BoxDecoration(
                          color: _orFond,
                          borderRadius: pw.BorderRadius.circular(12),
                          border: pw.Border.all(color: _orBordure),
                        ),
                        child: pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: pw.CrossAxisAlignment.center,
                          children: [
                            pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text('NET À PAYER', style: styleSurtitre()),
                                pw.SizedBox(height: 4),
                                pw.Text(
                                  libelleVirement,
                                  style: pw.TextStyle(
                                    font: sans,
                                    fontSize: 9,
                                    color: _acier,
                                  ),
                                ),
                              ],
                            ),
                            pw.Text(
                              _fcfa(bulletin.net),
                              style: pw.TextStyle(
                                font: serif,
                                fontSize: 30,
                                color: _or,
                              ),
                            ),
                          ],
                        ),
                      ),
                      pw.SizedBox(height: 14),

                      // 4) Bloc technique — témoin, calcul, référence, signature.
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          if (temoin != null) ...[
                            pw.Text(
                              'SCÉNARIO TÉMOIN $temoin — VALIDÉ',
                              style: pw.TextStyle(
                                font: mono,
                                fontSize: 8,
                                color: _acier,
                              ),
                            ),
                            pw.SizedBox(height: 4),
                          ],
                          pw.Text(
                            '${bulletin.base.toStringAsFixed(0)} '
                            '+ ${bulletin.bonus.toStringAsFixed(0)} '
                            '− ${bulletin.cotisations.toStringAsFixed(0)} '
                            '= ${_fcfa(bulletin.net)}',
                            style: pw.TextStyle(
                              font: mono,
                              fontSize: 8,
                              color: _acier,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            'RÉF · $reference',
                            style: pw.TextStyle(
                              font: mono,
                              fontSize: 8,
                              color: _acier,
                            ),
                          ),
                          pw.SizedBox(height: 4),
                          pw.Text(
                            'SIGNATURE NUMÉRIQUE · SHA256 $signatureCourte',
                            style: pw.TextStyle(
                              font: mono,
                              fontSize: 8,
                              color: _acier,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 5) Pied de page — mentions Maison MONE Nguema.
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: pw.BoxDecoration(
                    color: _bleuProfond,
                    border: pw.Border(top: pw.BorderSide(color: _orBordure)),
                  ),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        '★ ARTISANAT D\'AFRIQUE ★',
                        style: pw.TextStyle(
                          font: sans,
                          fontSize: 8,
                          color: _or,
                          letterSpacing: 3,
                        ),
                      ),
                      pw.Text(
                        'yaoundé · cameroun',
                        style: pw.TextStyle(
                          font: sans,
                          fontSize: 8,
                          color: _acier,
                          letterSpacing: 2,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    return doc.save();
  }
}
