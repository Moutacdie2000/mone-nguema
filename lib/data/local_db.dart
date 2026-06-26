import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'local_db.g.dart';

// Les DAO sont déclarés dans des fichiers séparés (`part of`) afin de garder
// ce fichier lisible tout en laissant le codegen Drift générer leurs mixins
// dans `local_db.g.dart`.
part 'daos/dao_utilisateurs.dart';
part 'daos/dao_boutiques.dart';
part 'daos/dao_matieres.dart';
part 'daos/dao_evenements.dart';
part 'daos/dao_finance.dart';
part 'daos/dao_production.dart';
part 'daos/dao_chat.dart';
part 'daos/dao_notifications.dart';
part 'daos/dao_types.dart';
part 'daos/dao_ventes.dart';
part 'daos/dao_outbox.dart';

// ---------------------------------------------------------------------------
// Tables POS existantes (Jalon 8 — caisse hors-ligne). Inchangées.
// ---------------------------------------------------------------------------

/// Ventes encaissées en caisse (POS hors-ligne — Jalon 8).
/// L'identifiant est généré localement (préfixe `LOC-`) puis remplacé par
/// l'identifiant serveur lors de la synchronisation.
class Ventes extends Table {
  TextColumn get id => text()();
  // Pas de clé étrangère : la boutique reste un simple texte (cf. tâche A1).
  TextColumn get boutiqueId => text()();
  RealColumn get total => real()();
  RealColumn get remise => real().withDefault(const Constant(0))();
  TextColumn get moyenPaiement => text()();
  TextColumn get caissierId => text().nullable()();
  DateTimeColumn get creeLe => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Lignes d'un panier rattachées à une vente.
class LignesPanier extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get venteId => text().references(Ventes, #id)();
  TextColumn get produitId => text()();
  IntColumn get quantite => integer()();
  RealColumn get prixUnitaire => real()();
}

/// File des ventes en attente d'envoi vers l'API.
class SyncEnAttente extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get venteId => text().references(Ventes, #id)();
  DateTimeColumn get fileLe => dateTime().withDefault(currentDateAndTime)();
  IntColumn get tentatives => integer().withDefault(const Constant(0))();
  TextColumn get derniereErreur => text().nullable()();
}

// ---------------------------------------------------------------------------
// Tables métier (tâche A1-DATA — persistance local-first de toutes les entités).
// Clé primaire `text` (UUID) sauf indication ; montants `real`.
// ---------------------------------------------------------------------------

/// Comptes utilisateurs (auth) et fiches employé (RH, gamification).
class Utilisateurs extends Table {
  TextColumn get id => text()();
  TextColumn get email => text()();
  TextColumn get motDePasseHash => text()();
  TextColumn get sel => text()();
  TextColumn get role => text()();
  TextColumn get nom => text()();
  TextColumn get initiales => text().withDefault(const Constant(''))();
  TextColumn get poste => text().withDefault(const Constant(''))();
  TextColumn get telephone => text().withDefault(const Constant(''))();
  RealColumn get salaireBase => real().withDefault(const Constant(0))();
  RealColumn get performanceMois => real().withDefault(const Constant(0))();
  IntColumn get points => integer().withDefault(const Constant(0))();
  // Badges stockés en CSV (séparés par des virgules).
  TextColumn get badges => text().withDefault(const Constant(''))();
  BoolColumn get actif => boolean().withDefault(const Constant(true))();
  DateTimeColumn get creeLe => dateTime().withDefault(currentDateAndTime)();
  // Synchro : horodatage de dernière modification + drapeau « à pousser ».
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {email},
      ];
}

/// Boutiques / points de vente sur la carte du Cameroun.
class Boutiques extends Table {
  TextColumn get id => text()();
  TextColumn get nom => text()();
  TextColumn get ville => text()();
  TextColumn get region => text()();
  RealColumn get caMois => real().withDefault(const Constant(0))();
  TextColumn get statut => text().withDefault(const Constant('open'))();
  IntColumn get stockRatio => integer().withDefault(const Constant(100))();
  RealColumn get mapX => real().withDefault(const Constant(50))();
  RealColumn get mapY => real().withDefault(const Constant(100))();
  // Synchro : horodatage de dernière modification + drapeau « à pousser ».
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Matières premières (stock). Soft-delete via `estActif`.
class Matieres extends Table {
  TextColumn get id => text()();
  TextColumn get nom => text()();
  TextColumn get icon => text().withDefault(const Constant('◐'))();
  TextColumn get unite => text()();
  TextColumn get categorie => text().nullable()();
  // Quantité active (disponible immédiatement).
  RealColumn get actif => real().withDefault(const Constant(0))();
  RealColumn get reserve => real().withDefault(const Constant(0))();
  RealColumn get prixUnitaire => real().withDefault(const Constant(0))();
  RealColumn get seuilCritique => real().withDefault(const Constant(25))();
  // Soft-delete : false = matière archivée.
  BoolColumn get estActif => boolean().withDefault(const Constant(true))();
  // Synchro : horodatage de dernière modification + drapeau « à pousser ».
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Mouvements de stock (entrées, sorties, ajustements) sur une matière.
class MouvementsStock extends Table {
  TextColumn get id => text()();
  TextColumn get matiereId => text().references(Matieres, #id)();
  // 'in' | 'out' | 'adjustment'
  TextColumn get genre => text()();
  RealColumn get quantite => real()();
  TextColumn get libelle => text().withDefault(const Constant(''))();
  DateTimeColumn get faitLe => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Évènements de l'agenda (réunions, livraisons, etc.).
class Evenements extends Table {
  TextColumn get id => text()();
  IntColumn get jour => integer()();
  TextColumn get titre => text()();
  TextColumn get quand => text().withDefault(const Constant(''))();
  TextColumn get via => text().withDefault(const Constant('Push automatique'))();
  TextColumn get couleur => text().withDefault(const Constant('gold'))();
  TextColumn get typeEvenement => text().nullable()();
  DateTimeColumn get debut => dateTime().nullable()();
  TextColumn get lieu => text().nullable()();
  // Lignes d'agenda séparées par '\n'.
  TextColumn get agenda => text().withDefault(const Constant(''))();
  // Synchro : horodatage de dernière modification + drapeau « à pousser ».
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Périodes financières mensuelles (revenu / dépenses).
class PeriodesFinance extends Table {
  TextColumn get id => text()();
  TextColumn get mois => text()();
  TextColumn get moisLabel => text()();
  RealColumn get revenuBrut => real()();
  RealColumn get depenses => real()();
  // Synchro : horodatage de dernière modification + drapeau « à pousser ».
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {mois},
      ];
}

/// Lots de production (atelier).
class LotsProduction extends Table {
  TextColumn get id => text()();
  TextColumn get libelle => text()();
  TextColumn get statut => text().withDefault(const Constant('planned'))();
  IntColumn get cible => integer().withDefault(const Constant(0))();
  IntColumn get produit => integer().withDefault(const Constant(0))();
  // Employé en charge de la production (référence libre, pas de FK).
  TextColumn get responsableId => text().nullable()();
  DateTimeColumn get eta => dateTime().nullable()();
  // Synchro : horodatage de dernière modification + drapeau « à pousser ».
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Canaux de discussion (groupes ou messages directs).
class Canaux extends Table {
  TextColumn get id => text()();
  TextColumn get nom => text()();
  TextColumn get iconGlyph => text().withDefault(const Constant('◉'))();
  BoolColumn get dm => boolean().withDefault(const Constant(false))();
  TextColumn get avatarInitiales => text().nullable()();
  // Synchro : horodatage de dernière modification + drapeau « à pousser ».
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Messages de chat rattachés à un canal.
class MessagesChat extends Table {
  TextColumn get id => text()();
  TextColumn get canalId => text().references(Canaux, #id)();
  TextColumn get auteur => text()();
  TextColumn get texte => text()();
  DateTimeColumn get envoyeLe => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get deMoi => boolean().withDefault(const Constant(false))();
  BoolColumn get lu => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Notifications applicatives (push, alertes…).
class Notifications extends Table {
  TextColumn get id => text()();
  TextColumn get genre => text()();
  TextColumn get titre => text()();
  TextColumn get sousTitre => text().nullable()();
  TextColumn get tag => text().nullable()();
  BoolColumn get lu => boolean().withDefault(const Constant(false))();
  DateTimeColumn get le => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Référentiel typé (listes de valeurs paramétrables : unités, moyens de
/// paiement, statuts, types d'évènement, etc.).
class TypeItems extends Table {
  TextColumn get id => text()();
  TextColumn get categorie => text()();
  TextColumn get valeur => text()();
  TextColumn get libelle => text()();
  TextColumn get couleur => text().nullable()();
  IntColumn get ordre => integer().withDefault(const Constant(0))();
  BoolColumn get actif => boolean().withDefault(const Constant(true))();
  // Synchro : horodatage de dernière modification + drapeau « à pousser ».
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get dirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {categorie, valeur},
      ];
}

/// File de synchronisation générique (outbox pattern).
///
/// Chaque mutation d'une entité métier y dépose une opération sérialisée
/// (`payloadJson`). Le moteur de synchro consomme les lignes par ordre
/// d'arrivée (`enqueuedAt`), les pousse vers l'API puis les supprime ; en cas
/// d'échec il incrémente `tentatives` et reprogramme `prochaineTentative`.
class Outbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  // Nom logique de l'entité (ex. 'utilisateur', 'boutique', 'matiere').
  TextColumn get entite => text()();
  // Identifiant de l'entité concernée (UUID texte de la table source).
  TextColumn get entiteId => text()();
  // 'create' | 'update' | 'delete'
  TextColumn get operation => text()();
  // Charge utile sérialisée en JSON (état de l'entité ou diff).
  TextColumn get payloadJson => text()();
  DateTimeColumn get enqueuedAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get tentatives => integer().withDefault(const Constant(0))();
  // Horodatage du prochain essai (back-off) ; `null` = à envoyer dès que possible.
  DateTimeColumn get prochaineTentative => dateTime().nullable()();
  TextColumn get derniereErreur => text().nullable()();
}

// ---------------------------------------------------------------------------
// Base de données.
// ---------------------------------------------------------------------------

/// Base de données locale SQLite (drift) — persistance local-first complète.
@DriftDatabase(
  tables: [
    // POS (Jalon 8)
    Ventes,
    LignesPanier,
    SyncEnAttente,
    // Métier (tâche A1-DATA)
    Utilisateurs,
    Boutiques,
    Matieres,
    MouvementsStock,
    Evenements,
    PeriodesFinance,
    LotsProduction,
    Canaux,
    MessagesChat,
    Notifications,
    TypeItems,
    // Synchro (tâche A1-DATA)
    Outbox,
  ],
  daos: [
    DaoUtilisateurs,
    DaoBoutiques,
    DaoMatieres,
    DaoEvenements,
    DaoFinance,
    DaoProduction,
    DaoChat,
    DaoNotifications,
    DaoTypes,
    DaoVentes,
    DaoOutbox,
  ],
)
class BaseLocale extends _$BaseLocale {
  /// L'exécuteur optionnel permet d'injecter une base en mémoire dans les tests.
  BaseLocale([QueryExecutor? executor]) : super(executor ?? _ouvrir());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _semerTypesParDefaut();
        },
        // Recréation destructive : application pré-1.0, base de démonstration
        // sans données réelles à préserver. On supprime toutes les tables puis
        // on recrée le schéma et on re-sème le référentiel typé.
        onUpgrade: (m, from, to) async {
          for (final entite in allSchemaEntities) {
            await m.deleteTable(entite.entityName);
          }
          await m.createAll();
          await _semerTypesParDefaut();
        },
      );

  /// Sème les types par défaut du référentiel (idempotent — `onConflict`
  /// ignore les lignes déjà présentes sur la clé unique {categorie, valeur}).
  /// Les catégories `categorie_stock`, `poste` et `badge` restent vides.
  Future<void> _semerTypesParDefaut() async {
    var ordre = 0;
    TypeItemsCompanion ligne(
      String categorie,
      String valeur,
      String libelle, {
      String? couleur,
    }) =>
        TypeItemsCompanion.insert(
          id: '$categorie:$valeur',
          categorie: categorie,
          valeur: valeur,
          libelle: libelle,
          couleur: Value(couleur),
          ordre: Value(ordre++),
        );

    final defauts = <TypeItemsCompanion>[
      // Unités de stock.
      ligne('unite_stock', 'kg', 'kg'),
      ligne('unite_stock', 'L', 'L'),
      ligne('unite_stock', 'unité', 'unité'),
      // Moyens de paiement.
      ligne('moyen_paiement', 'cash', 'Espèces'),
      ligne('moyen_paiement', 'card', 'Carte'),
      ligne('moyen_paiement', 'mobile_money', 'Mobile Money'),
      ligne('moyen_paiement', 'credit', 'Crédit'),
      // Statuts de production.
      ligne('statut_production', 'planned', 'Planifié'),
      ligne('statut_production', 'in_progress', 'En cours'),
      ligne('statut_production', 'done', 'Terminé'),
      // Types d'évènement (avec couleur).
      ligne('type_evenement', 'meeting', 'Réunion', couleur: 'gold'),
      ligne('type_evenement', 'delivery', 'Livraison', couleur: 'blue'),
      ligne('type_evenement', 'demo', 'Démonstration', couleur: 'gold'),
      ligne('type_evenement', 'audit', 'Audit', couleur: 'red'),
      ligne('type_evenement', 'closing', 'Clôture', couleur: 'gold'),
    ];

    for (final c in defauts) {
      await into(typeItems).insert(c, mode: InsertMode.insertOrIgnore);
    }
  }

  static QueryExecutor _ouvrir() => driftDatabase(name: 'mone_pos');
}

/// Instance unique partagée par les services.
/// Réassignable en test pour injecter une base en mémoire.
BaseLocale baseLocale = BaseLocale();
