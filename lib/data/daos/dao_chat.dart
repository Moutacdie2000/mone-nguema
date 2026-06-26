part of '../local_db.dart';

/// Accès aux canaux de discussion et à leurs messages.
@DriftAccessor(tables: [Canaux, MessagesChat])
class DaoChat extends DatabaseAccessor<BaseLocale> with _$DaoChatMixin {
  DaoChat(super.db);

  /// Tous les canaux, triés par nom.
  Future<List<CanauxData>> listerCanaux() =>
      (select(canaux)..orderBy([(c) => OrderingTerm(expression: c.nom)]))
          .get();

  /// Insère un canal ; renvoie l'identifiant du compagnon.
  Future<int> insererCanal(CanauxCompanion compagnon) =>
      into(canaux).insert(compagnon);

  /// Supprime un canal et ses messages (suppression manuelle des messages
  /// d'abord, faute de cascade déclarée).
  Future<void> supprimerCanal(String id) => transaction(() async {
        await (delete(messagesChat)..where((m) => m.canalId.equals(id))).go();
        await (delete(canaux)..where((c) => c.id.equals(id))).go();
      });

  /// Messages d'un canal, du plus ancien au plus récent.
  Future<List<MessagesChatData>> messages(String canalId) => (select(messagesChat)
        ..where((m) => m.canalId.equals(canalId))
        ..orderBy([(m) => OrderingTerm(expression: m.envoyeLe)]))
      .get();

  /// Envoie (insère) un message ; renvoie l'identifiant du compagnon.
  Future<int> envoyerMessage(MessagesChatCompanion compagnon) =>
      into(messagesChat).insert(compagnon);

  /// Marque tous les messages d'un canal comme lus.
  Future<int> marquerCanalLu(String canalId) =>
      (update(messagesChat)..where((m) => m.canalId.equals(canalId)))
          .write(const MessagesChatCompanion(lu: Value(true)));
}
