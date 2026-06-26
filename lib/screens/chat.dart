import 'package:flutter/material.dart';
import '../theme.dart';
import '../models.dart';
import '../routes.dart';
import '../data/repositories/chat_repository.dart';
import '../widgets/app_shell.dart';
import '../widgets/shared.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late Future<List<Channel>> _futur;

  @override
  void initState() {
    super.initState();
    _futur = chatRepository.canaux();
  }

  void _recharger() => setState(() => _futur = chatRepository.canaux());

  /// Ouvre le fil d'un canal puis recharge la liste au retour (les compteurs de
  /// non-lus et le dernier message sont alors à jour).
  Future<void> _ouvrirCanal(String canalId) async {
    await Navigator.pushNamed(context, AppRoutes.chatThread, arguments: canalId);
    if (mounted) _recharger();
  }

  /// Demande un nom de canal puis le crée via le repository et recharge.
  Future<void> _creerCanal() async {
    final controleur = TextEditingController();
    final nom = await showDialog<String>(
      context: context,
      builder: (contexteDialogue) {
        return AlertDialog(
          backgroundColor: MoneTokens.ink,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: Colors.white.withOpacity(0.08)),
          ),
          title: Text('Nouveau canal',
            style: MoneFonts.serif(size: 22, weight: FontWeight.w600, color: Colors.white)),
          content: TextField(
            controller: controleur,
            autofocus: true,
            style: MoneFonts.sans(size: 13),
            textInputAction: TextInputAction.done,
            onSubmitted: (valeur) => Navigator.pop(contexteDialogue, valeur),
            decoration: InputDecoration(
              hintText: 'Nom du canal…',
              hintStyle: MoneFonts.sans(size: 13, color: MoneTokens.steel),
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(contexteDialogue),
              child: Text('Annuler',
                style: MoneFonts.sans(size: 13, weight: FontWeight.w600, color: MoneTokens.steel)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(contexteDialogue, controleur.text),
              child: Text('Créer',
                style: MoneFonts.sans(size: 13, weight: FontWeight.w600, color: MoneTokens.gold)),
            ),
          ],
        );
      },
    );
    controleur.dispose();
    if (nom == null || nom.trim().isEmpty || !mounted) return;
    await chatRepository.creerCanal(nom: nom.trim());
    if (!mounted) return;
    _recharger();
    messageSucces(context, 'Canal créé');
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentRoute: AppRoutes.chat,
      child: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.only(top: 100, bottom: 110),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    eyebrow('Module 08'),
                    const SizedBox(height: 4),
                    Text('Chat', style: MoneFonts.serif(size: 28, color: Colors.white, weight: FontWeight.w600)),
                    Text('MESSAGERIE CRYPTÉE · INTERNE',
                      style: MoneFonts.sans(size: 11, color: MoneTokens.steel, letterSpacing: 1)),
                  ]),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    MonePill.gold('E2E', leading: Icons.lock_outline),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _creerCanal,
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: MoneTokens.gold.withOpacity(0.15),
                          border: Border.all(color: MoneTokens.gold.withOpacity(0.4)),
                        ),
                        child: const Icon(Icons.add, size: 18, color: MoneTokens.gold),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  color: Colors.white.withOpacity(0.05),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: Row(children: [
                  const Icon(Icons.search, size: 16, color: MoneTokens.steel),
                  const SizedBox(width: 8),
                  Text('Rechercher un canal ou un message…',
                    style: MoneFonts.sans(size: 12, color: MoneTokens.steel)),
                ]),
              ),
            ),
            const SizedBox(height: 10),
            _sectionCanaux(),
          ],
        ),
      ),
    );
  }

  /// Liste des canaux alimentée par le repository (état chargement / erreur).
  Widget _sectionCanaux() {
    return FutureBuilder<List<Channel>>(
      future: _futur,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const MoneLoading();
        }
        if (snap.hasError) {
          return MoneErrorView(message: messageErreurApi(snap.error), onRetry: _recharger);
        }
        final channels = snap.data ?? const <Channel>[];
        if (channels.isEmpty) {
          return MoneEmptyState(
            icone: Icons.forum_outlined,
            titre: 'Aucune discussion',
            sousTitre: 'Créez un canal pour démarrer une conversation interne.',
            labelAction: 'Créer un canal',
            onAction: _creerCanal,
          );
        }
        return Column(
          children: channels.asMap().entries.map((entry) {
            final i = entry.key;
            final ch = entry.value;
            return Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
              child: MoneCard(
                // Chaque canal est cliquable : on transmet son id, que le fil de
                // discussion réutilise pour charger l'historique et l'envoi.
                onTap: () => _ouvrirCanal(ch.id),
                goldEdge: i == 0,
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  Container(
                    width: 42, height: 42,
                    decoration: BoxDecoration(
                      shape: ch.dm ? BoxShape.circle : BoxShape.rectangle,
                      borderRadius: ch.dm ? null : BorderRadius.circular(12),
                      gradient: ch.dm
                        ? const LinearGradient(colors: [MoneTokens.blueSoft, MoneTokens.blue])
                        : null,
                      color: ch.dm ? null : MoneTokens.gold.withOpacity(0.15),
                    ),
                    child: Center(
                      child: Text(
                        ch.dm ? (ch.avatarInitiales ?? '') : ch.iconGlyph,
                        style: ch.dm
                          ? MoneFonts.sans(size: 13, weight: FontWeight.w600, color: Colors.white)
                          : MoneFonts.serif(size: 18, color: MoneTokens.gold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(ch.name, style: MoneFonts.sans(size: 13)),
                            Text(ch.time, style: MoneFonts.sans(size: 10, color: MoneTokens.steel)),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(ch.last,
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: MoneFonts.sans(size: 11, color: MoneTokens.steel)),
                      ],
                    ),
                  ),
                  if (ch.unread > 0) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                      decoration: BoxDecoration(
                        color: MoneTokens.gold,
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Center(child: Text('${ch.unread}',
                        style: MoneFonts.sans(size: 10, weight: FontWeight.w700, color: const Color(0xFF1A1305)))),
                    ),
                  ],
                ]),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
