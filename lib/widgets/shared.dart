import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../data/api_client.dart';
import '../theme.dart';
import 'crown_mark.dart';

/// Carte arrondie style MONE (fond translucide + bordure subtile).
class MoneCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final bool goldEdge;
  final VoidCallback? onTap;

  const MoneCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.goldEdge = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: goldEdge
              ? [MoneTokens.gold.withOpacity(0.08), MoneTokens.gold.withOpacity(0.02)]
              : [Colors.white.withOpacity(0.06), Colors.white.withOpacity(0.02)],
        ),
        border: Border.all(
          color: goldEdge ? MoneTokens.gold.withOpacity(0.35) : Colors.white.withOpacity(0.08),
        ),
      ),
      padding: padding,
      child: child,
    );
    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: card,
      ),
    );
  }
}

/// Petite pastille colorée style MONE.
class MonePill extends StatelessWidget {
  final String label;
  final Color? color;
  final Color? bg;
  final Color? border;
  final IconData? leading;

  const MonePill({
    super.key,
    required this.label,
    this.color,
    this.bg,
    this.border,
    this.leading,
  });

  factory MonePill.green(String label) => MonePill(
    label: label, color: MoneTokens.greenSoft,
    bg: MoneTokens.profitHigh.withOpacity(0.15),
    border: MoneTokens.profitHigh.withOpacity(0.4),
  );
  factory MonePill.red(String label) => MonePill(
    label: label, color: MoneTokens.redSoft,
    bg: MoneTokens.loss.withOpacity(0.18),
    border: MoneTokens.loss.withOpacity(0.5),
  );
  factory MonePill.gold(String label, {IconData? leading}) => MonePill(
    label: label, leading: leading, color: MoneTokens.gold,
    bg: MoneTokens.gold.withOpacity(0.10),
    border: MoneTokens.gold.withOpacity(0.45),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg ?? Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: border ?? Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            Icon(leading, size: 10, color: color ?? MoneTokens.light),
            const SizedBox(width: 4),
          ],
          Text(label.toUpperCase(),
            style: MoneFonts.sans(
              size: 10, weight: FontWeight.w600,
              color: color ?? MoneTokens.light, letterSpacing: 1.2,
            )),
        ],
      ),
    );
  }
}

/// KPI label + valeur.
class KpiTile extends StatelessWidget {
  final String label;
  final String value;
  final String? sub;
  final Color? valueColor;
  final double valueSize;
  final TextAlign align;

  const KpiTile({
    super.key,
    required this.label,
    required this.value,
    this.sub,
    this.valueColor,
    this.valueSize = 22,
    this.align = TextAlign.left,
  });

  @override
  Widget build(BuildContext context) {
    final txt = align == TextAlign.center
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start;
    return Column(
      crossAxisAlignment: txt,
      children: [
        Text(label.toUpperCase(),
          style: MoneFonts.label(color: MoneTokens.steel)),
        const SizedBox(height: 4),
        Text(value,
          style: MoneFonts.serif(
            size: valueSize, weight: FontWeight.w600,
            color: valueColor ?? Colors.white,
            letterSpacing: -0.3,
          )),
        if (sub != null) ...[
          const SizedBox(height: 6),
          Text(sub!,
            style: MoneFonts.sans(size: 11, color: MoneTokens.light.withOpacity(0.7))),
        ],
      ],
    );
  }
}

/// Sparkline simple via fl_chart.
class Sparkline extends StatelessWidget {
  final List<double> data;
  final Color color;
  final double height;
  final bool fill;

  const Sparkline({
    super.key,
    required this.data,
    this.color = MoneTokens.gold,
    this.height = 60,
    this.fill = true,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return SizedBox(height: height);
    final spots = <FlSpot>[
      for (var i = 0; i < data.length; i++) FlSpot(i.toDouble(), data[i]),
    ];
    final minY = data.reduce(math.min);
    final maxY = data.reduce(math.max);
    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minY: minY - (maxY - minY) * 0.05,
          maxY: maxY + (maxY - minY) * 0.05,
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          lineTouchData: const LineTouchData(enabled: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: color,
              barWidth: 1.8,
              dotData: FlDotData(
                show: true,
                checkToShowDot: (s, _) => s.x == spots.last.x,
                getDotPainter: (s, _, __, ___) =>
                  FlDotCirclePainter(radius: 3, color: color, strokeWidth: 0),
              ),
              belowBarData: BarAreaData(
                show: fill,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [color.withOpacity(0.35), color.withOpacity(0)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Anneau de progression avec label central.
class ProgressRing extends StatelessWidget {
  final double percent;
  final double size;
  final Color color;
  final String label;
  final String? sub;

  const ProgressRing({
    super.key,
    required this.percent,
    required this.label,
    this.sub,
    this.size = 80,
    this.color = MoneTokens.gold,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size, height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size, height: size,
            child: CircularProgressIndicator(
              value: percent.clamp(0, 100) / 100,
              strokeWidth: 6,
              backgroundColor: Colors.white.withOpacity(0.08),
              valueColor: AlwaysStoppedAnimation(color),
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label,
                style: MoneFonts.serif(size: size * 0.25, weight: FontWeight.w600, color: Colors.white)),
              if (sub != null)
                Text(sub!.toUpperCase(),
                  style: MoneFonts.sans(size: 8, color: MoneTokens.steel, letterSpacing: 1)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Eyebrow / section title.
class SectionHeader extends StatelessWidget {
  final String title;
  const SectionHeader(this.title, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 24, 18, 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(title, style: MoneFonts.serif(size: 22, weight: FontWeight.w600)),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [MoneTokens.gold.withOpacity(0.5), Colors.transparent],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Bouton primary (or) MONE.
class MoneButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool primary;
  const MoneButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.primary = true,
  });

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[Icon(icon, size: 16), const SizedBox(width: 8)],
        Text(label,
          style: MoneFonts.sans(
            size: 13, weight: FontWeight.w600,
            color: primary ? const Color(0xFF1A1305) : MoneTokens.light,
            letterSpacing: 0.5,
          )),
      ],
    );
    return Material(
      borderRadius: BorderRadius.circular(12),
      color: primary ? null : Colors.white.withOpacity(0.04),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onPressed,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: primary
                ? const LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [MoneTokens.gold, MoneTokens.goldDark])
                : null,
            border: primary
                ? null
                : Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          child: child,
        ),
      ),
    );
  }
}

/// Petit éclairage Eyebrow doré (texte en haut de page).
Widget eyebrow(String text, {Color color = MoneTokens.gold}) => Text(
  text.toUpperCase(),
  style: MoneFonts.sans(
    size: 10, weight: FontWeight.w600, color: color, letterSpacing: 3,
  ),
);

/// Header de page (eyebrow + titre serif + sous-titre).
class PageHeader extends StatelessWidget {
  final String eyebrowText;
  final String title;
  final String? subtitle;
  const PageHeader({
    super.key,
    required this.eyebrowText,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          eyebrow(eyebrowText),
          const SizedBox(height: 6),
          Text(title, style: MoneFonts.serif(size: 28, weight: FontWeight.w600, color: Colors.white)),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(subtitle!.toUpperCase(),
              style: MoneFonts.sans(size: 11, color: MoneTokens.steel, letterSpacing: 1)),
          ],
        ],
      ),
    );
  }
}

/// Fond bleu MONE avec pattern subtil.
class MoneBackground extends StatelessWidget {
  final Widget child;
  const MoneBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D1F55), Color(0xFF102A6F), Color(0xFF061030)],
          stops: [0, 0.4, 1],
        ),
      ),
      child: child,
    );
  }
}

/// Indicateur de chargement — couronne dorée en rotation lente (Jalon 2).
class MoneLoading extends StatefulWidget {
  final String message;
  final double taille;
  const MoneLoading({super.key, this.message = 'Chargement…', this.taille = 56});

  @override
  State<MoneLoading> createState() => _MoneLoadingState();
}

class _MoneLoadingState extends State<MoneLoading> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RotationTransition(
              turns: _ctrl,
              child: CrownMark(size: widget.taille, withLetter: false),
            ),
            const SizedBox(height: 12),
            Text(widget.message,
              style: MoneFonts.sans(size: 12, color: MoneTokens.steel, letterSpacing: 1)),
          ],
        ),
      ),
    );
  }
}

/// Vue d'erreur réutilisable avec bouton « Réessayer » (Jalon 2).
class MoneErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const MoneErrorView({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: MoneTokens.redSoft, size: 48),
            const SizedBox(height: 12),
            Text(message,
              textAlign: TextAlign.center,
              style: MoneFonts.sans(size: 13, color: MoneTokens.steel)),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              MoneButton(label: 'Réessayer', icon: Icons.refresh, onPressed: onRetry),
            ],
          ],
        ),
      ),
    );
  }
}

/// Traduit une erreur réseau en message lisible (français) pour [MoneErrorView].
String messageErreurApi(Object? erreur) {
  if (erreur is ApiException) {
    if (erreur.isNotFound) return 'Données introuvables.';
    if (erreur.isAuthError) return 'Session expirée. Reconnectez-vous.';
    if (erreur.isForbidden) return 'Accès restreint à votre rôle.';
    if (erreur.isRateLimit) return 'Trop de requêtes. Patientez un instant.';
    return erreur.message;
  }
  return 'Connexion impossible. Vérifiez votre réseau et réessayez.';
}

// ───────────────────────────── Helpers transverses (A4-SHARED) ──────────────

/// Met en forme un montant en FCFA : entier, séparateur de milliers (fine
/// espace U+202F), suffixe « FCFA ». Gère le signe négatif.
/// Ex. `formatFCFA(12500)` → « 12 500 FCFA », `formatFCFA(-3000)` → « -3 000 FCFA ».
String formatFCFA(num montant) {
  final entier = montant.round();
  final negatif = entier < 0;
  final chiffres = entier.abs().toString();

  // Insère une fine espace tous les 3 chiffres en partant de la droite.
  final tampon = StringBuffer();
  for (var i = 0; i < chiffres.length; i++) {
    if (i != 0 && (chiffres.length - i) % 3 == 0) tampon.write(' ');
    tampon.write(chiffres[i]);
  }

  final signe = negatif ? '-' : '';
  return '$signe${tampon.toString()} FCFA';
}

/// Comme [formatFCFA] mais préfixe « + » pour les montants positifs (soldes).
/// Ex. `formatFCFASigne(4000)` → « +4 000 FCFA », `formatFCFASigne(0)` → « 0 FCFA ».
String formatFCFASigne(num montant) {
  if (montant.round() > 0) return '+${formatFCFA(montant)}';
  return formatFCFA(montant);
}

/// Demande confirmation avant une suppression définitive.
/// Renvoie `true` si l'utilisateur confirme, `false` sinon (annulation / hors-dialogue).
Future<bool> confirmerSuppression(
  BuildContext context, {
  required String libelle,
}) async {
  final confirme = await showDialog<bool>(
    context: context,
    builder: (contexteDialogue) {
      return AlertDialog(
        backgroundColor: MoneTokens.ink,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
        title: Text('Supprimer ?',
          style: MoneFonts.serif(size: 22, weight: FontWeight.w600, color: Colors.white)),
        content: Text('Action définitive : $libelle.',
          style: MoneFonts.sans(size: 13, color: MoneTokens.steel)),
        actionsPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(contexteDialogue, false),
            child: Text('Annuler',
              style: MoneFonts.sans(
                size: 13, weight: FontWeight.w600, color: MoneTokens.steel)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(contexteDialogue, true),
            child: Text('Supprimer',
              style: MoneFonts.sans(
                size: 13, weight: FontWeight.w600, color: MoneTokens.loss)),
          ),
        ],
      );
    },
  );
  return confirme ?? false;
}

/// Affiche une SnackBar verte de confirmation (succès).
void messageSucces(BuildContext context, String texte) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(texte,
        style: MoneFonts.sans(size: 13, color: Colors.white)),
      backgroundColor: MoneTokens.profitHigh,
    ),
  );
}

/// État vide réutilisable : carte centrée avec icône discrète, titre serif,
/// sous-titre et un bouton doré optionnel ([onAction]).
class MoneEmptyState extends StatelessWidget {
  final String titre;
  final String sousTitre;
  final String? labelAction;
  final VoidCallback? onAction;
  final IconData icone;

  const MoneEmptyState({
    super.key,
    required this.titre,
    required this.sousTitre,
    this.labelAction,
    this.onAction,
    this.icone = Icons.inbox_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: MoneCard(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icone, size: 40, color: MoneTokens.steel.withOpacity(0.5)),
              const SizedBox(height: 14),
              Text(titre,
                textAlign: TextAlign.center,
                style: MoneFonts.serif(
                  size: 20, weight: FontWeight.w600, color: Colors.white)),
              const SizedBox(height: 6),
              Text(sousTitre,
                textAlign: TextAlign.center,
                style: MoneFonts.sans(size: 13, color: MoneTokens.steel)),
              if (onAction != null) ...[
                const SizedBox(height: 18),
                MoneButton(
                  label: labelAction ?? 'Continuer',
                  onPressed: onAction,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
