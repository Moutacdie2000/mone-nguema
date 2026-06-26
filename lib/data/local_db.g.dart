// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_db.dart';

// ignore_for_file: type=lint
class $VentesTable extends Ventes with TableInfo<$VentesTable, Vente> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VentesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _boutiqueIdMeta =
      const VerificationMeta('boutiqueId');
  @override
  late final GeneratedColumn<String> boutiqueId = GeneratedColumn<String>(
      'boutique_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<double> total = GeneratedColumn<double>(
      'total', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _remiseMeta = const VerificationMeta('remise');
  @override
  late final GeneratedColumn<double> remise = GeneratedColumn<double>(
      'remise', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _moyenPaiementMeta =
      const VerificationMeta('moyenPaiement');
  @override
  late final GeneratedColumn<String> moyenPaiement = GeneratedColumn<String>(
      'moyen_paiement', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _caissierIdMeta =
      const VerificationMeta('caissierId');
  @override
  late final GeneratedColumn<String> caissierId = GeneratedColumn<String>(
      'caissier_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _creeLeMeta = const VerificationMeta('creeLe');
  @override
  late final GeneratedColumn<DateTime> creeLe = GeneratedColumn<DateTime>(
      'cree_le', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, boutiqueId, total, remise, moyenPaiement, caissierId, creeLe];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ventes';
  @override
  VerificationContext validateIntegrity(Insertable<Vente> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('boutique_id')) {
      context.handle(
          _boutiqueIdMeta,
          boutiqueId.isAcceptableOrUnknown(
              data['boutique_id']!, _boutiqueIdMeta));
    } else if (isInserting) {
      context.missing(_boutiqueIdMeta);
    }
    if (data.containsKey('total')) {
      context.handle(
          _totalMeta, total.isAcceptableOrUnknown(data['total']!, _totalMeta));
    } else if (isInserting) {
      context.missing(_totalMeta);
    }
    if (data.containsKey('remise')) {
      context.handle(_remiseMeta,
          remise.isAcceptableOrUnknown(data['remise']!, _remiseMeta));
    }
    if (data.containsKey('moyen_paiement')) {
      context.handle(
          _moyenPaiementMeta,
          moyenPaiement.isAcceptableOrUnknown(
              data['moyen_paiement']!, _moyenPaiementMeta));
    } else if (isInserting) {
      context.missing(_moyenPaiementMeta);
    }
    if (data.containsKey('caissier_id')) {
      context.handle(
          _caissierIdMeta,
          caissierId.isAcceptableOrUnknown(
              data['caissier_id']!, _caissierIdMeta));
    }
    if (data.containsKey('cree_le')) {
      context.handle(_creeLeMeta,
          creeLe.isAcceptableOrUnknown(data['cree_le']!, _creeLeMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Vente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Vente(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      boutiqueId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}boutique_id'])!,
      total: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total'])!,
      remise: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}remise'])!,
      moyenPaiement: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}moyen_paiement'])!,
      caissierId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}caissier_id']),
      creeLe: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}cree_le'])!,
    );
  }

  @override
  $VentesTable createAlias(String alias) {
    return $VentesTable(attachedDatabase, alias);
  }
}

class Vente extends DataClass implements Insertable<Vente> {
  final String id;
  final String boutiqueId;
  final double total;
  final double remise;
  final String moyenPaiement;
  final String? caissierId;
  final DateTime creeLe;
  const Vente(
      {required this.id,
      required this.boutiqueId,
      required this.total,
      required this.remise,
      required this.moyenPaiement,
      this.caissierId,
      required this.creeLe});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['boutique_id'] = Variable<String>(boutiqueId);
    map['total'] = Variable<double>(total);
    map['remise'] = Variable<double>(remise);
    map['moyen_paiement'] = Variable<String>(moyenPaiement);
    if (!nullToAbsent || caissierId != null) {
      map['caissier_id'] = Variable<String>(caissierId);
    }
    map['cree_le'] = Variable<DateTime>(creeLe);
    return map;
  }

  VentesCompanion toCompanion(bool nullToAbsent) {
    return VentesCompanion(
      id: Value(id),
      boutiqueId: Value(boutiqueId),
      total: Value(total),
      remise: Value(remise),
      moyenPaiement: Value(moyenPaiement),
      caissierId: caissierId == null && nullToAbsent
          ? const Value.absent()
          : Value(caissierId),
      creeLe: Value(creeLe),
    );
  }

  factory Vente.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Vente(
      id: serializer.fromJson<String>(json['id']),
      boutiqueId: serializer.fromJson<String>(json['boutiqueId']),
      total: serializer.fromJson<double>(json['total']),
      remise: serializer.fromJson<double>(json['remise']),
      moyenPaiement: serializer.fromJson<String>(json['moyenPaiement']),
      caissierId: serializer.fromJson<String?>(json['caissierId']),
      creeLe: serializer.fromJson<DateTime>(json['creeLe']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'boutiqueId': serializer.toJson<String>(boutiqueId),
      'total': serializer.toJson<double>(total),
      'remise': serializer.toJson<double>(remise),
      'moyenPaiement': serializer.toJson<String>(moyenPaiement),
      'caissierId': serializer.toJson<String?>(caissierId),
      'creeLe': serializer.toJson<DateTime>(creeLe),
    };
  }

  Vente copyWith(
          {String? id,
          String? boutiqueId,
          double? total,
          double? remise,
          String? moyenPaiement,
          Value<String?> caissierId = const Value.absent(),
          DateTime? creeLe}) =>
      Vente(
        id: id ?? this.id,
        boutiqueId: boutiqueId ?? this.boutiqueId,
        total: total ?? this.total,
        remise: remise ?? this.remise,
        moyenPaiement: moyenPaiement ?? this.moyenPaiement,
        caissierId: caissierId.present ? caissierId.value : this.caissierId,
        creeLe: creeLe ?? this.creeLe,
      );
  Vente copyWithCompanion(VentesCompanion data) {
    return Vente(
      id: data.id.present ? data.id.value : this.id,
      boutiqueId:
          data.boutiqueId.present ? data.boutiqueId.value : this.boutiqueId,
      total: data.total.present ? data.total.value : this.total,
      remise: data.remise.present ? data.remise.value : this.remise,
      moyenPaiement: data.moyenPaiement.present
          ? data.moyenPaiement.value
          : this.moyenPaiement,
      caissierId:
          data.caissierId.present ? data.caissierId.value : this.caissierId,
      creeLe: data.creeLe.present ? data.creeLe.value : this.creeLe,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Vente(')
          ..write('id: $id, ')
          ..write('boutiqueId: $boutiqueId, ')
          ..write('total: $total, ')
          ..write('remise: $remise, ')
          ..write('moyenPaiement: $moyenPaiement, ')
          ..write('caissierId: $caissierId, ')
          ..write('creeLe: $creeLe')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, boutiqueId, total, remise, moyenPaiement, caissierId, creeLe);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Vente &&
          other.id == this.id &&
          other.boutiqueId == this.boutiqueId &&
          other.total == this.total &&
          other.remise == this.remise &&
          other.moyenPaiement == this.moyenPaiement &&
          other.caissierId == this.caissierId &&
          other.creeLe == this.creeLe);
}

class VentesCompanion extends UpdateCompanion<Vente> {
  final Value<String> id;
  final Value<String> boutiqueId;
  final Value<double> total;
  final Value<double> remise;
  final Value<String> moyenPaiement;
  final Value<String?> caissierId;
  final Value<DateTime> creeLe;
  final Value<int> rowid;
  const VentesCompanion({
    this.id = const Value.absent(),
    this.boutiqueId = const Value.absent(),
    this.total = const Value.absent(),
    this.remise = const Value.absent(),
    this.moyenPaiement = const Value.absent(),
    this.caissierId = const Value.absent(),
    this.creeLe = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VentesCompanion.insert({
    required String id,
    required String boutiqueId,
    required double total,
    this.remise = const Value.absent(),
    required String moyenPaiement,
    this.caissierId = const Value.absent(),
    this.creeLe = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        boutiqueId = Value(boutiqueId),
        total = Value(total),
        moyenPaiement = Value(moyenPaiement);
  static Insertable<Vente> custom({
    Expression<String>? id,
    Expression<String>? boutiqueId,
    Expression<double>? total,
    Expression<double>? remise,
    Expression<String>? moyenPaiement,
    Expression<String>? caissierId,
    Expression<DateTime>? creeLe,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (boutiqueId != null) 'boutique_id': boutiqueId,
      if (total != null) 'total': total,
      if (remise != null) 'remise': remise,
      if (moyenPaiement != null) 'moyen_paiement': moyenPaiement,
      if (caissierId != null) 'caissier_id': caissierId,
      if (creeLe != null) 'cree_le': creeLe,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VentesCompanion copyWith(
      {Value<String>? id,
      Value<String>? boutiqueId,
      Value<double>? total,
      Value<double>? remise,
      Value<String>? moyenPaiement,
      Value<String?>? caissierId,
      Value<DateTime>? creeLe,
      Value<int>? rowid}) {
    return VentesCompanion(
      id: id ?? this.id,
      boutiqueId: boutiqueId ?? this.boutiqueId,
      total: total ?? this.total,
      remise: remise ?? this.remise,
      moyenPaiement: moyenPaiement ?? this.moyenPaiement,
      caissierId: caissierId ?? this.caissierId,
      creeLe: creeLe ?? this.creeLe,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (boutiqueId.present) {
      map['boutique_id'] = Variable<String>(boutiqueId.value);
    }
    if (total.present) {
      map['total'] = Variable<double>(total.value);
    }
    if (remise.present) {
      map['remise'] = Variable<double>(remise.value);
    }
    if (moyenPaiement.present) {
      map['moyen_paiement'] = Variable<String>(moyenPaiement.value);
    }
    if (caissierId.present) {
      map['caissier_id'] = Variable<String>(caissierId.value);
    }
    if (creeLe.present) {
      map['cree_le'] = Variable<DateTime>(creeLe.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VentesCompanion(')
          ..write('id: $id, ')
          ..write('boutiqueId: $boutiqueId, ')
          ..write('total: $total, ')
          ..write('remise: $remise, ')
          ..write('moyenPaiement: $moyenPaiement, ')
          ..write('caissierId: $caissierId, ')
          ..write('creeLe: $creeLe, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LignesPanierTable extends LignesPanier
    with TableInfo<$LignesPanierTable, LignesPanierData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LignesPanierTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _venteIdMeta =
      const VerificationMeta('venteId');
  @override
  late final GeneratedColumn<String> venteId = GeneratedColumn<String>(
      'vente_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _produitIdMeta =
      const VerificationMeta('produitId');
  @override
  late final GeneratedColumn<String> produitId = GeneratedColumn<String>(
      'produit_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _quantiteMeta =
      const VerificationMeta('quantite');
  @override
  late final GeneratedColumn<int> quantite = GeneratedColumn<int>(
      'quantite', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _prixUnitaireMeta =
      const VerificationMeta('prixUnitaire');
  @override
  late final GeneratedColumn<double> prixUnitaire = GeneratedColumn<double>(
      'prix_unitaire', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, venteId, produitId, quantite, prixUnitaire];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lignes_panier';
  @override
  VerificationContext validateIntegrity(Insertable<LignesPanierData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vente_id')) {
      context.handle(_venteIdMeta,
          venteId.isAcceptableOrUnknown(data['vente_id']!, _venteIdMeta));
    } else if (isInserting) {
      context.missing(_venteIdMeta);
    }
    if (data.containsKey('produit_id')) {
      context.handle(_produitIdMeta,
          produitId.isAcceptableOrUnknown(data['produit_id']!, _produitIdMeta));
    } else if (isInserting) {
      context.missing(_produitIdMeta);
    }
    if (data.containsKey('quantite')) {
      context.handle(_quantiteMeta,
          quantite.isAcceptableOrUnknown(data['quantite']!, _quantiteMeta));
    } else if (isInserting) {
      context.missing(_quantiteMeta);
    }
    if (data.containsKey('prix_unitaire')) {
      context.handle(
          _prixUnitaireMeta,
          prixUnitaire.isAcceptableOrUnknown(
              data['prix_unitaire']!, _prixUnitaireMeta));
    } else if (isInserting) {
      context.missing(_prixUnitaireMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LignesPanierData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LignesPanierData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      venteId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vente_id'])!,
      produitId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}produit_id'])!,
      quantite: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}quantite'])!,
      prixUnitaire: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}prix_unitaire'])!,
    );
  }

  @override
  $LignesPanierTable createAlias(String alias) {
    return $LignesPanierTable(attachedDatabase, alias);
  }
}

class LignesPanierData extends DataClass
    implements Insertable<LignesPanierData> {
  final int id;
  final String venteId;
  final String produitId;
  final int quantite;
  final double prixUnitaire;
  const LignesPanierData(
      {required this.id,
      required this.venteId,
      required this.produitId,
      required this.quantite,
      required this.prixUnitaire});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['vente_id'] = Variable<String>(venteId);
    map['produit_id'] = Variable<String>(produitId);
    map['quantite'] = Variable<int>(quantite);
    map['prix_unitaire'] = Variable<double>(prixUnitaire);
    return map;
  }

  LignesPanierCompanion toCompanion(bool nullToAbsent) {
    return LignesPanierCompanion(
      id: Value(id),
      venteId: Value(venteId),
      produitId: Value(produitId),
      quantite: Value(quantite),
      prixUnitaire: Value(prixUnitaire),
    );
  }

  factory LignesPanierData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LignesPanierData(
      id: serializer.fromJson<int>(json['id']),
      venteId: serializer.fromJson<String>(json['venteId']),
      produitId: serializer.fromJson<String>(json['produitId']),
      quantite: serializer.fromJson<int>(json['quantite']),
      prixUnitaire: serializer.fromJson<double>(json['prixUnitaire']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'venteId': serializer.toJson<String>(venteId),
      'produitId': serializer.toJson<String>(produitId),
      'quantite': serializer.toJson<int>(quantite),
      'prixUnitaire': serializer.toJson<double>(prixUnitaire),
    };
  }

  LignesPanierData copyWith(
          {int? id,
          String? venteId,
          String? produitId,
          int? quantite,
          double? prixUnitaire}) =>
      LignesPanierData(
        id: id ?? this.id,
        venteId: venteId ?? this.venteId,
        produitId: produitId ?? this.produitId,
        quantite: quantite ?? this.quantite,
        prixUnitaire: prixUnitaire ?? this.prixUnitaire,
      );
  LignesPanierData copyWithCompanion(LignesPanierCompanion data) {
    return LignesPanierData(
      id: data.id.present ? data.id.value : this.id,
      venteId: data.venteId.present ? data.venteId.value : this.venteId,
      produitId: data.produitId.present ? data.produitId.value : this.produitId,
      quantite: data.quantite.present ? data.quantite.value : this.quantite,
      prixUnitaire: data.prixUnitaire.present
          ? data.prixUnitaire.value
          : this.prixUnitaire,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LignesPanierData(')
          ..write('id: $id, ')
          ..write('venteId: $venteId, ')
          ..write('produitId: $produitId, ')
          ..write('quantite: $quantite, ')
          ..write('prixUnitaire: $prixUnitaire')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, venteId, produitId, quantite, prixUnitaire);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LignesPanierData &&
          other.id == this.id &&
          other.venteId == this.venteId &&
          other.produitId == this.produitId &&
          other.quantite == this.quantite &&
          other.prixUnitaire == this.prixUnitaire);
}

class LignesPanierCompanion extends UpdateCompanion<LignesPanierData> {
  final Value<int> id;
  final Value<String> venteId;
  final Value<String> produitId;
  final Value<int> quantite;
  final Value<double> prixUnitaire;
  const LignesPanierCompanion({
    this.id = const Value.absent(),
    this.venteId = const Value.absent(),
    this.produitId = const Value.absent(),
    this.quantite = const Value.absent(),
    this.prixUnitaire = const Value.absent(),
  });
  LignesPanierCompanion.insert({
    this.id = const Value.absent(),
    required String venteId,
    required String produitId,
    required int quantite,
    required double prixUnitaire,
  })  : venteId = Value(venteId),
        produitId = Value(produitId),
        quantite = Value(quantite),
        prixUnitaire = Value(prixUnitaire);
  static Insertable<LignesPanierData> custom({
    Expression<int>? id,
    Expression<String>? venteId,
    Expression<String>? produitId,
    Expression<int>? quantite,
    Expression<double>? prixUnitaire,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (venteId != null) 'vente_id': venteId,
      if (produitId != null) 'produit_id': produitId,
      if (quantite != null) 'quantite': quantite,
      if (prixUnitaire != null) 'prix_unitaire': prixUnitaire,
    });
  }

  LignesPanierCompanion copyWith(
      {Value<int>? id,
      Value<String>? venteId,
      Value<String>? produitId,
      Value<int>? quantite,
      Value<double>? prixUnitaire}) {
    return LignesPanierCompanion(
      id: id ?? this.id,
      venteId: venteId ?? this.venteId,
      produitId: produitId ?? this.produitId,
      quantite: quantite ?? this.quantite,
      prixUnitaire: prixUnitaire ?? this.prixUnitaire,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (venteId.present) {
      map['vente_id'] = Variable<String>(venteId.value);
    }
    if (produitId.present) {
      map['produit_id'] = Variable<String>(produitId.value);
    }
    if (quantite.present) {
      map['quantite'] = Variable<int>(quantite.value);
    }
    if (prixUnitaire.present) {
      map['prix_unitaire'] = Variable<double>(prixUnitaire.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LignesPanierCompanion(')
          ..write('id: $id, ')
          ..write('venteId: $venteId, ')
          ..write('produitId: $produitId, ')
          ..write('quantite: $quantite, ')
          ..write('prixUnitaire: $prixUnitaire')
          ..write(')'))
        .toString();
  }
}

class $SyncEnAttenteTable extends SyncEnAttente
    with TableInfo<$SyncEnAttenteTable, SyncEnAttenteData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncEnAttenteTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _venteIdMeta =
      const VerificationMeta('venteId');
  @override
  late final GeneratedColumn<String> venteId = GeneratedColumn<String>(
      'vente_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _fileLeMeta = const VerificationMeta('fileLe');
  @override
  late final GeneratedColumn<DateTime> fileLe = GeneratedColumn<DateTime>(
      'file_le', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _tentativesMeta =
      const VerificationMeta('tentatives');
  @override
  late final GeneratedColumn<int> tentatives = GeneratedColumn<int>(
      'tentatives', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _derniereErreurMeta =
      const VerificationMeta('derniereErreur');
  @override
  late final GeneratedColumn<String> derniereErreur = GeneratedColumn<String>(
      'derniere_erreur', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, venteId, fileLe, tentatives, derniereErreur];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_en_attente';
  @override
  VerificationContext validateIntegrity(Insertable<SyncEnAttenteData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('vente_id')) {
      context.handle(_venteIdMeta,
          venteId.isAcceptableOrUnknown(data['vente_id']!, _venteIdMeta));
    } else if (isInserting) {
      context.missing(_venteIdMeta);
    }
    if (data.containsKey('file_le')) {
      context.handle(_fileLeMeta,
          fileLe.isAcceptableOrUnknown(data['file_le']!, _fileLeMeta));
    }
    if (data.containsKey('tentatives')) {
      context.handle(
          _tentativesMeta,
          tentatives.isAcceptableOrUnknown(
              data['tentatives']!, _tentativesMeta));
    }
    if (data.containsKey('derniere_erreur')) {
      context.handle(
          _derniereErreurMeta,
          derniereErreur.isAcceptableOrUnknown(
              data['derniere_erreur']!, _derniereErreurMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncEnAttenteData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncEnAttenteData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      venteId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}vente_id'])!,
      fileLe: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}file_le'])!,
      tentatives: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}tentatives'])!,
      derniereErreur: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}derniere_erreur']),
    );
  }

  @override
  $SyncEnAttenteTable createAlias(String alias) {
    return $SyncEnAttenteTable(attachedDatabase, alias);
  }
}

class SyncEnAttenteData extends DataClass
    implements Insertable<SyncEnAttenteData> {
  final int id;
  final String venteId;
  final DateTime fileLe;
  final int tentatives;
  final String? derniereErreur;
  const SyncEnAttenteData(
      {required this.id,
      required this.venteId,
      required this.fileLe,
      required this.tentatives,
      this.derniereErreur});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['vente_id'] = Variable<String>(venteId);
    map['file_le'] = Variable<DateTime>(fileLe);
    map['tentatives'] = Variable<int>(tentatives);
    if (!nullToAbsent || derniereErreur != null) {
      map['derniere_erreur'] = Variable<String>(derniereErreur);
    }
    return map;
  }

  SyncEnAttenteCompanion toCompanion(bool nullToAbsent) {
    return SyncEnAttenteCompanion(
      id: Value(id),
      venteId: Value(venteId),
      fileLe: Value(fileLe),
      tentatives: Value(tentatives),
      derniereErreur: derniereErreur == null && nullToAbsent
          ? const Value.absent()
          : Value(derniereErreur),
    );
  }

  factory SyncEnAttenteData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncEnAttenteData(
      id: serializer.fromJson<int>(json['id']),
      venteId: serializer.fromJson<String>(json['venteId']),
      fileLe: serializer.fromJson<DateTime>(json['fileLe']),
      tentatives: serializer.fromJson<int>(json['tentatives']),
      derniereErreur: serializer.fromJson<String?>(json['derniereErreur']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'venteId': serializer.toJson<String>(venteId),
      'fileLe': serializer.toJson<DateTime>(fileLe),
      'tentatives': serializer.toJson<int>(tentatives),
      'derniereErreur': serializer.toJson<String?>(derniereErreur),
    };
  }

  SyncEnAttenteData copyWith(
          {int? id,
          String? venteId,
          DateTime? fileLe,
          int? tentatives,
          Value<String?> derniereErreur = const Value.absent()}) =>
      SyncEnAttenteData(
        id: id ?? this.id,
        venteId: venteId ?? this.venteId,
        fileLe: fileLe ?? this.fileLe,
        tentatives: tentatives ?? this.tentatives,
        derniereErreur:
            derniereErreur.present ? derniereErreur.value : this.derniereErreur,
      );
  SyncEnAttenteData copyWithCompanion(SyncEnAttenteCompanion data) {
    return SyncEnAttenteData(
      id: data.id.present ? data.id.value : this.id,
      venteId: data.venteId.present ? data.venteId.value : this.venteId,
      fileLe: data.fileLe.present ? data.fileLe.value : this.fileLe,
      tentatives:
          data.tentatives.present ? data.tentatives.value : this.tentatives,
      derniereErreur: data.derniereErreur.present
          ? data.derniereErreur.value
          : this.derniereErreur,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncEnAttenteData(')
          ..write('id: $id, ')
          ..write('venteId: $venteId, ')
          ..write('fileLe: $fileLe, ')
          ..write('tentatives: $tentatives, ')
          ..write('derniereErreur: $derniereErreur')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, venteId, fileLe, tentatives, derniereErreur);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncEnAttenteData &&
          other.id == this.id &&
          other.venteId == this.venteId &&
          other.fileLe == this.fileLe &&
          other.tentatives == this.tentatives &&
          other.derniereErreur == this.derniereErreur);
}

class SyncEnAttenteCompanion extends UpdateCompanion<SyncEnAttenteData> {
  final Value<int> id;
  final Value<String> venteId;
  final Value<DateTime> fileLe;
  final Value<int> tentatives;
  final Value<String?> derniereErreur;
  const SyncEnAttenteCompanion({
    this.id = const Value.absent(),
    this.venteId = const Value.absent(),
    this.fileLe = const Value.absent(),
    this.tentatives = const Value.absent(),
    this.derniereErreur = const Value.absent(),
  });
  SyncEnAttenteCompanion.insert({
    this.id = const Value.absent(),
    required String venteId,
    this.fileLe = const Value.absent(),
    this.tentatives = const Value.absent(),
    this.derniereErreur = const Value.absent(),
  }) : venteId = Value(venteId);
  static Insertable<SyncEnAttenteData> custom({
    Expression<int>? id,
    Expression<String>? venteId,
    Expression<DateTime>? fileLe,
    Expression<int>? tentatives,
    Expression<String>? derniereErreur,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (venteId != null) 'vente_id': venteId,
      if (fileLe != null) 'file_le': fileLe,
      if (tentatives != null) 'tentatives': tentatives,
      if (derniereErreur != null) 'derniere_erreur': derniereErreur,
    });
  }

  SyncEnAttenteCompanion copyWith(
      {Value<int>? id,
      Value<String>? venteId,
      Value<DateTime>? fileLe,
      Value<int>? tentatives,
      Value<String?>? derniereErreur}) {
    return SyncEnAttenteCompanion(
      id: id ?? this.id,
      venteId: venteId ?? this.venteId,
      fileLe: fileLe ?? this.fileLe,
      tentatives: tentatives ?? this.tentatives,
      derniereErreur: derniereErreur ?? this.derniereErreur,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (venteId.present) {
      map['vente_id'] = Variable<String>(venteId.value);
    }
    if (fileLe.present) {
      map['file_le'] = Variable<DateTime>(fileLe.value);
    }
    if (tentatives.present) {
      map['tentatives'] = Variable<int>(tentatives.value);
    }
    if (derniereErreur.present) {
      map['derniere_erreur'] = Variable<String>(derniereErreur.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncEnAttenteCompanion(')
          ..write('id: $id, ')
          ..write('venteId: $venteId, ')
          ..write('fileLe: $fileLe, ')
          ..write('tentatives: $tentatives, ')
          ..write('derniereErreur: $derniereErreur')
          ..write(')'))
        .toString();
  }
}

class $UtilisateursTable extends Utilisateurs
    with TableInfo<$UtilisateursTable, Utilisateur> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UtilisateursTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _motDePasseHashMeta =
      const VerificationMeta('motDePasseHash');
  @override
  late final GeneratedColumn<String> motDePasseHash = GeneratedColumn<String>(
      'mot_de_passe_hash', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _selMeta = const VerificationMeta('sel');
  @override
  late final GeneratedColumn<String> sel = GeneratedColumn<String>(
      'sel', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
      'role', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
      'nom', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _initialesMeta =
      const VerificationMeta('initiales');
  @override
  late final GeneratedColumn<String> initiales = GeneratedColumn<String>(
      'initiales', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _posteMeta = const VerificationMeta('poste');
  @override
  late final GeneratedColumn<String> poste = GeneratedColumn<String>(
      'poste', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _telephoneMeta =
      const VerificationMeta('telephone');
  @override
  late final GeneratedColumn<String> telephone = GeneratedColumn<String>(
      'telephone', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _salaireBaseMeta =
      const VerificationMeta('salaireBase');
  @override
  late final GeneratedColumn<double> salaireBase = GeneratedColumn<double>(
      'salaire_base', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _performanceMoisMeta =
      const VerificationMeta('performanceMois');
  @override
  late final GeneratedColumn<double> performanceMois = GeneratedColumn<double>(
      'performance_mois', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<int> points = GeneratedColumn<int>(
      'points', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _badgesMeta = const VerificationMeta('badges');
  @override
  late final GeneratedColumn<String> badges = GeneratedColumn<String>(
      'badges', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _actifMeta = const VerificationMeta('actif');
  @override
  late final GeneratedColumn<bool> actif = GeneratedColumn<bool>(
      'actif', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("actif" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _creeLeMeta = const VerificationMeta('creeLe');
  @override
  late final GeneratedColumn<DateTime> creeLe = GeneratedColumn<DateTime>(
      'cree_le', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
      'dirty', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("dirty" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        email,
        motDePasseHash,
        sel,
        role,
        nom,
        initiales,
        poste,
        telephone,
        salaireBase,
        performanceMois,
        points,
        badges,
        actif,
        creeLe,
        updatedAt,
        dirty
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'utilisateurs';
  @override
  VerificationContext validateIntegrity(Insertable<Utilisateur> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('mot_de_passe_hash')) {
      context.handle(
          _motDePasseHashMeta,
          motDePasseHash.isAcceptableOrUnknown(
              data['mot_de_passe_hash']!, _motDePasseHashMeta));
    } else if (isInserting) {
      context.missing(_motDePasseHashMeta);
    }
    if (data.containsKey('sel')) {
      context.handle(
          _selMeta, sel.isAcceptableOrUnknown(data['sel']!, _selMeta));
    } else if (isInserting) {
      context.missing(_selMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
          _roleMeta, role.isAcceptableOrUnknown(data['role']!, _roleMeta));
    } else if (isInserting) {
      context.missing(_roleMeta);
    }
    if (data.containsKey('nom')) {
      context.handle(
          _nomMeta, nom.isAcceptableOrUnknown(data['nom']!, _nomMeta));
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('initiales')) {
      context.handle(_initialesMeta,
          initiales.isAcceptableOrUnknown(data['initiales']!, _initialesMeta));
    }
    if (data.containsKey('poste')) {
      context.handle(
          _posteMeta, poste.isAcceptableOrUnknown(data['poste']!, _posteMeta));
    }
    if (data.containsKey('telephone')) {
      context.handle(_telephoneMeta,
          telephone.isAcceptableOrUnknown(data['telephone']!, _telephoneMeta));
    }
    if (data.containsKey('salaire_base')) {
      context.handle(
          _salaireBaseMeta,
          salaireBase.isAcceptableOrUnknown(
              data['salaire_base']!, _salaireBaseMeta));
    }
    if (data.containsKey('performance_mois')) {
      context.handle(
          _performanceMoisMeta,
          performanceMois.isAcceptableOrUnknown(
              data['performance_mois']!, _performanceMoisMeta));
    }
    if (data.containsKey('points')) {
      context.handle(_pointsMeta,
          points.isAcceptableOrUnknown(data['points']!, _pointsMeta));
    }
    if (data.containsKey('badges')) {
      context.handle(_badgesMeta,
          badges.isAcceptableOrUnknown(data['badges']!, _badgesMeta));
    }
    if (data.containsKey('actif')) {
      context.handle(
          _actifMeta, actif.isAcceptableOrUnknown(data['actif']!, _actifMeta));
    }
    if (data.containsKey('cree_le')) {
      context.handle(_creeLeMeta,
          creeLe.isAcceptableOrUnknown(data['cree_le']!, _creeLeMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('dirty')) {
      context.handle(
          _dirtyMeta, dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {email},
      ];
  @override
  Utilisateur map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Utilisateur(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email'])!,
      motDePasseHash: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}mot_de_passe_hash'])!,
      sel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sel'])!,
      role: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}role'])!,
      nom: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nom'])!,
      initiales: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}initiales'])!,
      poste: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}poste'])!,
      telephone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}telephone'])!,
      salaireBase: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}salaire_base'])!,
      performanceMois: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}performance_mois'])!,
      points: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}points'])!,
      badges: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}badges'])!,
      actif: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}actif'])!,
      creeLe: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}cree_le'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      dirty: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}dirty'])!,
    );
  }

  @override
  $UtilisateursTable createAlias(String alias) {
    return $UtilisateursTable(attachedDatabase, alias);
  }
}

class Utilisateur extends DataClass implements Insertable<Utilisateur> {
  final String id;
  final String email;
  final String motDePasseHash;
  final String sel;
  final String role;
  final String nom;
  final String initiales;
  final String poste;
  final String telephone;
  final double salaireBase;
  final double performanceMois;
  final int points;
  final String badges;
  final bool actif;
  final DateTime creeLe;
  final DateTime updatedAt;
  final bool dirty;
  const Utilisateur(
      {required this.id,
      required this.email,
      required this.motDePasseHash,
      required this.sel,
      required this.role,
      required this.nom,
      required this.initiales,
      required this.poste,
      required this.telephone,
      required this.salaireBase,
      required this.performanceMois,
      required this.points,
      required this.badges,
      required this.actif,
      required this.creeLe,
      required this.updatedAt,
      required this.dirty});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['email'] = Variable<String>(email);
    map['mot_de_passe_hash'] = Variable<String>(motDePasseHash);
    map['sel'] = Variable<String>(sel);
    map['role'] = Variable<String>(role);
    map['nom'] = Variable<String>(nom);
    map['initiales'] = Variable<String>(initiales);
    map['poste'] = Variable<String>(poste);
    map['telephone'] = Variable<String>(telephone);
    map['salaire_base'] = Variable<double>(salaireBase);
    map['performance_mois'] = Variable<double>(performanceMois);
    map['points'] = Variable<int>(points);
    map['badges'] = Variable<String>(badges);
    map['actif'] = Variable<bool>(actif);
    map['cree_le'] = Variable<DateTime>(creeLe);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['dirty'] = Variable<bool>(dirty);
    return map;
  }

  UtilisateursCompanion toCompanion(bool nullToAbsent) {
    return UtilisateursCompanion(
      id: Value(id),
      email: Value(email),
      motDePasseHash: Value(motDePasseHash),
      sel: Value(sel),
      role: Value(role),
      nom: Value(nom),
      initiales: Value(initiales),
      poste: Value(poste),
      telephone: Value(telephone),
      salaireBase: Value(salaireBase),
      performanceMois: Value(performanceMois),
      points: Value(points),
      badges: Value(badges),
      actif: Value(actif),
      creeLe: Value(creeLe),
      updatedAt: Value(updatedAt),
      dirty: Value(dirty),
    );
  }

  factory Utilisateur.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Utilisateur(
      id: serializer.fromJson<String>(json['id']),
      email: serializer.fromJson<String>(json['email']),
      motDePasseHash: serializer.fromJson<String>(json['motDePasseHash']),
      sel: serializer.fromJson<String>(json['sel']),
      role: serializer.fromJson<String>(json['role']),
      nom: serializer.fromJson<String>(json['nom']),
      initiales: serializer.fromJson<String>(json['initiales']),
      poste: serializer.fromJson<String>(json['poste']),
      telephone: serializer.fromJson<String>(json['telephone']),
      salaireBase: serializer.fromJson<double>(json['salaireBase']),
      performanceMois: serializer.fromJson<double>(json['performanceMois']),
      points: serializer.fromJson<int>(json['points']),
      badges: serializer.fromJson<String>(json['badges']),
      actif: serializer.fromJson<bool>(json['actif']),
      creeLe: serializer.fromJson<DateTime>(json['creeLe']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'email': serializer.toJson<String>(email),
      'motDePasseHash': serializer.toJson<String>(motDePasseHash),
      'sel': serializer.toJson<String>(sel),
      'role': serializer.toJson<String>(role),
      'nom': serializer.toJson<String>(nom),
      'initiales': serializer.toJson<String>(initiales),
      'poste': serializer.toJson<String>(poste),
      'telephone': serializer.toJson<String>(telephone),
      'salaireBase': serializer.toJson<double>(salaireBase),
      'performanceMois': serializer.toJson<double>(performanceMois),
      'points': serializer.toJson<int>(points),
      'badges': serializer.toJson<String>(badges),
      'actif': serializer.toJson<bool>(actif),
      'creeLe': serializer.toJson<DateTime>(creeLe),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'dirty': serializer.toJson<bool>(dirty),
    };
  }

  Utilisateur copyWith(
          {String? id,
          String? email,
          String? motDePasseHash,
          String? sel,
          String? role,
          String? nom,
          String? initiales,
          String? poste,
          String? telephone,
          double? salaireBase,
          double? performanceMois,
          int? points,
          String? badges,
          bool? actif,
          DateTime? creeLe,
          DateTime? updatedAt,
          bool? dirty}) =>
      Utilisateur(
        id: id ?? this.id,
        email: email ?? this.email,
        motDePasseHash: motDePasseHash ?? this.motDePasseHash,
        sel: sel ?? this.sel,
        role: role ?? this.role,
        nom: nom ?? this.nom,
        initiales: initiales ?? this.initiales,
        poste: poste ?? this.poste,
        telephone: telephone ?? this.telephone,
        salaireBase: salaireBase ?? this.salaireBase,
        performanceMois: performanceMois ?? this.performanceMois,
        points: points ?? this.points,
        badges: badges ?? this.badges,
        actif: actif ?? this.actif,
        creeLe: creeLe ?? this.creeLe,
        updatedAt: updatedAt ?? this.updatedAt,
        dirty: dirty ?? this.dirty,
      );
  Utilisateur copyWithCompanion(UtilisateursCompanion data) {
    return Utilisateur(
      id: data.id.present ? data.id.value : this.id,
      email: data.email.present ? data.email.value : this.email,
      motDePasseHash: data.motDePasseHash.present
          ? data.motDePasseHash.value
          : this.motDePasseHash,
      sel: data.sel.present ? data.sel.value : this.sel,
      role: data.role.present ? data.role.value : this.role,
      nom: data.nom.present ? data.nom.value : this.nom,
      initiales: data.initiales.present ? data.initiales.value : this.initiales,
      poste: data.poste.present ? data.poste.value : this.poste,
      telephone: data.telephone.present ? data.telephone.value : this.telephone,
      salaireBase:
          data.salaireBase.present ? data.salaireBase.value : this.salaireBase,
      performanceMois: data.performanceMois.present
          ? data.performanceMois.value
          : this.performanceMois,
      points: data.points.present ? data.points.value : this.points,
      badges: data.badges.present ? data.badges.value : this.badges,
      actif: data.actif.present ? data.actif.value : this.actif,
      creeLe: data.creeLe.present ? data.creeLe.value : this.creeLe,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Utilisateur(')
          ..write('id: $id, ')
          ..write('email: $email, ')
          ..write('motDePasseHash: $motDePasseHash, ')
          ..write('sel: $sel, ')
          ..write('role: $role, ')
          ..write('nom: $nom, ')
          ..write('initiales: $initiales, ')
          ..write('poste: $poste, ')
          ..write('telephone: $telephone, ')
          ..write('salaireBase: $salaireBase, ')
          ..write('performanceMois: $performanceMois, ')
          ..write('points: $points, ')
          ..write('badges: $badges, ')
          ..write('actif: $actif, ')
          ..write('creeLe: $creeLe, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      email,
      motDePasseHash,
      sel,
      role,
      nom,
      initiales,
      poste,
      telephone,
      salaireBase,
      performanceMois,
      points,
      badges,
      actif,
      creeLe,
      updatedAt,
      dirty);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Utilisateur &&
          other.id == this.id &&
          other.email == this.email &&
          other.motDePasseHash == this.motDePasseHash &&
          other.sel == this.sel &&
          other.role == this.role &&
          other.nom == this.nom &&
          other.initiales == this.initiales &&
          other.poste == this.poste &&
          other.telephone == this.telephone &&
          other.salaireBase == this.salaireBase &&
          other.performanceMois == this.performanceMois &&
          other.points == this.points &&
          other.badges == this.badges &&
          other.actif == this.actif &&
          other.creeLe == this.creeLe &&
          other.updatedAt == this.updatedAt &&
          other.dirty == this.dirty);
}

class UtilisateursCompanion extends UpdateCompanion<Utilisateur> {
  final Value<String> id;
  final Value<String> email;
  final Value<String> motDePasseHash;
  final Value<String> sel;
  final Value<String> role;
  final Value<String> nom;
  final Value<String> initiales;
  final Value<String> poste;
  final Value<String> telephone;
  final Value<double> salaireBase;
  final Value<double> performanceMois;
  final Value<int> points;
  final Value<String> badges;
  final Value<bool> actif;
  final Value<DateTime> creeLe;
  final Value<DateTime> updatedAt;
  final Value<bool> dirty;
  final Value<int> rowid;
  const UtilisateursCompanion({
    this.id = const Value.absent(),
    this.email = const Value.absent(),
    this.motDePasseHash = const Value.absent(),
    this.sel = const Value.absent(),
    this.role = const Value.absent(),
    this.nom = const Value.absent(),
    this.initiales = const Value.absent(),
    this.poste = const Value.absent(),
    this.telephone = const Value.absent(),
    this.salaireBase = const Value.absent(),
    this.performanceMois = const Value.absent(),
    this.points = const Value.absent(),
    this.badges = const Value.absent(),
    this.actif = const Value.absent(),
    this.creeLe = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UtilisateursCompanion.insert({
    required String id,
    required String email,
    required String motDePasseHash,
    required String sel,
    required String role,
    required String nom,
    this.initiales = const Value.absent(),
    this.poste = const Value.absent(),
    this.telephone = const Value.absent(),
    this.salaireBase = const Value.absent(),
    this.performanceMois = const Value.absent(),
    this.points = const Value.absent(),
    this.badges = const Value.absent(),
    this.actif = const Value.absent(),
    this.creeLe = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        email = Value(email),
        motDePasseHash = Value(motDePasseHash),
        sel = Value(sel),
        role = Value(role),
        nom = Value(nom);
  static Insertable<Utilisateur> custom({
    Expression<String>? id,
    Expression<String>? email,
    Expression<String>? motDePasseHash,
    Expression<String>? sel,
    Expression<String>? role,
    Expression<String>? nom,
    Expression<String>? initiales,
    Expression<String>? poste,
    Expression<String>? telephone,
    Expression<double>? salaireBase,
    Expression<double>? performanceMois,
    Expression<int>? points,
    Expression<String>? badges,
    Expression<bool>? actif,
    Expression<DateTime>? creeLe,
    Expression<DateTime>? updatedAt,
    Expression<bool>? dirty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (email != null) 'email': email,
      if (motDePasseHash != null) 'mot_de_passe_hash': motDePasseHash,
      if (sel != null) 'sel': sel,
      if (role != null) 'role': role,
      if (nom != null) 'nom': nom,
      if (initiales != null) 'initiales': initiales,
      if (poste != null) 'poste': poste,
      if (telephone != null) 'telephone': telephone,
      if (salaireBase != null) 'salaire_base': salaireBase,
      if (performanceMois != null) 'performance_mois': performanceMois,
      if (points != null) 'points': points,
      if (badges != null) 'badges': badges,
      if (actif != null) 'actif': actif,
      if (creeLe != null) 'cree_le': creeLe,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (dirty != null) 'dirty': dirty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UtilisateursCompanion copyWith(
      {Value<String>? id,
      Value<String>? email,
      Value<String>? motDePasseHash,
      Value<String>? sel,
      Value<String>? role,
      Value<String>? nom,
      Value<String>? initiales,
      Value<String>? poste,
      Value<String>? telephone,
      Value<double>? salaireBase,
      Value<double>? performanceMois,
      Value<int>? points,
      Value<String>? badges,
      Value<bool>? actif,
      Value<DateTime>? creeLe,
      Value<DateTime>? updatedAt,
      Value<bool>? dirty,
      Value<int>? rowid}) {
    return UtilisateursCompanion(
      id: id ?? this.id,
      email: email ?? this.email,
      motDePasseHash: motDePasseHash ?? this.motDePasseHash,
      sel: sel ?? this.sel,
      role: role ?? this.role,
      nom: nom ?? this.nom,
      initiales: initiales ?? this.initiales,
      poste: poste ?? this.poste,
      telephone: telephone ?? this.telephone,
      salaireBase: salaireBase ?? this.salaireBase,
      performanceMois: performanceMois ?? this.performanceMois,
      points: points ?? this.points,
      badges: badges ?? this.badges,
      actif: actif ?? this.actif,
      creeLe: creeLe ?? this.creeLe,
      updatedAt: updatedAt ?? this.updatedAt,
      dirty: dirty ?? this.dirty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (motDePasseHash.present) {
      map['mot_de_passe_hash'] = Variable<String>(motDePasseHash.value);
    }
    if (sel.present) {
      map['sel'] = Variable<String>(sel.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (initiales.present) {
      map['initiales'] = Variable<String>(initiales.value);
    }
    if (poste.present) {
      map['poste'] = Variable<String>(poste.value);
    }
    if (telephone.present) {
      map['telephone'] = Variable<String>(telephone.value);
    }
    if (salaireBase.present) {
      map['salaire_base'] = Variable<double>(salaireBase.value);
    }
    if (performanceMois.present) {
      map['performance_mois'] = Variable<double>(performanceMois.value);
    }
    if (points.present) {
      map['points'] = Variable<int>(points.value);
    }
    if (badges.present) {
      map['badges'] = Variable<String>(badges.value);
    }
    if (actif.present) {
      map['actif'] = Variable<bool>(actif.value);
    }
    if (creeLe.present) {
      map['cree_le'] = Variable<DateTime>(creeLe.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UtilisateursCompanion(')
          ..write('id: $id, ')
          ..write('email: $email, ')
          ..write('motDePasseHash: $motDePasseHash, ')
          ..write('sel: $sel, ')
          ..write('role: $role, ')
          ..write('nom: $nom, ')
          ..write('initiales: $initiales, ')
          ..write('poste: $poste, ')
          ..write('telephone: $telephone, ')
          ..write('salaireBase: $salaireBase, ')
          ..write('performanceMois: $performanceMois, ')
          ..write('points: $points, ')
          ..write('badges: $badges, ')
          ..write('actif: $actif, ')
          ..write('creeLe: $creeLe, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BoutiquesTable extends Boutiques
    with TableInfo<$BoutiquesTable, Boutique> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BoutiquesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
      'nom', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _villeMeta = const VerificationMeta('ville');
  @override
  late final GeneratedColumn<String> ville = GeneratedColumn<String>(
      'ville', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _regionMeta = const VerificationMeta('region');
  @override
  late final GeneratedColumn<String> region = GeneratedColumn<String>(
      'region', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _caMoisMeta = const VerificationMeta('caMois');
  @override
  late final GeneratedColumn<double> caMois = GeneratedColumn<double>(
      'ca_mois', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _statutMeta = const VerificationMeta('statut');
  @override
  late final GeneratedColumn<String> statut = GeneratedColumn<String>(
      'statut', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('open'));
  static const VerificationMeta _stockRatioMeta =
      const VerificationMeta('stockRatio');
  @override
  late final GeneratedColumn<int> stockRatio = GeneratedColumn<int>(
      'stock_ratio', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(100));
  static const VerificationMeta _mapXMeta = const VerificationMeta('mapX');
  @override
  late final GeneratedColumn<double> mapX = GeneratedColumn<double>(
      'map_x', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(50));
  static const VerificationMeta _mapYMeta = const VerificationMeta('mapY');
  @override
  late final GeneratedColumn<double> mapY = GeneratedColumn<double>(
      'map_y', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(100));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
      'dirty', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("dirty" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        nom,
        ville,
        region,
        caMois,
        statut,
        stockRatio,
        mapX,
        mapY,
        updatedAt,
        dirty
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'boutiques';
  @override
  VerificationContext validateIntegrity(Insertable<Boutique> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nom')) {
      context.handle(
          _nomMeta, nom.isAcceptableOrUnknown(data['nom']!, _nomMeta));
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('ville')) {
      context.handle(
          _villeMeta, ville.isAcceptableOrUnknown(data['ville']!, _villeMeta));
    } else if (isInserting) {
      context.missing(_villeMeta);
    }
    if (data.containsKey('region')) {
      context.handle(_regionMeta,
          region.isAcceptableOrUnknown(data['region']!, _regionMeta));
    } else if (isInserting) {
      context.missing(_regionMeta);
    }
    if (data.containsKey('ca_mois')) {
      context.handle(_caMoisMeta,
          caMois.isAcceptableOrUnknown(data['ca_mois']!, _caMoisMeta));
    }
    if (data.containsKey('statut')) {
      context.handle(_statutMeta,
          statut.isAcceptableOrUnknown(data['statut']!, _statutMeta));
    }
    if (data.containsKey('stock_ratio')) {
      context.handle(
          _stockRatioMeta,
          stockRatio.isAcceptableOrUnknown(
              data['stock_ratio']!, _stockRatioMeta));
    }
    if (data.containsKey('map_x')) {
      context.handle(
          _mapXMeta, mapX.isAcceptableOrUnknown(data['map_x']!, _mapXMeta));
    }
    if (data.containsKey('map_y')) {
      context.handle(
          _mapYMeta, mapY.isAcceptableOrUnknown(data['map_y']!, _mapYMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('dirty')) {
      context.handle(
          _dirtyMeta, dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Boutique map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Boutique(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      nom: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nom'])!,
      ville: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ville'])!,
      region: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}region'])!,
      caMois: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}ca_mois'])!,
      statut: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}statut'])!,
      stockRatio: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}stock_ratio'])!,
      mapX: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}map_x'])!,
      mapY: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}map_y'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      dirty: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}dirty'])!,
    );
  }

  @override
  $BoutiquesTable createAlias(String alias) {
    return $BoutiquesTable(attachedDatabase, alias);
  }
}

class Boutique extends DataClass implements Insertable<Boutique> {
  final String id;
  final String nom;
  final String ville;
  final String region;
  final double caMois;
  final String statut;
  final int stockRatio;
  final double mapX;
  final double mapY;
  final DateTime updatedAt;
  final bool dirty;
  const Boutique(
      {required this.id,
      required this.nom,
      required this.ville,
      required this.region,
      required this.caMois,
      required this.statut,
      required this.stockRatio,
      required this.mapX,
      required this.mapY,
      required this.updatedAt,
      required this.dirty});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nom'] = Variable<String>(nom);
    map['ville'] = Variable<String>(ville);
    map['region'] = Variable<String>(region);
    map['ca_mois'] = Variable<double>(caMois);
    map['statut'] = Variable<String>(statut);
    map['stock_ratio'] = Variable<int>(stockRatio);
    map['map_x'] = Variable<double>(mapX);
    map['map_y'] = Variable<double>(mapY);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['dirty'] = Variable<bool>(dirty);
    return map;
  }

  BoutiquesCompanion toCompanion(bool nullToAbsent) {
    return BoutiquesCompanion(
      id: Value(id),
      nom: Value(nom),
      ville: Value(ville),
      region: Value(region),
      caMois: Value(caMois),
      statut: Value(statut),
      stockRatio: Value(stockRatio),
      mapX: Value(mapX),
      mapY: Value(mapY),
      updatedAt: Value(updatedAt),
      dirty: Value(dirty),
    );
  }

  factory Boutique.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Boutique(
      id: serializer.fromJson<String>(json['id']),
      nom: serializer.fromJson<String>(json['nom']),
      ville: serializer.fromJson<String>(json['ville']),
      region: serializer.fromJson<String>(json['region']),
      caMois: serializer.fromJson<double>(json['caMois']),
      statut: serializer.fromJson<String>(json['statut']),
      stockRatio: serializer.fromJson<int>(json['stockRatio']),
      mapX: serializer.fromJson<double>(json['mapX']),
      mapY: serializer.fromJson<double>(json['mapY']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nom': serializer.toJson<String>(nom),
      'ville': serializer.toJson<String>(ville),
      'region': serializer.toJson<String>(region),
      'caMois': serializer.toJson<double>(caMois),
      'statut': serializer.toJson<String>(statut),
      'stockRatio': serializer.toJson<int>(stockRatio),
      'mapX': serializer.toJson<double>(mapX),
      'mapY': serializer.toJson<double>(mapY),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'dirty': serializer.toJson<bool>(dirty),
    };
  }

  Boutique copyWith(
          {String? id,
          String? nom,
          String? ville,
          String? region,
          double? caMois,
          String? statut,
          int? stockRatio,
          double? mapX,
          double? mapY,
          DateTime? updatedAt,
          bool? dirty}) =>
      Boutique(
        id: id ?? this.id,
        nom: nom ?? this.nom,
        ville: ville ?? this.ville,
        region: region ?? this.region,
        caMois: caMois ?? this.caMois,
        statut: statut ?? this.statut,
        stockRatio: stockRatio ?? this.stockRatio,
        mapX: mapX ?? this.mapX,
        mapY: mapY ?? this.mapY,
        updatedAt: updatedAt ?? this.updatedAt,
        dirty: dirty ?? this.dirty,
      );
  Boutique copyWithCompanion(BoutiquesCompanion data) {
    return Boutique(
      id: data.id.present ? data.id.value : this.id,
      nom: data.nom.present ? data.nom.value : this.nom,
      ville: data.ville.present ? data.ville.value : this.ville,
      region: data.region.present ? data.region.value : this.region,
      caMois: data.caMois.present ? data.caMois.value : this.caMois,
      statut: data.statut.present ? data.statut.value : this.statut,
      stockRatio:
          data.stockRatio.present ? data.stockRatio.value : this.stockRatio,
      mapX: data.mapX.present ? data.mapX.value : this.mapX,
      mapY: data.mapY.present ? data.mapY.value : this.mapY,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Boutique(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('ville: $ville, ')
          ..write('region: $region, ')
          ..write('caMois: $caMois, ')
          ..write('statut: $statut, ')
          ..write('stockRatio: $stockRatio, ')
          ..write('mapX: $mapX, ')
          ..write('mapY: $mapY, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nom, ville, region, caMois, statut,
      stockRatio, mapX, mapY, updatedAt, dirty);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Boutique &&
          other.id == this.id &&
          other.nom == this.nom &&
          other.ville == this.ville &&
          other.region == this.region &&
          other.caMois == this.caMois &&
          other.statut == this.statut &&
          other.stockRatio == this.stockRatio &&
          other.mapX == this.mapX &&
          other.mapY == this.mapY &&
          other.updatedAt == this.updatedAt &&
          other.dirty == this.dirty);
}

class BoutiquesCompanion extends UpdateCompanion<Boutique> {
  final Value<String> id;
  final Value<String> nom;
  final Value<String> ville;
  final Value<String> region;
  final Value<double> caMois;
  final Value<String> statut;
  final Value<int> stockRatio;
  final Value<double> mapX;
  final Value<double> mapY;
  final Value<DateTime> updatedAt;
  final Value<bool> dirty;
  final Value<int> rowid;
  const BoutiquesCompanion({
    this.id = const Value.absent(),
    this.nom = const Value.absent(),
    this.ville = const Value.absent(),
    this.region = const Value.absent(),
    this.caMois = const Value.absent(),
    this.statut = const Value.absent(),
    this.stockRatio = const Value.absent(),
    this.mapX = const Value.absent(),
    this.mapY = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BoutiquesCompanion.insert({
    required String id,
    required String nom,
    required String ville,
    required String region,
    this.caMois = const Value.absent(),
    this.statut = const Value.absent(),
    this.stockRatio = const Value.absent(),
    this.mapX = const Value.absent(),
    this.mapY = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        nom = Value(nom),
        ville = Value(ville),
        region = Value(region);
  static Insertable<Boutique> custom({
    Expression<String>? id,
    Expression<String>? nom,
    Expression<String>? ville,
    Expression<String>? region,
    Expression<double>? caMois,
    Expression<String>? statut,
    Expression<int>? stockRatio,
    Expression<double>? mapX,
    Expression<double>? mapY,
    Expression<DateTime>? updatedAt,
    Expression<bool>? dirty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
      if (ville != null) 'ville': ville,
      if (region != null) 'region': region,
      if (caMois != null) 'ca_mois': caMois,
      if (statut != null) 'statut': statut,
      if (stockRatio != null) 'stock_ratio': stockRatio,
      if (mapX != null) 'map_x': mapX,
      if (mapY != null) 'map_y': mapY,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (dirty != null) 'dirty': dirty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BoutiquesCompanion copyWith(
      {Value<String>? id,
      Value<String>? nom,
      Value<String>? ville,
      Value<String>? region,
      Value<double>? caMois,
      Value<String>? statut,
      Value<int>? stockRatio,
      Value<double>? mapX,
      Value<double>? mapY,
      Value<DateTime>? updatedAt,
      Value<bool>? dirty,
      Value<int>? rowid}) {
    return BoutiquesCompanion(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      ville: ville ?? this.ville,
      region: region ?? this.region,
      caMois: caMois ?? this.caMois,
      statut: statut ?? this.statut,
      stockRatio: stockRatio ?? this.stockRatio,
      mapX: mapX ?? this.mapX,
      mapY: mapY ?? this.mapY,
      updatedAt: updatedAt ?? this.updatedAt,
      dirty: dirty ?? this.dirty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (ville.present) {
      map['ville'] = Variable<String>(ville.value);
    }
    if (region.present) {
      map['region'] = Variable<String>(region.value);
    }
    if (caMois.present) {
      map['ca_mois'] = Variable<double>(caMois.value);
    }
    if (statut.present) {
      map['statut'] = Variable<String>(statut.value);
    }
    if (stockRatio.present) {
      map['stock_ratio'] = Variable<int>(stockRatio.value);
    }
    if (mapX.present) {
      map['map_x'] = Variable<double>(mapX.value);
    }
    if (mapY.present) {
      map['map_y'] = Variable<double>(mapY.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BoutiquesCompanion(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('ville: $ville, ')
          ..write('region: $region, ')
          ..write('caMois: $caMois, ')
          ..write('statut: $statut, ')
          ..write('stockRatio: $stockRatio, ')
          ..write('mapX: $mapX, ')
          ..write('mapY: $mapY, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MatieresTable extends Matieres with TableInfo<$MatieresTable, Matiere> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MatieresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
      'nom', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
      'icon', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('◐'));
  static const VerificationMeta _uniteMeta = const VerificationMeta('unite');
  @override
  late final GeneratedColumn<String> unite = GeneratedColumn<String>(
      'unite', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categorieMeta =
      const VerificationMeta('categorie');
  @override
  late final GeneratedColumn<String> categorie = GeneratedColumn<String>(
      'categorie', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _actifMeta = const VerificationMeta('actif');
  @override
  late final GeneratedColumn<double> actif = GeneratedColumn<double>(
      'actif', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _reserveMeta =
      const VerificationMeta('reserve');
  @override
  late final GeneratedColumn<double> reserve = GeneratedColumn<double>(
      'reserve', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _prixUnitaireMeta =
      const VerificationMeta('prixUnitaire');
  @override
  late final GeneratedColumn<double> prixUnitaire = GeneratedColumn<double>(
      'prix_unitaire', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _seuilCritiqueMeta =
      const VerificationMeta('seuilCritique');
  @override
  late final GeneratedColumn<double> seuilCritique = GeneratedColumn<double>(
      'seuil_critique', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(25));
  static const VerificationMeta _estActifMeta =
      const VerificationMeta('estActif');
  @override
  late final GeneratedColumn<bool> estActif = GeneratedColumn<bool>(
      'est_actif', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("est_actif" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
      'dirty', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("dirty" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        nom,
        icon,
        unite,
        categorie,
        actif,
        reserve,
        prixUnitaire,
        seuilCritique,
        estActif,
        updatedAt,
        dirty
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'matieres';
  @override
  VerificationContext validateIntegrity(Insertable<Matiere> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nom')) {
      context.handle(
          _nomMeta, nom.isAcceptableOrUnknown(data['nom']!, _nomMeta));
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
          _iconMeta, icon.isAcceptableOrUnknown(data['icon']!, _iconMeta));
    }
    if (data.containsKey('unite')) {
      context.handle(
          _uniteMeta, unite.isAcceptableOrUnknown(data['unite']!, _uniteMeta));
    } else if (isInserting) {
      context.missing(_uniteMeta);
    }
    if (data.containsKey('categorie')) {
      context.handle(_categorieMeta,
          categorie.isAcceptableOrUnknown(data['categorie']!, _categorieMeta));
    }
    if (data.containsKey('actif')) {
      context.handle(
          _actifMeta, actif.isAcceptableOrUnknown(data['actif']!, _actifMeta));
    }
    if (data.containsKey('reserve')) {
      context.handle(_reserveMeta,
          reserve.isAcceptableOrUnknown(data['reserve']!, _reserveMeta));
    }
    if (data.containsKey('prix_unitaire')) {
      context.handle(
          _prixUnitaireMeta,
          prixUnitaire.isAcceptableOrUnknown(
              data['prix_unitaire']!, _prixUnitaireMeta));
    }
    if (data.containsKey('seuil_critique')) {
      context.handle(
          _seuilCritiqueMeta,
          seuilCritique.isAcceptableOrUnknown(
              data['seuil_critique']!, _seuilCritiqueMeta));
    }
    if (data.containsKey('est_actif')) {
      context.handle(_estActifMeta,
          estActif.isAcceptableOrUnknown(data['est_actif']!, _estActifMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('dirty')) {
      context.handle(
          _dirtyMeta, dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Matiere map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Matiere(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      nom: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nom'])!,
      icon: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}icon'])!,
      unite: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}unite'])!,
      categorie: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}categorie']),
      actif: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}actif'])!,
      reserve: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}reserve'])!,
      prixUnitaire: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}prix_unitaire'])!,
      seuilCritique: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}seuil_critique'])!,
      estActif: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}est_actif'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      dirty: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}dirty'])!,
    );
  }

  @override
  $MatieresTable createAlias(String alias) {
    return $MatieresTable(attachedDatabase, alias);
  }
}

class Matiere extends DataClass implements Insertable<Matiere> {
  final String id;
  final String nom;
  final String icon;
  final String unite;
  final String? categorie;
  final double actif;
  final double reserve;
  final double prixUnitaire;
  final double seuilCritique;
  final bool estActif;
  final DateTime updatedAt;
  final bool dirty;
  const Matiere(
      {required this.id,
      required this.nom,
      required this.icon,
      required this.unite,
      this.categorie,
      required this.actif,
      required this.reserve,
      required this.prixUnitaire,
      required this.seuilCritique,
      required this.estActif,
      required this.updatedAt,
      required this.dirty});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nom'] = Variable<String>(nom);
    map['icon'] = Variable<String>(icon);
    map['unite'] = Variable<String>(unite);
    if (!nullToAbsent || categorie != null) {
      map['categorie'] = Variable<String>(categorie);
    }
    map['actif'] = Variable<double>(actif);
    map['reserve'] = Variable<double>(reserve);
    map['prix_unitaire'] = Variable<double>(prixUnitaire);
    map['seuil_critique'] = Variable<double>(seuilCritique);
    map['est_actif'] = Variable<bool>(estActif);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['dirty'] = Variable<bool>(dirty);
    return map;
  }

  MatieresCompanion toCompanion(bool nullToAbsent) {
    return MatieresCompanion(
      id: Value(id),
      nom: Value(nom),
      icon: Value(icon),
      unite: Value(unite),
      categorie: categorie == null && nullToAbsent
          ? const Value.absent()
          : Value(categorie),
      actif: Value(actif),
      reserve: Value(reserve),
      prixUnitaire: Value(prixUnitaire),
      seuilCritique: Value(seuilCritique),
      estActif: Value(estActif),
      updatedAt: Value(updatedAt),
      dirty: Value(dirty),
    );
  }

  factory Matiere.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Matiere(
      id: serializer.fromJson<String>(json['id']),
      nom: serializer.fromJson<String>(json['nom']),
      icon: serializer.fromJson<String>(json['icon']),
      unite: serializer.fromJson<String>(json['unite']),
      categorie: serializer.fromJson<String?>(json['categorie']),
      actif: serializer.fromJson<double>(json['actif']),
      reserve: serializer.fromJson<double>(json['reserve']),
      prixUnitaire: serializer.fromJson<double>(json['prixUnitaire']),
      seuilCritique: serializer.fromJson<double>(json['seuilCritique']),
      estActif: serializer.fromJson<bool>(json['estActif']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nom': serializer.toJson<String>(nom),
      'icon': serializer.toJson<String>(icon),
      'unite': serializer.toJson<String>(unite),
      'categorie': serializer.toJson<String?>(categorie),
      'actif': serializer.toJson<double>(actif),
      'reserve': serializer.toJson<double>(reserve),
      'prixUnitaire': serializer.toJson<double>(prixUnitaire),
      'seuilCritique': serializer.toJson<double>(seuilCritique),
      'estActif': serializer.toJson<bool>(estActif),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'dirty': serializer.toJson<bool>(dirty),
    };
  }

  Matiere copyWith(
          {String? id,
          String? nom,
          String? icon,
          String? unite,
          Value<String?> categorie = const Value.absent(),
          double? actif,
          double? reserve,
          double? prixUnitaire,
          double? seuilCritique,
          bool? estActif,
          DateTime? updatedAt,
          bool? dirty}) =>
      Matiere(
        id: id ?? this.id,
        nom: nom ?? this.nom,
        icon: icon ?? this.icon,
        unite: unite ?? this.unite,
        categorie: categorie.present ? categorie.value : this.categorie,
        actif: actif ?? this.actif,
        reserve: reserve ?? this.reserve,
        prixUnitaire: prixUnitaire ?? this.prixUnitaire,
        seuilCritique: seuilCritique ?? this.seuilCritique,
        estActif: estActif ?? this.estActif,
        updatedAt: updatedAt ?? this.updatedAt,
        dirty: dirty ?? this.dirty,
      );
  Matiere copyWithCompanion(MatieresCompanion data) {
    return Matiere(
      id: data.id.present ? data.id.value : this.id,
      nom: data.nom.present ? data.nom.value : this.nom,
      icon: data.icon.present ? data.icon.value : this.icon,
      unite: data.unite.present ? data.unite.value : this.unite,
      categorie: data.categorie.present ? data.categorie.value : this.categorie,
      actif: data.actif.present ? data.actif.value : this.actif,
      reserve: data.reserve.present ? data.reserve.value : this.reserve,
      prixUnitaire: data.prixUnitaire.present
          ? data.prixUnitaire.value
          : this.prixUnitaire,
      seuilCritique: data.seuilCritique.present
          ? data.seuilCritique.value
          : this.seuilCritique,
      estActif: data.estActif.present ? data.estActif.value : this.estActif,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Matiere(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('icon: $icon, ')
          ..write('unite: $unite, ')
          ..write('categorie: $categorie, ')
          ..write('actif: $actif, ')
          ..write('reserve: $reserve, ')
          ..write('prixUnitaire: $prixUnitaire, ')
          ..write('seuilCritique: $seuilCritique, ')
          ..write('estActif: $estActif, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nom, icon, unite, categorie, actif,
      reserve, prixUnitaire, seuilCritique, estActif, updatedAt, dirty);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Matiere &&
          other.id == this.id &&
          other.nom == this.nom &&
          other.icon == this.icon &&
          other.unite == this.unite &&
          other.categorie == this.categorie &&
          other.actif == this.actif &&
          other.reserve == this.reserve &&
          other.prixUnitaire == this.prixUnitaire &&
          other.seuilCritique == this.seuilCritique &&
          other.estActif == this.estActif &&
          other.updatedAt == this.updatedAt &&
          other.dirty == this.dirty);
}

class MatieresCompanion extends UpdateCompanion<Matiere> {
  final Value<String> id;
  final Value<String> nom;
  final Value<String> icon;
  final Value<String> unite;
  final Value<String?> categorie;
  final Value<double> actif;
  final Value<double> reserve;
  final Value<double> prixUnitaire;
  final Value<double> seuilCritique;
  final Value<bool> estActif;
  final Value<DateTime> updatedAt;
  final Value<bool> dirty;
  final Value<int> rowid;
  const MatieresCompanion({
    this.id = const Value.absent(),
    this.nom = const Value.absent(),
    this.icon = const Value.absent(),
    this.unite = const Value.absent(),
    this.categorie = const Value.absent(),
    this.actif = const Value.absent(),
    this.reserve = const Value.absent(),
    this.prixUnitaire = const Value.absent(),
    this.seuilCritique = const Value.absent(),
    this.estActif = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MatieresCompanion.insert({
    required String id,
    required String nom,
    this.icon = const Value.absent(),
    required String unite,
    this.categorie = const Value.absent(),
    this.actif = const Value.absent(),
    this.reserve = const Value.absent(),
    this.prixUnitaire = const Value.absent(),
    this.seuilCritique = const Value.absent(),
    this.estActif = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        nom = Value(nom),
        unite = Value(unite);
  static Insertable<Matiere> custom({
    Expression<String>? id,
    Expression<String>? nom,
    Expression<String>? icon,
    Expression<String>? unite,
    Expression<String>? categorie,
    Expression<double>? actif,
    Expression<double>? reserve,
    Expression<double>? prixUnitaire,
    Expression<double>? seuilCritique,
    Expression<bool>? estActif,
    Expression<DateTime>? updatedAt,
    Expression<bool>? dirty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
      if (icon != null) 'icon': icon,
      if (unite != null) 'unite': unite,
      if (categorie != null) 'categorie': categorie,
      if (actif != null) 'actif': actif,
      if (reserve != null) 'reserve': reserve,
      if (prixUnitaire != null) 'prix_unitaire': prixUnitaire,
      if (seuilCritique != null) 'seuil_critique': seuilCritique,
      if (estActif != null) 'est_actif': estActif,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (dirty != null) 'dirty': dirty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MatieresCompanion copyWith(
      {Value<String>? id,
      Value<String>? nom,
      Value<String>? icon,
      Value<String>? unite,
      Value<String?>? categorie,
      Value<double>? actif,
      Value<double>? reserve,
      Value<double>? prixUnitaire,
      Value<double>? seuilCritique,
      Value<bool>? estActif,
      Value<DateTime>? updatedAt,
      Value<bool>? dirty,
      Value<int>? rowid}) {
    return MatieresCompanion(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      icon: icon ?? this.icon,
      unite: unite ?? this.unite,
      categorie: categorie ?? this.categorie,
      actif: actif ?? this.actif,
      reserve: reserve ?? this.reserve,
      prixUnitaire: prixUnitaire ?? this.prixUnitaire,
      seuilCritique: seuilCritique ?? this.seuilCritique,
      estActif: estActif ?? this.estActif,
      updatedAt: updatedAt ?? this.updatedAt,
      dirty: dirty ?? this.dirty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (unite.present) {
      map['unite'] = Variable<String>(unite.value);
    }
    if (categorie.present) {
      map['categorie'] = Variable<String>(categorie.value);
    }
    if (actif.present) {
      map['actif'] = Variable<double>(actif.value);
    }
    if (reserve.present) {
      map['reserve'] = Variable<double>(reserve.value);
    }
    if (prixUnitaire.present) {
      map['prix_unitaire'] = Variable<double>(prixUnitaire.value);
    }
    if (seuilCritique.present) {
      map['seuil_critique'] = Variable<double>(seuilCritique.value);
    }
    if (estActif.present) {
      map['est_actif'] = Variable<bool>(estActif.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MatieresCompanion(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('icon: $icon, ')
          ..write('unite: $unite, ')
          ..write('categorie: $categorie, ')
          ..write('actif: $actif, ')
          ..write('reserve: $reserve, ')
          ..write('prixUnitaire: $prixUnitaire, ')
          ..write('seuilCritique: $seuilCritique, ')
          ..write('estActif: $estActif, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MouvementsStockTable extends MouvementsStock
    with TableInfo<$MouvementsStockTable, MouvementsStockData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MouvementsStockTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _matiereIdMeta =
      const VerificationMeta('matiereId');
  @override
  late final GeneratedColumn<String> matiereId = GeneratedColumn<String>(
      'matiere_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _genreMeta = const VerificationMeta('genre');
  @override
  late final GeneratedColumn<String> genre = GeneratedColumn<String>(
      'genre', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _quantiteMeta =
      const VerificationMeta('quantite');
  @override
  late final GeneratedColumn<double> quantite = GeneratedColumn<double>(
      'quantite', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _libelleMeta =
      const VerificationMeta('libelle');
  @override
  late final GeneratedColumn<String> libelle = GeneratedColumn<String>(
      'libelle', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _faitLeMeta = const VerificationMeta('faitLe');
  @override
  late final GeneratedColumn<DateTime> faitLe = GeneratedColumn<DateTime>(
      'fait_le', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, matiereId, genre, quantite, libelle, faitLe];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mouvements_stock';
  @override
  VerificationContext validateIntegrity(
      Insertable<MouvementsStockData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('matiere_id')) {
      context.handle(_matiereIdMeta,
          matiereId.isAcceptableOrUnknown(data['matiere_id']!, _matiereIdMeta));
    } else if (isInserting) {
      context.missing(_matiereIdMeta);
    }
    if (data.containsKey('genre')) {
      context.handle(
          _genreMeta, genre.isAcceptableOrUnknown(data['genre']!, _genreMeta));
    } else if (isInserting) {
      context.missing(_genreMeta);
    }
    if (data.containsKey('quantite')) {
      context.handle(_quantiteMeta,
          quantite.isAcceptableOrUnknown(data['quantite']!, _quantiteMeta));
    } else if (isInserting) {
      context.missing(_quantiteMeta);
    }
    if (data.containsKey('libelle')) {
      context.handle(_libelleMeta,
          libelle.isAcceptableOrUnknown(data['libelle']!, _libelleMeta));
    }
    if (data.containsKey('fait_le')) {
      context.handle(_faitLeMeta,
          faitLe.isAcceptableOrUnknown(data['fait_le']!, _faitLeMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MouvementsStockData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MouvementsStockData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      matiereId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}matiere_id'])!,
      genre: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}genre'])!,
      quantite: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}quantite'])!,
      libelle: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}libelle'])!,
      faitLe: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}fait_le'])!,
    );
  }

  @override
  $MouvementsStockTable createAlias(String alias) {
    return $MouvementsStockTable(attachedDatabase, alias);
  }
}

class MouvementsStockData extends DataClass
    implements Insertable<MouvementsStockData> {
  final String id;
  final String matiereId;
  final String genre;
  final double quantite;
  final String libelle;
  final DateTime faitLe;
  const MouvementsStockData(
      {required this.id,
      required this.matiereId,
      required this.genre,
      required this.quantite,
      required this.libelle,
      required this.faitLe});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['matiere_id'] = Variable<String>(matiereId);
    map['genre'] = Variable<String>(genre);
    map['quantite'] = Variable<double>(quantite);
    map['libelle'] = Variable<String>(libelle);
    map['fait_le'] = Variable<DateTime>(faitLe);
    return map;
  }

  MouvementsStockCompanion toCompanion(bool nullToAbsent) {
    return MouvementsStockCompanion(
      id: Value(id),
      matiereId: Value(matiereId),
      genre: Value(genre),
      quantite: Value(quantite),
      libelle: Value(libelle),
      faitLe: Value(faitLe),
    );
  }

  factory MouvementsStockData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MouvementsStockData(
      id: serializer.fromJson<String>(json['id']),
      matiereId: serializer.fromJson<String>(json['matiereId']),
      genre: serializer.fromJson<String>(json['genre']),
      quantite: serializer.fromJson<double>(json['quantite']),
      libelle: serializer.fromJson<String>(json['libelle']),
      faitLe: serializer.fromJson<DateTime>(json['faitLe']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'matiereId': serializer.toJson<String>(matiereId),
      'genre': serializer.toJson<String>(genre),
      'quantite': serializer.toJson<double>(quantite),
      'libelle': serializer.toJson<String>(libelle),
      'faitLe': serializer.toJson<DateTime>(faitLe),
    };
  }

  MouvementsStockData copyWith(
          {String? id,
          String? matiereId,
          String? genre,
          double? quantite,
          String? libelle,
          DateTime? faitLe}) =>
      MouvementsStockData(
        id: id ?? this.id,
        matiereId: matiereId ?? this.matiereId,
        genre: genre ?? this.genre,
        quantite: quantite ?? this.quantite,
        libelle: libelle ?? this.libelle,
        faitLe: faitLe ?? this.faitLe,
      );
  MouvementsStockData copyWithCompanion(MouvementsStockCompanion data) {
    return MouvementsStockData(
      id: data.id.present ? data.id.value : this.id,
      matiereId: data.matiereId.present ? data.matiereId.value : this.matiereId,
      genre: data.genre.present ? data.genre.value : this.genre,
      quantite: data.quantite.present ? data.quantite.value : this.quantite,
      libelle: data.libelle.present ? data.libelle.value : this.libelle,
      faitLe: data.faitLe.present ? data.faitLe.value : this.faitLe,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MouvementsStockData(')
          ..write('id: $id, ')
          ..write('matiereId: $matiereId, ')
          ..write('genre: $genre, ')
          ..write('quantite: $quantite, ')
          ..write('libelle: $libelle, ')
          ..write('faitLe: $faitLe')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, matiereId, genre, quantite, libelle, faitLe);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MouvementsStockData &&
          other.id == this.id &&
          other.matiereId == this.matiereId &&
          other.genre == this.genre &&
          other.quantite == this.quantite &&
          other.libelle == this.libelle &&
          other.faitLe == this.faitLe);
}

class MouvementsStockCompanion extends UpdateCompanion<MouvementsStockData> {
  final Value<String> id;
  final Value<String> matiereId;
  final Value<String> genre;
  final Value<double> quantite;
  final Value<String> libelle;
  final Value<DateTime> faitLe;
  final Value<int> rowid;
  const MouvementsStockCompanion({
    this.id = const Value.absent(),
    this.matiereId = const Value.absent(),
    this.genre = const Value.absent(),
    this.quantite = const Value.absent(),
    this.libelle = const Value.absent(),
    this.faitLe = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MouvementsStockCompanion.insert({
    required String id,
    required String matiereId,
    required String genre,
    required double quantite,
    this.libelle = const Value.absent(),
    this.faitLe = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        matiereId = Value(matiereId),
        genre = Value(genre),
        quantite = Value(quantite);
  static Insertable<MouvementsStockData> custom({
    Expression<String>? id,
    Expression<String>? matiereId,
    Expression<String>? genre,
    Expression<double>? quantite,
    Expression<String>? libelle,
    Expression<DateTime>? faitLe,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (matiereId != null) 'matiere_id': matiereId,
      if (genre != null) 'genre': genre,
      if (quantite != null) 'quantite': quantite,
      if (libelle != null) 'libelle': libelle,
      if (faitLe != null) 'fait_le': faitLe,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MouvementsStockCompanion copyWith(
      {Value<String>? id,
      Value<String>? matiereId,
      Value<String>? genre,
      Value<double>? quantite,
      Value<String>? libelle,
      Value<DateTime>? faitLe,
      Value<int>? rowid}) {
    return MouvementsStockCompanion(
      id: id ?? this.id,
      matiereId: matiereId ?? this.matiereId,
      genre: genre ?? this.genre,
      quantite: quantite ?? this.quantite,
      libelle: libelle ?? this.libelle,
      faitLe: faitLe ?? this.faitLe,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (matiereId.present) {
      map['matiere_id'] = Variable<String>(matiereId.value);
    }
    if (genre.present) {
      map['genre'] = Variable<String>(genre.value);
    }
    if (quantite.present) {
      map['quantite'] = Variable<double>(quantite.value);
    }
    if (libelle.present) {
      map['libelle'] = Variable<String>(libelle.value);
    }
    if (faitLe.present) {
      map['fait_le'] = Variable<DateTime>(faitLe.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MouvementsStockCompanion(')
          ..write('id: $id, ')
          ..write('matiereId: $matiereId, ')
          ..write('genre: $genre, ')
          ..write('quantite: $quantite, ')
          ..write('libelle: $libelle, ')
          ..write('faitLe: $faitLe, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EvenementsTable extends Evenements
    with TableInfo<$EvenementsTable, Evenement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EvenementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _jourMeta = const VerificationMeta('jour');
  @override
  late final GeneratedColumn<int> jour = GeneratedColumn<int>(
      'jour', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _titreMeta = const VerificationMeta('titre');
  @override
  late final GeneratedColumn<String> titre = GeneratedColumn<String>(
      'titre', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _quandMeta = const VerificationMeta('quand');
  @override
  late final GeneratedColumn<String> quand = GeneratedColumn<String>(
      'quand', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _viaMeta = const VerificationMeta('via');
  @override
  late final GeneratedColumn<String> via = GeneratedColumn<String>(
      'via', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Push automatique'));
  static const VerificationMeta _couleurMeta =
      const VerificationMeta('couleur');
  @override
  late final GeneratedColumn<String> couleur = GeneratedColumn<String>(
      'couleur', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('gold'));
  static const VerificationMeta _typeEvenementMeta =
      const VerificationMeta('typeEvenement');
  @override
  late final GeneratedColumn<String> typeEvenement = GeneratedColumn<String>(
      'type_evenement', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _debutMeta = const VerificationMeta('debut');
  @override
  late final GeneratedColumn<DateTime> debut = GeneratedColumn<DateTime>(
      'debut', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _lieuMeta = const VerificationMeta('lieu');
  @override
  late final GeneratedColumn<String> lieu = GeneratedColumn<String>(
      'lieu', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _agendaMeta = const VerificationMeta('agenda');
  @override
  late final GeneratedColumn<String> agenda = GeneratedColumn<String>(
      'agenda', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
      'dirty', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("dirty" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        jour,
        titre,
        quand,
        via,
        couleur,
        typeEvenement,
        debut,
        lieu,
        agenda,
        updatedAt,
        dirty
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'evenements';
  @override
  VerificationContext validateIntegrity(Insertable<Evenement> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('jour')) {
      context.handle(
          _jourMeta, jour.isAcceptableOrUnknown(data['jour']!, _jourMeta));
    } else if (isInserting) {
      context.missing(_jourMeta);
    }
    if (data.containsKey('titre')) {
      context.handle(
          _titreMeta, titre.isAcceptableOrUnknown(data['titre']!, _titreMeta));
    } else if (isInserting) {
      context.missing(_titreMeta);
    }
    if (data.containsKey('quand')) {
      context.handle(
          _quandMeta, quand.isAcceptableOrUnknown(data['quand']!, _quandMeta));
    }
    if (data.containsKey('via')) {
      context.handle(
          _viaMeta, via.isAcceptableOrUnknown(data['via']!, _viaMeta));
    }
    if (data.containsKey('couleur')) {
      context.handle(_couleurMeta,
          couleur.isAcceptableOrUnknown(data['couleur']!, _couleurMeta));
    }
    if (data.containsKey('type_evenement')) {
      context.handle(
          _typeEvenementMeta,
          typeEvenement.isAcceptableOrUnknown(
              data['type_evenement']!, _typeEvenementMeta));
    }
    if (data.containsKey('debut')) {
      context.handle(
          _debutMeta, debut.isAcceptableOrUnknown(data['debut']!, _debutMeta));
    }
    if (data.containsKey('lieu')) {
      context.handle(
          _lieuMeta, lieu.isAcceptableOrUnknown(data['lieu']!, _lieuMeta));
    }
    if (data.containsKey('agenda')) {
      context.handle(_agendaMeta,
          agenda.isAcceptableOrUnknown(data['agenda']!, _agendaMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('dirty')) {
      context.handle(
          _dirtyMeta, dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Evenement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Evenement(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      jour: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}jour'])!,
      titre: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}titre'])!,
      quand: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}quand'])!,
      via: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}via'])!,
      couleur: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}couleur'])!,
      typeEvenement: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type_evenement']),
      debut: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}debut']),
      lieu: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}lieu']),
      agenda: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}agenda'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      dirty: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}dirty'])!,
    );
  }

  @override
  $EvenementsTable createAlias(String alias) {
    return $EvenementsTable(attachedDatabase, alias);
  }
}

class Evenement extends DataClass implements Insertable<Evenement> {
  final String id;
  final int jour;
  final String titre;
  final String quand;
  final String via;
  final String couleur;
  final String? typeEvenement;
  final DateTime? debut;
  final String? lieu;
  final String agenda;
  final DateTime updatedAt;
  final bool dirty;
  const Evenement(
      {required this.id,
      required this.jour,
      required this.titre,
      required this.quand,
      required this.via,
      required this.couleur,
      this.typeEvenement,
      this.debut,
      this.lieu,
      required this.agenda,
      required this.updatedAt,
      required this.dirty});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['jour'] = Variable<int>(jour);
    map['titre'] = Variable<String>(titre);
    map['quand'] = Variable<String>(quand);
    map['via'] = Variable<String>(via);
    map['couleur'] = Variable<String>(couleur);
    if (!nullToAbsent || typeEvenement != null) {
      map['type_evenement'] = Variable<String>(typeEvenement);
    }
    if (!nullToAbsent || debut != null) {
      map['debut'] = Variable<DateTime>(debut);
    }
    if (!nullToAbsent || lieu != null) {
      map['lieu'] = Variable<String>(lieu);
    }
    map['agenda'] = Variable<String>(agenda);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['dirty'] = Variable<bool>(dirty);
    return map;
  }

  EvenementsCompanion toCompanion(bool nullToAbsent) {
    return EvenementsCompanion(
      id: Value(id),
      jour: Value(jour),
      titre: Value(titre),
      quand: Value(quand),
      via: Value(via),
      couleur: Value(couleur),
      typeEvenement: typeEvenement == null && nullToAbsent
          ? const Value.absent()
          : Value(typeEvenement),
      debut:
          debut == null && nullToAbsent ? const Value.absent() : Value(debut),
      lieu: lieu == null && nullToAbsent ? const Value.absent() : Value(lieu),
      agenda: Value(agenda),
      updatedAt: Value(updatedAt),
      dirty: Value(dirty),
    );
  }

  factory Evenement.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Evenement(
      id: serializer.fromJson<String>(json['id']),
      jour: serializer.fromJson<int>(json['jour']),
      titre: serializer.fromJson<String>(json['titre']),
      quand: serializer.fromJson<String>(json['quand']),
      via: serializer.fromJson<String>(json['via']),
      couleur: serializer.fromJson<String>(json['couleur']),
      typeEvenement: serializer.fromJson<String?>(json['typeEvenement']),
      debut: serializer.fromJson<DateTime?>(json['debut']),
      lieu: serializer.fromJson<String?>(json['lieu']),
      agenda: serializer.fromJson<String>(json['agenda']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'jour': serializer.toJson<int>(jour),
      'titre': serializer.toJson<String>(titre),
      'quand': serializer.toJson<String>(quand),
      'via': serializer.toJson<String>(via),
      'couleur': serializer.toJson<String>(couleur),
      'typeEvenement': serializer.toJson<String?>(typeEvenement),
      'debut': serializer.toJson<DateTime?>(debut),
      'lieu': serializer.toJson<String?>(lieu),
      'agenda': serializer.toJson<String>(agenda),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'dirty': serializer.toJson<bool>(dirty),
    };
  }

  Evenement copyWith(
          {String? id,
          int? jour,
          String? titre,
          String? quand,
          String? via,
          String? couleur,
          Value<String?> typeEvenement = const Value.absent(),
          Value<DateTime?> debut = const Value.absent(),
          Value<String?> lieu = const Value.absent(),
          String? agenda,
          DateTime? updatedAt,
          bool? dirty}) =>
      Evenement(
        id: id ?? this.id,
        jour: jour ?? this.jour,
        titre: titre ?? this.titre,
        quand: quand ?? this.quand,
        via: via ?? this.via,
        couleur: couleur ?? this.couleur,
        typeEvenement:
            typeEvenement.present ? typeEvenement.value : this.typeEvenement,
        debut: debut.present ? debut.value : this.debut,
        lieu: lieu.present ? lieu.value : this.lieu,
        agenda: agenda ?? this.agenda,
        updatedAt: updatedAt ?? this.updatedAt,
        dirty: dirty ?? this.dirty,
      );
  Evenement copyWithCompanion(EvenementsCompanion data) {
    return Evenement(
      id: data.id.present ? data.id.value : this.id,
      jour: data.jour.present ? data.jour.value : this.jour,
      titre: data.titre.present ? data.titre.value : this.titre,
      quand: data.quand.present ? data.quand.value : this.quand,
      via: data.via.present ? data.via.value : this.via,
      couleur: data.couleur.present ? data.couleur.value : this.couleur,
      typeEvenement: data.typeEvenement.present
          ? data.typeEvenement.value
          : this.typeEvenement,
      debut: data.debut.present ? data.debut.value : this.debut,
      lieu: data.lieu.present ? data.lieu.value : this.lieu,
      agenda: data.agenda.present ? data.agenda.value : this.agenda,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Evenement(')
          ..write('id: $id, ')
          ..write('jour: $jour, ')
          ..write('titre: $titre, ')
          ..write('quand: $quand, ')
          ..write('via: $via, ')
          ..write('couleur: $couleur, ')
          ..write('typeEvenement: $typeEvenement, ')
          ..write('debut: $debut, ')
          ..write('lieu: $lieu, ')
          ..write('agenda: $agenda, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, jour, titre, quand, via, couleur,
      typeEvenement, debut, lieu, agenda, updatedAt, dirty);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Evenement &&
          other.id == this.id &&
          other.jour == this.jour &&
          other.titre == this.titre &&
          other.quand == this.quand &&
          other.via == this.via &&
          other.couleur == this.couleur &&
          other.typeEvenement == this.typeEvenement &&
          other.debut == this.debut &&
          other.lieu == this.lieu &&
          other.agenda == this.agenda &&
          other.updatedAt == this.updatedAt &&
          other.dirty == this.dirty);
}

class EvenementsCompanion extends UpdateCompanion<Evenement> {
  final Value<String> id;
  final Value<int> jour;
  final Value<String> titre;
  final Value<String> quand;
  final Value<String> via;
  final Value<String> couleur;
  final Value<String?> typeEvenement;
  final Value<DateTime?> debut;
  final Value<String?> lieu;
  final Value<String> agenda;
  final Value<DateTime> updatedAt;
  final Value<bool> dirty;
  final Value<int> rowid;
  const EvenementsCompanion({
    this.id = const Value.absent(),
    this.jour = const Value.absent(),
    this.titre = const Value.absent(),
    this.quand = const Value.absent(),
    this.via = const Value.absent(),
    this.couleur = const Value.absent(),
    this.typeEvenement = const Value.absent(),
    this.debut = const Value.absent(),
    this.lieu = const Value.absent(),
    this.agenda = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EvenementsCompanion.insert({
    required String id,
    required int jour,
    required String titre,
    this.quand = const Value.absent(),
    this.via = const Value.absent(),
    this.couleur = const Value.absent(),
    this.typeEvenement = const Value.absent(),
    this.debut = const Value.absent(),
    this.lieu = const Value.absent(),
    this.agenda = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        jour = Value(jour),
        titre = Value(titre);
  static Insertable<Evenement> custom({
    Expression<String>? id,
    Expression<int>? jour,
    Expression<String>? titre,
    Expression<String>? quand,
    Expression<String>? via,
    Expression<String>? couleur,
    Expression<String>? typeEvenement,
    Expression<DateTime>? debut,
    Expression<String>? lieu,
    Expression<String>? agenda,
    Expression<DateTime>? updatedAt,
    Expression<bool>? dirty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (jour != null) 'jour': jour,
      if (titre != null) 'titre': titre,
      if (quand != null) 'quand': quand,
      if (via != null) 'via': via,
      if (couleur != null) 'couleur': couleur,
      if (typeEvenement != null) 'type_evenement': typeEvenement,
      if (debut != null) 'debut': debut,
      if (lieu != null) 'lieu': lieu,
      if (agenda != null) 'agenda': agenda,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (dirty != null) 'dirty': dirty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EvenementsCompanion copyWith(
      {Value<String>? id,
      Value<int>? jour,
      Value<String>? titre,
      Value<String>? quand,
      Value<String>? via,
      Value<String>? couleur,
      Value<String?>? typeEvenement,
      Value<DateTime?>? debut,
      Value<String?>? lieu,
      Value<String>? agenda,
      Value<DateTime>? updatedAt,
      Value<bool>? dirty,
      Value<int>? rowid}) {
    return EvenementsCompanion(
      id: id ?? this.id,
      jour: jour ?? this.jour,
      titre: titre ?? this.titre,
      quand: quand ?? this.quand,
      via: via ?? this.via,
      couleur: couleur ?? this.couleur,
      typeEvenement: typeEvenement ?? this.typeEvenement,
      debut: debut ?? this.debut,
      lieu: lieu ?? this.lieu,
      agenda: agenda ?? this.agenda,
      updatedAt: updatedAt ?? this.updatedAt,
      dirty: dirty ?? this.dirty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (jour.present) {
      map['jour'] = Variable<int>(jour.value);
    }
    if (titre.present) {
      map['titre'] = Variable<String>(titre.value);
    }
    if (quand.present) {
      map['quand'] = Variable<String>(quand.value);
    }
    if (via.present) {
      map['via'] = Variable<String>(via.value);
    }
    if (couleur.present) {
      map['couleur'] = Variable<String>(couleur.value);
    }
    if (typeEvenement.present) {
      map['type_evenement'] = Variable<String>(typeEvenement.value);
    }
    if (debut.present) {
      map['debut'] = Variable<DateTime>(debut.value);
    }
    if (lieu.present) {
      map['lieu'] = Variable<String>(lieu.value);
    }
    if (agenda.present) {
      map['agenda'] = Variable<String>(agenda.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EvenementsCompanion(')
          ..write('id: $id, ')
          ..write('jour: $jour, ')
          ..write('titre: $titre, ')
          ..write('quand: $quand, ')
          ..write('via: $via, ')
          ..write('couleur: $couleur, ')
          ..write('typeEvenement: $typeEvenement, ')
          ..write('debut: $debut, ')
          ..write('lieu: $lieu, ')
          ..write('agenda: $agenda, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PeriodesFinanceTable extends PeriodesFinance
    with TableInfo<$PeriodesFinanceTable, PeriodesFinanceData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PeriodesFinanceTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _moisMeta = const VerificationMeta('mois');
  @override
  late final GeneratedColumn<String> mois = GeneratedColumn<String>(
      'mois', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _moisLabelMeta =
      const VerificationMeta('moisLabel');
  @override
  late final GeneratedColumn<String> moisLabel = GeneratedColumn<String>(
      'mois_label', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _revenuBrutMeta =
      const VerificationMeta('revenuBrut');
  @override
  late final GeneratedColumn<double> revenuBrut = GeneratedColumn<double>(
      'revenu_brut', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _depensesMeta =
      const VerificationMeta('depenses');
  @override
  late final GeneratedColumn<double> depenses = GeneratedColumn<double>(
      'depenses', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
      'dirty', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("dirty" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns =>
      [id, mois, moisLabel, revenuBrut, depenses, updatedAt, dirty];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'periodes_finance';
  @override
  VerificationContext validateIntegrity(
      Insertable<PeriodesFinanceData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('mois')) {
      context.handle(
          _moisMeta, mois.isAcceptableOrUnknown(data['mois']!, _moisMeta));
    } else if (isInserting) {
      context.missing(_moisMeta);
    }
    if (data.containsKey('mois_label')) {
      context.handle(_moisLabelMeta,
          moisLabel.isAcceptableOrUnknown(data['mois_label']!, _moisLabelMeta));
    } else if (isInserting) {
      context.missing(_moisLabelMeta);
    }
    if (data.containsKey('revenu_brut')) {
      context.handle(
          _revenuBrutMeta,
          revenuBrut.isAcceptableOrUnknown(
              data['revenu_brut']!, _revenuBrutMeta));
    } else if (isInserting) {
      context.missing(_revenuBrutMeta);
    }
    if (data.containsKey('depenses')) {
      context.handle(_depensesMeta,
          depenses.isAcceptableOrUnknown(data['depenses']!, _depensesMeta));
    } else if (isInserting) {
      context.missing(_depensesMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('dirty')) {
      context.handle(
          _dirtyMeta, dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {mois},
      ];
  @override
  PeriodesFinanceData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PeriodesFinanceData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      mois: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mois'])!,
      moisLabel: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}mois_label'])!,
      revenuBrut: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}revenu_brut'])!,
      depenses: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}depenses'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      dirty: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}dirty'])!,
    );
  }

  @override
  $PeriodesFinanceTable createAlias(String alias) {
    return $PeriodesFinanceTable(attachedDatabase, alias);
  }
}

class PeriodesFinanceData extends DataClass
    implements Insertable<PeriodesFinanceData> {
  final String id;
  final String mois;
  final String moisLabel;
  final double revenuBrut;
  final double depenses;
  final DateTime updatedAt;
  final bool dirty;
  const PeriodesFinanceData(
      {required this.id,
      required this.mois,
      required this.moisLabel,
      required this.revenuBrut,
      required this.depenses,
      required this.updatedAt,
      required this.dirty});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['mois'] = Variable<String>(mois);
    map['mois_label'] = Variable<String>(moisLabel);
    map['revenu_brut'] = Variable<double>(revenuBrut);
    map['depenses'] = Variable<double>(depenses);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['dirty'] = Variable<bool>(dirty);
    return map;
  }

  PeriodesFinanceCompanion toCompanion(bool nullToAbsent) {
    return PeriodesFinanceCompanion(
      id: Value(id),
      mois: Value(mois),
      moisLabel: Value(moisLabel),
      revenuBrut: Value(revenuBrut),
      depenses: Value(depenses),
      updatedAt: Value(updatedAt),
      dirty: Value(dirty),
    );
  }

  factory PeriodesFinanceData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PeriodesFinanceData(
      id: serializer.fromJson<String>(json['id']),
      mois: serializer.fromJson<String>(json['mois']),
      moisLabel: serializer.fromJson<String>(json['moisLabel']),
      revenuBrut: serializer.fromJson<double>(json['revenuBrut']),
      depenses: serializer.fromJson<double>(json['depenses']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'mois': serializer.toJson<String>(mois),
      'moisLabel': serializer.toJson<String>(moisLabel),
      'revenuBrut': serializer.toJson<double>(revenuBrut),
      'depenses': serializer.toJson<double>(depenses),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'dirty': serializer.toJson<bool>(dirty),
    };
  }

  PeriodesFinanceData copyWith(
          {String? id,
          String? mois,
          String? moisLabel,
          double? revenuBrut,
          double? depenses,
          DateTime? updatedAt,
          bool? dirty}) =>
      PeriodesFinanceData(
        id: id ?? this.id,
        mois: mois ?? this.mois,
        moisLabel: moisLabel ?? this.moisLabel,
        revenuBrut: revenuBrut ?? this.revenuBrut,
        depenses: depenses ?? this.depenses,
        updatedAt: updatedAt ?? this.updatedAt,
        dirty: dirty ?? this.dirty,
      );
  PeriodesFinanceData copyWithCompanion(PeriodesFinanceCompanion data) {
    return PeriodesFinanceData(
      id: data.id.present ? data.id.value : this.id,
      mois: data.mois.present ? data.mois.value : this.mois,
      moisLabel: data.moisLabel.present ? data.moisLabel.value : this.moisLabel,
      revenuBrut:
          data.revenuBrut.present ? data.revenuBrut.value : this.revenuBrut,
      depenses: data.depenses.present ? data.depenses.value : this.depenses,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PeriodesFinanceData(')
          ..write('id: $id, ')
          ..write('mois: $mois, ')
          ..write('moisLabel: $moisLabel, ')
          ..write('revenuBrut: $revenuBrut, ')
          ..write('depenses: $depenses, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, mois, moisLabel, revenuBrut, depenses, updatedAt, dirty);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PeriodesFinanceData &&
          other.id == this.id &&
          other.mois == this.mois &&
          other.moisLabel == this.moisLabel &&
          other.revenuBrut == this.revenuBrut &&
          other.depenses == this.depenses &&
          other.updatedAt == this.updatedAt &&
          other.dirty == this.dirty);
}

class PeriodesFinanceCompanion extends UpdateCompanion<PeriodesFinanceData> {
  final Value<String> id;
  final Value<String> mois;
  final Value<String> moisLabel;
  final Value<double> revenuBrut;
  final Value<double> depenses;
  final Value<DateTime> updatedAt;
  final Value<bool> dirty;
  final Value<int> rowid;
  const PeriodesFinanceCompanion({
    this.id = const Value.absent(),
    this.mois = const Value.absent(),
    this.moisLabel = const Value.absent(),
    this.revenuBrut = const Value.absent(),
    this.depenses = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PeriodesFinanceCompanion.insert({
    required String id,
    required String mois,
    required String moisLabel,
    required double revenuBrut,
    required double depenses,
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        mois = Value(mois),
        moisLabel = Value(moisLabel),
        revenuBrut = Value(revenuBrut),
        depenses = Value(depenses);
  static Insertable<PeriodesFinanceData> custom({
    Expression<String>? id,
    Expression<String>? mois,
    Expression<String>? moisLabel,
    Expression<double>? revenuBrut,
    Expression<double>? depenses,
    Expression<DateTime>? updatedAt,
    Expression<bool>? dirty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mois != null) 'mois': mois,
      if (moisLabel != null) 'mois_label': moisLabel,
      if (revenuBrut != null) 'revenu_brut': revenuBrut,
      if (depenses != null) 'depenses': depenses,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (dirty != null) 'dirty': dirty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PeriodesFinanceCompanion copyWith(
      {Value<String>? id,
      Value<String>? mois,
      Value<String>? moisLabel,
      Value<double>? revenuBrut,
      Value<double>? depenses,
      Value<DateTime>? updatedAt,
      Value<bool>? dirty,
      Value<int>? rowid}) {
    return PeriodesFinanceCompanion(
      id: id ?? this.id,
      mois: mois ?? this.mois,
      moisLabel: moisLabel ?? this.moisLabel,
      revenuBrut: revenuBrut ?? this.revenuBrut,
      depenses: depenses ?? this.depenses,
      updatedAt: updatedAt ?? this.updatedAt,
      dirty: dirty ?? this.dirty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (mois.present) {
      map['mois'] = Variable<String>(mois.value);
    }
    if (moisLabel.present) {
      map['mois_label'] = Variable<String>(moisLabel.value);
    }
    if (revenuBrut.present) {
      map['revenu_brut'] = Variable<double>(revenuBrut.value);
    }
    if (depenses.present) {
      map['depenses'] = Variable<double>(depenses.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PeriodesFinanceCompanion(')
          ..write('id: $id, ')
          ..write('mois: $mois, ')
          ..write('moisLabel: $moisLabel, ')
          ..write('revenuBrut: $revenuBrut, ')
          ..write('depenses: $depenses, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LotsProductionTable extends LotsProduction
    with TableInfo<$LotsProductionTable, LotsProductionData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LotsProductionTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _libelleMeta =
      const VerificationMeta('libelle');
  @override
  late final GeneratedColumn<String> libelle = GeneratedColumn<String>(
      'libelle', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statutMeta = const VerificationMeta('statut');
  @override
  late final GeneratedColumn<String> statut = GeneratedColumn<String>(
      'statut', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('planned'));
  static const VerificationMeta _cibleMeta = const VerificationMeta('cible');
  @override
  late final GeneratedColumn<int> cible = GeneratedColumn<int>(
      'cible', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _produitMeta =
      const VerificationMeta('produit');
  @override
  late final GeneratedColumn<int> produit = GeneratedColumn<int>(
      'produit', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _responsableIdMeta =
      const VerificationMeta('responsableId');
  @override
  late final GeneratedColumn<String> responsableId = GeneratedColumn<String>(
      'responsable_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _etaMeta = const VerificationMeta('eta');
  @override
  late final GeneratedColumn<DateTime> eta = GeneratedColumn<DateTime>(
      'eta', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
      'dirty', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("dirty" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        libelle,
        statut,
        cible,
        produit,
        responsableId,
        eta,
        updatedAt,
        dirty
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lots_production';
  @override
  VerificationContext validateIntegrity(Insertable<LotsProductionData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('libelle')) {
      context.handle(_libelleMeta,
          libelle.isAcceptableOrUnknown(data['libelle']!, _libelleMeta));
    } else if (isInserting) {
      context.missing(_libelleMeta);
    }
    if (data.containsKey('statut')) {
      context.handle(_statutMeta,
          statut.isAcceptableOrUnknown(data['statut']!, _statutMeta));
    }
    if (data.containsKey('cible')) {
      context.handle(
          _cibleMeta, cible.isAcceptableOrUnknown(data['cible']!, _cibleMeta));
    }
    if (data.containsKey('produit')) {
      context.handle(_produitMeta,
          produit.isAcceptableOrUnknown(data['produit']!, _produitMeta));
    }
    if (data.containsKey('responsable_id')) {
      context.handle(
          _responsableIdMeta,
          responsableId.isAcceptableOrUnknown(
              data['responsable_id']!, _responsableIdMeta));
    }
    if (data.containsKey('eta')) {
      context.handle(
          _etaMeta, eta.isAcceptableOrUnknown(data['eta']!, _etaMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('dirty')) {
      context.handle(
          _dirtyMeta, dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LotsProductionData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LotsProductionData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      libelle: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}libelle'])!,
      statut: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}statut'])!,
      cible: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}cible'])!,
      produit: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}produit'])!,
      responsableId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}responsable_id']),
      eta: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}eta']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      dirty: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}dirty'])!,
    );
  }

  @override
  $LotsProductionTable createAlias(String alias) {
    return $LotsProductionTable(attachedDatabase, alias);
  }
}

class LotsProductionData extends DataClass
    implements Insertable<LotsProductionData> {
  final String id;
  final String libelle;
  final String statut;
  final int cible;
  final int produit;
  final String? responsableId;
  final DateTime? eta;
  final DateTime updatedAt;
  final bool dirty;
  const LotsProductionData(
      {required this.id,
      required this.libelle,
      required this.statut,
      required this.cible,
      required this.produit,
      this.responsableId,
      this.eta,
      required this.updatedAt,
      required this.dirty});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['libelle'] = Variable<String>(libelle);
    map['statut'] = Variable<String>(statut);
    map['cible'] = Variable<int>(cible);
    map['produit'] = Variable<int>(produit);
    if (!nullToAbsent || responsableId != null) {
      map['responsable_id'] = Variable<String>(responsableId);
    }
    if (!nullToAbsent || eta != null) {
      map['eta'] = Variable<DateTime>(eta);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['dirty'] = Variable<bool>(dirty);
    return map;
  }

  LotsProductionCompanion toCompanion(bool nullToAbsent) {
    return LotsProductionCompanion(
      id: Value(id),
      libelle: Value(libelle),
      statut: Value(statut),
      cible: Value(cible),
      produit: Value(produit),
      responsableId: responsableId == null && nullToAbsent
          ? const Value.absent()
          : Value(responsableId),
      eta: eta == null && nullToAbsent ? const Value.absent() : Value(eta),
      updatedAt: Value(updatedAt),
      dirty: Value(dirty),
    );
  }

  factory LotsProductionData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LotsProductionData(
      id: serializer.fromJson<String>(json['id']),
      libelle: serializer.fromJson<String>(json['libelle']),
      statut: serializer.fromJson<String>(json['statut']),
      cible: serializer.fromJson<int>(json['cible']),
      produit: serializer.fromJson<int>(json['produit']),
      responsableId: serializer.fromJson<String?>(json['responsableId']),
      eta: serializer.fromJson<DateTime?>(json['eta']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'libelle': serializer.toJson<String>(libelle),
      'statut': serializer.toJson<String>(statut),
      'cible': serializer.toJson<int>(cible),
      'produit': serializer.toJson<int>(produit),
      'responsableId': serializer.toJson<String?>(responsableId),
      'eta': serializer.toJson<DateTime?>(eta),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'dirty': serializer.toJson<bool>(dirty),
    };
  }

  LotsProductionData copyWith(
          {String? id,
          String? libelle,
          String? statut,
          int? cible,
          int? produit,
          Value<String?> responsableId = const Value.absent(),
          Value<DateTime?> eta = const Value.absent(),
          DateTime? updatedAt,
          bool? dirty}) =>
      LotsProductionData(
        id: id ?? this.id,
        libelle: libelle ?? this.libelle,
        statut: statut ?? this.statut,
        cible: cible ?? this.cible,
        produit: produit ?? this.produit,
        responsableId:
            responsableId.present ? responsableId.value : this.responsableId,
        eta: eta.present ? eta.value : this.eta,
        updatedAt: updatedAt ?? this.updatedAt,
        dirty: dirty ?? this.dirty,
      );
  LotsProductionData copyWithCompanion(LotsProductionCompanion data) {
    return LotsProductionData(
      id: data.id.present ? data.id.value : this.id,
      libelle: data.libelle.present ? data.libelle.value : this.libelle,
      statut: data.statut.present ? data.statut.value : this.statut,
      cible: data.cible.present ? data.cible.value : this.cible,
      produit: data.produit.present ? data.produit.value : this.produit,
      responsableId: data.responsableId.present
          ? data.responsableId.value
          : this.responsableId,
      eta: data.eta.present ? data.eta.value : this.eta,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LotsProductionData(')
          ..write('id: $id, ')
          ..write('libelle: $libelle, ')
          ..write('statut: $statut, ')
          ..write('cible: $cible, ')
          ..write('produit: $produit, ')
          ..write('responsableId: $responsableId, ')
          ..write('eta: $eta, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, libelle, statut, cible, produit,
      responsableId, eta, updatedAt, dirty);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LotsProductionData &&
          other.id == this.id &&
          other.libelle == this.libelle &&
          other.statut == this.statut &&
          other.cible == this.cible &&
          other.produit == this.produit &&
          other.responsableId == this.responsableId &&
          other.eta == this.eta &&
          other.updatedAt == this.updatedAt &&
          other.dirty == this.dirty);
}

class LotsProductionCompanion extends UpdateCompanion<LotsProductionData> {
  final Value<String> id;
  final Value<String> libelle;
  final Value<String> statut;
  final Value<int> cible;
  final Value<int> produit;
  final Value<String?> responsableId;
  final Value<DateTime?> eta;
  final Value<DateTime> updatedAt;
  final Value<bool> dirty;
  final Value<int> rowid;
  const LotsProductionCompanion({
    this.id = const Value.absent(),
    this.libelle = const Value.absent(),
    this.statut = const Value.absent(),
    this.cible = const Value.absent(),
    this.produit = const Value.absent(),
    this.responsableId = const Value.absent(),
    this.eta = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LotsProductionCompanion.insert({
    required String id,
    required String libelle,
    this.statut = const Value.absent(),
    this.cible = const Value.absent(),
    this.produit = const Value.absent(),
    this.responsableId = const Value.absent(),
    this.eta = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        libelle = Value(libelle);
  static Insertable<LotsProductionData> custom({
    Expression<String>? id,
    Expression<String>? libelle,
    Expression<String>? statut,
    Expression<int>? cible,
    Expression<int>? produit,
    Expression<String>? responsableId,
    Expression<DateTime>? eta,
    Expression<DateTime>? updatedAt,
    Expression<bool>? dirty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (libelle != null) 'libelle': libelle,
      if (statut != null) 'statut': statut,
      if (cible != null) 'cible': cible,
      if (produit != null) 'produit': produit,
      if (responsableId != null) 'responsable_id': responsableId,
      if (eta != null) 'eta': eta,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (dirty != null) 'dirty': dirty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LotsProductionCompanion copyWith(
      {Value<String>? id,
      Value<String>? libelle,
      Value<String>? statut,
      Value<int>? cible,
      Value<int>? produit,
      Value<String?>? responsableId,
      Value<DateTime?>? eta,
      Value<DateTime>? updatedAt,
      Value<bool>? dirty,
      Value<int>? rowid}) {
    return LotsProductionCompanion(
      id: id ?? this.id,
      libelle: libelle ?? this.libelle,
      statut: statut ?? this.statut,
      cible: cible ?? this.cible,
      produit: produit ?? this.produit,
      responsableId: responsableId ?? this.responsableId,
      eta: eta ?? this.eta,
      updatedAt: updatedAt ?? this.updatedAt,
      dirty: dirty ?? this.dirty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (libelle.present) {
      map['libelle'] = Variable<String>(libelle.value);
    }
    if (statut.present) {
      map['statut'] = Variable<String>(statut.value);
    }
    if (cible.present) {
      map['cible'] = Variable<int>(cible.value);
    }
    if (produit.present) {
      map['produit'] = Variable<int>(produit.value);
    }
    if (responsableId.present) {
      map['responsable_id'] = Variable<String>(responsableId.value);
    }
    if (eta.present) {
      map['eta'] = Variable<DateTime>(eta.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LotsProductionCompanion(')
          ..write('id: $id, ')
          ..write('libelle: $libelle, ')
          ..write('statut: $statut, ')
          ..write('cible: $cible, ')
          ..write('produit: $produit, ')
          ..write('responsableId: $responsableId, ')
          ..write('eta: $eta, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CanauxTable extends Canaux with TableInfo<$CanauxTable, CanauxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CanauxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nomMeta = const VerificationMeta('nom');
  @override
  late final GeneratedColumn<String> nom = GeneratedColumn<String>(
      'nom', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _iconGlyphMeta =
      const VerificationMeta('iconGlyph');
  @override
  late final GeneratedColumn<String> iconGlyph = GeneratedColumn<String>(
      'icon_glyph', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('◉'));
  static const VerificationMeta _dmMeta = const VerificationMeta('dm');
  @override
  late final GeneratedColumn<bool> dm = GeneratedColumn<bool>(
      'dm', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("dm" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _avatarInitialesMeta =
      const VerificationMeta('avatarInitiales');
  @override
  late final GeneratedColumn<String> avatarInitiales = GeneratedColumn<String>(
      'avatar_initiales', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
      'dirty', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("dirty" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns =>
      [id, nom, iconGlyph, dm, avatarInitiales, updatedAt, dirty];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'canaux';
  @override
  VerificationContext validateIntegrity(Insertable<CanauxData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nom')) {
      context.handle(
          _nomMeta, nom.isAcceptableOrUnknown(data['nom']!, _nomMeta));
    } else if (isInserting) {
      context.missing(_nomMeta);
    }
    if (data.containsKey('icon_glyph')) {
      context.handle(_iconGlyphMeta,
          iconGlyph.isAcceptableOrUnknown(data['icon_glyph']!, _iconGlyphMeta));
    }
    if (data.containsKey('dm')) {
      context.handle(_dmMeta, dm.isAcceptableOrUnknown(data['dm']!, _dmMeta));
    }
    if (data.containsKey('avatar_initiales')) {
      context.handle(
          _avatarInitialesMeta,
          avatarInitiales.isAcceptableOrUnknown(
              data['avatar_initiales']!, _avatarInitialesMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('dirty')) {
      context.handle(
          _dirtyMeta, dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CanauxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CanauxData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      nom: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nom'])!,
      iconGlyph: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}icon_glyph'])!,
      dm: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}dm'])!,
      avatarInitiales: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}avatar_initiales']),
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      dirty: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}dirty'])!,
    );
  }

  @override
  $CanauxTable createAlias(String alias) {
    return $CanauxTable(attachedDatabase, alias);
  }
}

class CanauxData extends DataClass implements Insertable<CanauxData> {
  final String id;
  final String nom;
  final String iconGlyph;
  final bool dm;
  final String? avatarInitiales;
  final DateTime updatedAt;
  final bool dirty;
  const CanauxData(
      {required this.id,
      required this.nom,
      required this.iconGlyph,
      required this.dm,
      this.avatarInitiales,
      required this.updatedAt,
      required this.dirty});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nom'] = Variable<String>(nom);
    map['icon_glyph'] = Variable<String>(iconGlyph);
    map['dm'] = Variable<bool>(dm);
    if (!nullToAbsent || avatarInitiales != null) {
      map['avatar_initiales'] = Variable<String>(avatarInitiales);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['dirty'] = Variable<bool>(dirty);
    return map;
  }

  CanauxCompanion toCompanion(bool nullToAbsent) {
    return CanauxCompanion(
      id: Value(id),
      nom: Value(nom),
      iconGlyph: Value(iconGlyph),
      dm: Value(dm),
      avatarInitiales: avatarInitiales == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarInitiales),
      updatedAt: Value(updatedAt),
      dirty: Value(dirty),
    );
  }

  factory CanauxData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CanauxData(
      id: serializer.fromJson<String>(json['id']),
      nom: serializer.fromJson<String>(json['nom']),
      iconGlyph: serializer.fromJson<String>(json['iconGlyph']),
      dm: serializer.fromJson<bool>(json['dm']),
      avatarInitiales: serializer.fromJson<String?>(json['avatarInitiales']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nom': serializer.toJson<String>(nom),
      'iconGlyph': serializer.toJson<String>(iconGlyph),
      'dm': serializer.toJson<bool>(dm),
      'avatarInitiales': serializer.toJson<String?>(avatarInitiales),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'dirty': serializer.toJson<bool>(dirty),
    };
  }

  CanauxData copyWith(
          {String? id,
          String? nom,
          String? iconGlyph,
          bool? dm,
          Value<String?> avatarInitiales = const Value.absent(),
          DateTime? updatedAt,
          bool? dirty}) =>
      CanauxData(
        id: id ?? this.id,
        nom: nom ?? this.nom,
        iconGlyph: iconGlyph ?? this.iconGlyph,
        dm: dm ?? this.dm,
        avatarInitiales: avatarInitiales.present
            ? avatarInitiales.value
            : this.avatarInitiales,
        updatedAt: updatedAt ?? this.updatedAt,
        dirty: dirty ?? this.dirty,
      );
  CanauxData copyWithCompanion(CanauxCompanion data) {
    return CanauxData(
      id: data.id.present ? data.id.value : this.id,
      nom: data.nom.present ? data.nom.value : this.nom,
      iconGlyph: data.iconGlyph.present ? data.iconGlyph.value : this.iconGlyph,
      dm: data.dm.present ? data.dm.value : this.dm,
      avatarInitiales: data.avatarInitiales.present
          ? data.avatarInitiales.value
          : this.avatarInitiales,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CanauxData(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('iconGlyph: $iconGlyph, ')
          ..write('dm: $dm, ')
          ..write('avatarInitiales: $avatarInitiales, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, nom, iconGlyph, dm, avatarInitiales, updatedAt, dirty);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CanauxData &&
          other.id == this.id &&
          other.nom == this.nom &&
          other.iconGlyph == this.iconGlyph &&
          other.dm == this.dm &&
          other.avatarInitiales == this.avatarInitiales &&
          other.updatedAt == this.updatedAt &&
          other.dirty == this.dirty);
}

class CanauxCompanion extends UpdateCompanion<CanauxData> {
  final Value<String> id;
  final Value<String> nom;
  final Value<String> iconGlyph;
  final Value<bool> dm;
  final Value<String?> avatarInitiales;
  final Value<DateTime> updatedAt;
  final Value<bool> dirty;
  final Value<int> rowid;
  const CanauxCompanion({
    this.id = const Value.absent(),
    this.nom = const Value.absent(),
    this.iconGlyph = const Value.absent(),
    this.dm = const Value.absent(),
    this.avatarInitiales = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CanauxCompanion.insert({
    required String id,
    required String nom,
    this.iconGlyph = const Value.absent(),
    this.dm = const Value.absent(),
    this.avatarInitiales = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        nom = Value(nom);
  static Insertable<CanauxData> custom({
    Expression<String>? id,
    Expression<String>? nom,
    Expression<String>? iconGlyph,
    Expression<bool>? dm,
    Expression<String>? avatarInitiales,
    Expression<DateTime>? updatedAt,
    Expression<bool>? dirty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nom != null) 'nom': nom,
      if (iconGlyph != null) 'icon_glyph': iconGlyph,
      if (dm != null) 'dm': dm,
      if (avatarInitiales != null) 'avatar_initiales': avatarInitiales,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (dirty != null) 'dirty': dirty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CanauxCompanion copyWith(
      {Value<String>? id,
      Value<String>? nom,
      Value<String>? iconGlyph,
      Value<bool>? dm,
      Value<String?>? avatarInitiales,
      Value<DateTime>? updatedAt,
      Value<bool>? dirty,
      Value<int>? rowid}) {
    return CanauxCompanion(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      iconGlyph: iconGlyph ?? this.iconGlyph,
      dm: dm ?? this.dm,
      avatarInitiales: avatarInitiales ?? this.avatarInitiales,
      updatedAt: updatedAt ?? this.updatedAt,
      dirty: dirty ?? this.dirty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nom.present) {
      map['nom'] = Variable<String>(nom.value);
    }
    if (iconGlyph.present) {
      map['icon_glyph'] = Variable<String>(iconGlyph.value);
    }
    if (dm.present) {
      map['dm'] = Variable<bool>(dm.value);
    }
    if (avatarInitiales.present) {
      map['avatar_initiales'] = Variable<String>(avatarInitiales.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CanauxCompanion(')
          ..write('id: $id, ')
          ..write('nom: $nom, ')
          ..write('iconGlyph: $iconGlyph, ')
          ..write('dm: $dm, ')
          ..write('avatarInitiales: $avatarInitiales, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MessagesChatTable extends MessagesChat
    with TableInfo<$MessagesChatTable, MessagesChatData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessagesChatTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _canalIdMeta =
      const VerificationMeta('canalId');
  @override
  late final GeneratedColumn<String> canalId = GeneratedColumn<String>(
      'canal_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _auteurMeta = const VerificationMeta('auteur');
  @override
  late final GeneratedColumn<String> auteur = GeneratedColumn<String>(
      'auteur', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _texteMeta = const VerificationMeta('texte');
  @override
  late final GeneratedColumn<String> texte = GeneratedColumn<String>(
      'texte', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _envoyeLeMeta =
      const VerificationMeta('envoyeLe');
  @override
  late final GeneratedColumn<DateTime> envoyeLe = GeneratedColumn<DateTime>(
      'envoye_le', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _deMoiMeta = const VerificationMeta('deMoi');
  @override
  late final GeneratedColumn<bool> deMoi = GeneratedColumn<bool>(
      'de_moi', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("de_moi" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _luMeta = const VerificationMeta('lu');
  @override
  late final GeneratedColumn<bool> lu = GeneratedColumn<bool>(
      'lu', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("lu" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns =>
      [id, canalId, auteur, texte, envoyeLe, deMoi, lu];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'messages_chat';
  @override
  VerificationContext validateIntegrity(Insertable<MessagesChatData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('canal_id')) {
      context.handle(_canalIdMeta,
          canalId.isAcceptableOrUnknown(data['canal_id']!, _canalIdMeta));
    } else if (isInserting) {
      context.missing(_canalIdMeta);
    }
    if (data.containsKey('auteur')) {
      context.handle(_auteurMeta,
          auteur.isAcceptableOrUnknown(data['auteur']!, _auteurMeta));
    } else if (isInserting) {
      context.missing(_auteurMeta);
    }
    if (data.containsKey('texte')) {
      context.handle(
          _texteMeta, texte.isAcceptableOrUnknown(data['texte']!, _texteMeta));
    } else if (isInserting) {
      context.missing(_texteMeta);
    }
    if (data.containsKey('envoye_le')) {
      context.handle(_envoyeLeMeta,
          envoyeLe.isAcceptableOrUnknown(data['envoye_le']!, _envoyeLeMeta));
    }
    if (data.containsKey('de_moi')) {
      context.handle(
          _deMoiMeta, deMoi.isAcceptableOrUnknown(data['de_moi']!, _deMoiMeta));
    }
    if (data.containsKey('lu')) {
      context.handle(_luMeta, lu.isAcceptableOrUnknown(data['lu']!, _luMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MessagesChatData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MessagesChatData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      canalId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}canal_id'])!,
      auteur: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}auteur'])!,
      texte: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}texte'])!,
      envoyeLe: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}envoye_le'])!,
      deMoi: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}de_moi'])!,
      lu: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}lu'])!,
    );
  }

  @override
  $MessagesChatTable createAlias(String alias) {
    return $MessagesChatTable(attachedDatabase, alias);
  }
}

class MessagesChatData extends DataClass
    implements Insertable<MessagesChatData> {
  final String id;
  final String canalId;
  final String auteur;
  final String texte;
  final DateTime envoyeLe;
  final bool deMoi;
  final bool lu;
  const MessagesChatData(
      {required this.id,
      required this.canalId,
      required this.auteur,
      required this.texte,
      required this.envoyeLe,
      required this.deMoi,
      required this.lu});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['canal_id'] = Variable<String>(canalId);
    map['auteur'] = Variable<String>(auteur);
    map['texte'] = Variable<String>(texte);
    map['envoye_le'] = Variable<DateTime>(envoyeLe);
    map['de_moi'] = Variable<bool>(deMoi);
    map['lu'] = Variable<bool>(lu);
    return map;
  }

  MessagesChatCompanion toCompanion(bool nullToAbsent) {
    return MessagesChatCompanion(
      id: Value(id),
      canalId: Value(canalId),
      auteur: Value(auteur),
      texte: Value(texte),
      envoyeLe: Value(envoyeLe),
      deMoi: Value(deMoi),
      lu: Value(lu),
    );
  }

  factory MessagesChatData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MessagesChatData(
      id: serializer.fromJson<String>(json['id']),
      canalId: serializer.fromJson<String>(json['canalId']),
      auteur: serializer.fromJson<String>(json['auteur']),
      texte: serializer.fromJson<String>(json['texte']),
      envoyeLe: serializer.fromJson<DateTime>(json['envoyeLe']),
      deMoi: serializer.fromJson<bool>(json['deMoi']),
      lu: serializer.fromJson<bool>(json['lu']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'canalId': serializer.toJson<String>(canalId),
      'auteur': serializer.toJson<String>(auteur),
      'texte': serializer.toJson<String>(texte),
      'envoyeLe': serializer.toJson<DateTime>(envoyeLe),
      'deMoi': serializer.toJson<bool>(deMoi),
      'lu': serializer.toJson<bool>(lu),
    };
  }

  MessagesChatData copyWith(
          {String? id,
          String? canalId,
          String? auteur,
          String? texte,
          DateTime? envoyeLe,
          bool? deMoi,
          bool? lu}) =>
      MessagesChatData(
        id: id ?? this.id,
        canalId: canalId ?? this.canalId,
        auteur: auteur ?? this.auteur,
        texte: texte ?? this.texte,
        envoyeLe: envoyeLe ?? this.envoyeLe,
        deMoi: deMoi ?? this.deMoi,
        lu: lu ?? this.lu,
      );
  MessagesChatData copyWithCompanion(MessagesChatCompanion data) {
    return MessagesChatData(
      id: data.id.present ? data.id.value : this.id,
      canalId: data.canalId.present ? data.canalId.value : this.canalId,
      auteur: data.auteur.present ? data.auteur.value : this.auteur,
      texte: data.texte.present ? data.texte.value : this.texte,
      envoyeLe: data.envoyeLe.present ? data.envoyeLe.value : this.envoyeLe,
      deMoi: data.deMoi.present ? data.deMoi.value : this.deMoi,
      lu: data.lu.present ? data.lu.value : this.lu,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MessagesChatData(')
          ..write('id: $id, ')
          ..write('canalId: $canalId, ')
          ..write('auteur: $auteur, ')
          ..write('texte: $texte, ')
          ..write('envoyeLe: $envoyeLe, ')
          ..write('deMoi: $deMoi, ')
          ..write('lu: $lu')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, canalId, auteur, texte, envoyeLe, deMoi, lu);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MessagesChatData &&
          other.id == this.id &&
          other.canalId == this.canalId &&
          other.auteur == this.auteur &&
          other.texte == this.texte &&
          other.envoyeLe == this.envoyeLe &&
          other.deMoi == this.deMoi &&
          other.lu == this.lu);
}

class MessagesChatCompanion extends UpdateCompanion<MessagesChatData> {
  final Value<String> id;
  final Value<String> canalId;
  final Value<String> auteur;
  final Value<String> texte;
  final Value<DateTime> envoyeLe;
  final Value<bool> deMoi;
  final Value<bool> lu;
  final Value<int> rowid;
  const MessagesChatCompanion({
    this.id = const Value.absent(),
    this.canalId = const Value.absent(),
    this.auteur = const Value.absent(),
    this.texte = const Value.absent(),
    this.envoyeLe = const Value.absent(),
    this.deMoi = const Value.absent(),
    this.lu = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MessagesChatCompanion.insert({
    required String id,
    required String canalId,
    required String auteur,
    required String texte,
    this.envoyeLe = const Value.absent(),
    this.deMoi = const Value.absent(),
    this.lu = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        canalId = Value(canalId),
        auteur = Value(auteur),
        texte = Value(texte);
  static Insertable<MessagesChatData> custom({
    Expression<String>? id,
    Expression<String>? canalId,
    Expression<String>? auteur,
    Expression<String>? texte,
    Expression<DateTime>? envoyeLe,
    Expression<bool>? deMoi,
    Expression<bool>? lu,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (canalId != null) 'canal_id': canalId,
      if (auteur != null) 'auteur': auteur,
      if (texte != null) 'texte': texte,
      if (envoyeLe != null) 'envoye_le': envoyeLe,
      if (deMoi != null) 'de_moi': deMoi,
      if (lu != null) 'lu': lu,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MessagesChatCompanion copyWith(
      {Value<String>? id,
      Value<String>? canalId,
      Value<String>? auteur,
      Value<String>? texte,
      Value<DateTime>? envoyeLe,
      Value<bool>? deMoi,
      Value<bool>? lu,
      Value<int>? rowid}) {
    return MessagesChatCompanion(
      id: id ?? this.id,
      canalId: canalId ?? this.canalId,
      auteur: auteur ?? this.auteur,
      texte: texte ?? this.texte,
      envoyeLe: envoyeLe ?? this.envoyeLe,
      deMoi: deMoi ?? this.deMoi,
      lu: lu ?? this.lu,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (canalId.present) {
      map['canal_id'] = Variable<String>(canalId.value);
    }
    if (auteur.present) {
      map['auteur'] = Variable<String>(auteur.value);
    }
    if (texte.present) {
      map['texte'] = Variable<String>(texte.value);
    }
    if (envoyeLe.present) {
      map['envoye_le'] = Variable<DateTime>(envoyeLe.value);
    }
    if (deMoi.present) {
      map['de_moi'] = Variable<bool>(deMoi.value);
    }
    if (lu.present) {
      map['lu'] = Variable<bool>(lu.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessagesChatCompanion(')
          ..write('id: $id, ')
          ..write('canalId: $canalId, ')
          ..write('auteur: $auteur, ')
          ..write('texte: $texte, ')
          ..write('envoyeLe: $envoyeLe, ')
          ..write('deMoi: $deMoi, ')
          ..write('lu: $lu, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationsTable extends Notifications
    with TableInfo<$NotificationsTable, Notification> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _genreMeta = const VerificationMeta('genre');
  @override
  late final GeneratedColumn<String> genre = GeneratedColumn<String>(
      'genre', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _titreMeta = const VerificationMeta('titre');
  @override
  late final GeneratedColumn<String> titre = GeneratedColumn<String>(
      'titre', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _sousTitreMeta =
      const VerificationMeta('sousTitre');
  @override
  late final GeneratedColumn<String> sousTitre = GeneratedColumn<String>(
      'sous_titre', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
      'tag', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _luMeta = const VerificationMeta('lu');
  @override
  late final GeneratedColumn<bool> lu = GeneratedColumn<bool>(
      'lu', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("lu" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _leMeta = const VerificationMeta('le');
  @override
  late final GeneratedColumn<DateTime> le = GeneratedColumn<DateTime>(
      'le', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, genre, titre, sousTitre, tag, lu, le];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notifications';
  @override
  VerificationContext validateIntegrity(Insertable<Notification> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('genre')) {
      context.handle(
          _genreMeta, genre.isAcceptableOrUnknown(data['genre']!, _genreMeta));
    } else if (isInserting) {
      context.missing(_genreMeta);
    }
    if (data.containsKey('titre')) {
      context.handle(
          _titreMeta, titre.isAcceptableOrUnknown(data['titre']!, _titreMeta));
    } else if (isInserting) {
      context.missing(_titreMeta);
    }
    if (data.containsKey('sous_titre')) {
      context.handle(_sousTitreMeta,
          sousTitre.isAcceptableOrUnknown(data['sous_titre']!, _sousTitreMeta));
    }
    if (data.containsKey('tag')) {
      context.handle(
          _tagMeta, tag.isAcceptableOrUnknown(data['tag']!, _tagMeta));
    }
    if (data.containsKey('lu')) {
      context.handle(_luMeta, lu.isAcceptableOrUnknown(data['lu']!, _luMeta));
    }
    if (data.containsKey('le')) {
      context.handle(_leMeta, le.isAcceptableOrUnknown(data['le']!, _leMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Notification map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Notification(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      genre: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}genre'])!,
      titre: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}titre'])!,
      sousTitre: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sous_titre']),
      tag: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tag']),
      lu: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}lu'])!,
      le: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}le'])!,
    );
  }

  @override
  $NotificationsTable createAlias(String alias) {
    return $NotificationsTable(attachedDatabase, alias);
  }
}

class Notification extends DataClass implements Insertable<Notification> {
  final String id;
  final String genre;
  final String titre;
  final String? sousTitre;
  final String? tag;
  final bool lu;
  final DateTime le;
  const Notification(
      {required this.id,
      required this.genre,
      required this.titre,
      this.sousTitre,
      this.tag,
      required this.lu,
      required this.le});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['genre'] = Variable<String>(genre);
    map['titre'] = Variable<String>(titre);
    if (!nullToAbsent || sousTitre != null) {
      map['sous_titre'] = Variable<String>(sousTitre);
    }
    if (!nullToAbsent || tag != null) {
      map['tag'] = Variable<String>(tag);
    }
    map['lu'] = Variable<bool>(lu);
    map['le'] = Variable<DateTime>(le);
    return map;
  }

  NotificationsCompanion toCompanion(bool nullToAbsent) {
    return NotificationsCompanion(
      id: Value(id),
      genre: Value(genre),
      titre: Value(titre),
      sousTitre: sousTitre == null && nullToAbsent
          ? const Value.absent()
          : Value(sousTitre),
      tag: tag == null && nullToAbsent ? const Value.absent() : Value(tag),
      lu: Value(lu),
      le: Value(le),
    );
  }

  factory Notification.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Notification(
      id: serializer.fromJson<String>(json['id']),
      genre: serializer.fromJson<String>(json['genre']),
      titre: serializer.fromJson<String>(json['titre']),
      sousTitre: serializer.fromJson<String?>(json['sousTitre']),
      tag: serializer.fromJson<String?>(json['tag']),
      lu: serializer.fromJson<bool>(json['lu']),
      le: serializer.fromJson<DateTime>(json['le']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'genre': serializer.toJson<String>(genre),
      'titre': serializer.toJson<String>(titre),
      'sousTitre': serializer.toJson<String?>(sousTitre),
      'tag': serializer.toJson<String?>(tag),
      'lu': serializer.toJson<bool>(lu),
      'le': serializer.toJson<DateTime>(le),
    };
  }

  Notification copyWith(
          {String? id,
          String? genre,
          String? titre,
          Value<String?> sousTitre = const Value.absent(),
          Value<String?> tag = const Value.absent(),
          bool? lu,
          DateTime? le}) =>
      Notification(
        id: id ?? this.id,
        genre: genre ?? this.genre,
        titre: titre ?? this.titre,
        sousTitre: sousTitre.present ? sousTitre.value : this.sousTitre,
        tag: tag.present ? tag.value : this.tag,
        lu: lu ?? this.lu,
        le: le ?? this.le,
      );
  Notification copyWithCompanion(NotificationsCompanion data) {
    return Notification(
      id: data.id.present ? data.id.value : this.id,
      genre: data.genre.present ? data.genre.value : this.genre,
      titre: data.titre.present ? data.titre.value : this.titre,
      sousTitre: data.sousTitre.present ? data.sousTitre.value : this.sousTitre,
      tag: data.tag.present ? data.tag.value : this.tag,
      lu: data.lu.present ? data.lu.value : this.lu,
      le: data.le.present ? data.le.value : this.le,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Notification(')
          ..write('id: $id, ')
          ..write('genre: $genre, ')
          ..write('titre: $titre, ')
          ..write('sousTitre: $sousTitre, ')
          ..write('tag: $tag, ')
          ..write('lu: $lu, ')
          ..write('le: $le')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, genre, titre, sousTitre, tag, lu, le);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Notification &&
          other.id == this.id &&
          other.genre == this.genre &&
          other.titre == this.titre &&
          other.sousTitre == this.sousTitre &&
          other.tag == this.tag &&
          other.lu == this.lu &&
          other.le == this.le);
}

class NotificationsCompanion extends UpdateCompanion<Notification> {
  final Value<String> id;
  final Value<String> genre;
  final Value<String> titre;
  final Value<String?> sousTitre;
  final Value<String?> tag;
  final Value<bool> lu;
  final Value<DateTime> le;
  final Value<int> rowid;
  const NotificationsCompanion({
    this.id = const Value.absent(),
    this.genre = const Value.absent(),
    this.titre = const Value.absent(),
    this.sousTitre = const Value.absent(),
    this.tag = const Value.absent(),
    this.lu = const Value.absent(),
    this.le = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationsCompanion.insert({
    required String id,
    required String genre,
    required String titre,
    this.sousTitre = const Value.absent(),
    this.tag = const Value.absent(),
    this.lu = const Value.absent(),
    this.le = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        genre = Value(genre),
        titre = Value(titre);
  static Insertable<Notification> custom({
    Expression<String>? id,
    Expression<String>? genre,
    Expression<String>? titre,
    Expression<String>? sousTitre,
    Expression<String>? tag,
    Expression<bool>? lu,
    Expression<DateTime>? le,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (genre != null) 'genre': genre,
      if (titre != null) 'titre': titre,
      if (sousTitre != null) 'sous_titre': sousTitre,
      if (tag != null) 'tag': tag,
      if (lu != null) 'lu': lu,
      if (le != null) 'le': le,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationsCompanion copyWith(
      {Value<String>? id,
      Value<String>? genre,
      Value<String>? titre,
      Value<String?>? sousTitre,
      Value<String?>? tag,
      Value<bool>? lu,
      Value<DateTime>? le,
      Value<int>? rowid}) {
    return NotificationsCompanion(
      id: id ?? this.id,
      genre: genre ?? this.genre,
      titre: titre ?? this.titre,
      sousTitre: sousTitre ?? this.sousTitre,
      tag: tag ?? this.tag,
      lu: lu ?? this.lu,
      le: le ?? this.le,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (genre.present) {
      map['genre'] = Variable<String>(genre.value);
    }
    if (titre.present) {
      map['titre'] = Variable<String>(titre.value);
    }
    if (sousTitre.present) {
      map['sous_titre'] = Variable<String>(sousTitre.value);
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (lu.present) {
      map['lu'] = Variable<bool>(lu.value);
    }
    if (le.present) {
      map['le'] = Variable<DateTime>(le.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationsCompanion(')
          ..write('id: $id, ')
          ..write('genre: $genre, ')
          ..write('titre: $titre, ')
          ..write('sousTitre: $sousTitre, ')
          ..write('tag: $tag, ')
          ..write('lu: $lu, ')
          ..write('le: $le, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TypeItemsTable extends TypeItems
    with TableInfo<$TypeItemsTable, TypeItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TypeItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categorieMeta =
      const VerificationMeta('categorie');
  @override
  late final GeneratedColumn<String> categorie = GeneratedColumn<String>(
      'categorie', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valeurMeta = const VerificationMeta('valeur');
  @override
  late final GeneratedColumn<String> valeur = GeneratedColumn<String>(
      'valeur', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _libelleMeta =
      const VerificationMeta('libelle');
  @override
  late final GeneratedColumn<String> libelle = GeneratedColumn<String>(
      'libelle', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _couleurMeta =
      const VerificationMeta('couleur');
  @override
  late final GeneratedColumn<String> couleur = GeneratedColumn<String>(
      'couleur', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _ordreMeta = const VerificationMeta('ordre');
  @override
  late final GeneratedColumn<int> ordre = GeneratedColumn<int>(
      'ordre', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _actifMeta = const VerificationMeta('actif');
  @override
  late final GeneratedColumn<bool> actif = GeneratedColumn<bool>(
      'actif', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("actif" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _dirtyMeta = const VerificationMeta('dirty');
  @override
  late final GeneratedColumn<bool> dirty = GeneratedColumn<bool>(
      'dirty', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("dirty" IN (0, 1))'),
      defaultValue: const Constant(true));
  @override
  List<GeneratedColumn> get $columns =>
      [id, categorie, valeur, libelle, couleur, ordre, actif, updatedAt, dirty];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'type_items';
  @override
  VerificationContext validateIntegrity(Insertable<TypeItem> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('categorie')) {
      context.handle(_categorieMeta,
          categorie.isAcceptableOrUnknown(data['categorie']!, _categorieMeta));
    } else if (isInserting) {
      context.missing(_categorieMeta);
    }
    if (data.containsKey('valeur')) {
      context.handle(_valeurMeta,
          valeur.isAcceptableOrUnknown(data['valeur']!, _valeurMeta));
    } else if (isInserting) {
      context.missing(_valeurMeta);
    }
    if (data.containsKey('libelle')) {
      context.handle(_libelleMeta,
          libelle.isAcceptableOrUnknown(data['libelle']!, _libelleMeta));
    } else if (isInserting) {
      context.missing(_libelleMeta);
    }
    if (data.containsKey('couleur')) {
      context.handle(_couleurMeta,
          couleur.isAcceptableOrUnknown(data['couleur']!, _couleurMeta));
    }
    if (data.containsKey('ordre')) {
      context.handle(
          _ordreMeta, ordre.isAcceptableOrUnknown(data['ordre']!, _ordreMeta));
    }
    if (data.containsKey('actif')) {
      context.handle(
          _actifMeta, actif.isAcceptableOrUnknown(data['actif']!, _actifMeta));
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('dirty')) {
      context.handle(
          _dirtyMeta, dirty.isAcceptableOrUnknown(data['dirty']!, _dirtyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {categorie, valeur},
      ];
  @override
  TypeItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TypeItem(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      categorie: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}categorie'])!,
      valeur: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}valeur'])!,
      libelle: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}libelle'])!,
      couleur: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}couleur']),
      ordre: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}ordre'])!,
      actif: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}actif'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}updated_at'])!,
      dirty: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}dirty'])!,
    );
  }

  @override
  $TypeItemsTable createAlias(String alias) {
    return $TypeItemsTable(attachedDatabase, alias);
  }
}

class TypeItem extends DataClass implements Insertable<TypeItem> {
  final String id;
  final String categorie;
  final String valeur;
  final String libelle;
  final String? couleur;
  final int ordre;
  final bool actif;
  final DateTime updatedAt;
  final bool dirty;
  const TypeItem(
      {required this.id,
      required this.categorie,
      required this.valeur,
      required this.libelle,
      this.couleur,
      required this.ordre,
      required this.actif,
      required this.updatedAt,
      required this.dirty});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['categorie'] = Variable<String>(categorie);
    map['valeur'] = Variable<String>(valeur);
    map['libelle'] = Variable<String>(libelle);
    if (!nullToAbsent || couleur != null) {
      map['couleur'] = Variable<String>(couleur);
    }
    map['ordre'] = Variable<int>(ordre);
    map['actif'] = Variable<bool>(actif);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['dirty'] = Variable<bool>(dirty);
    return map;
  }

  TypeItemsCompanion toCompanion(bool nullToAbsent) {
    return TypeItemsCompanion(
      id: Value(id),
      categorie: Value(categorie),
      valeur: Value(valeur),
      libelle: Value(libelle),
      couleur: couleur == null && nullToAbsent
          ? const Value.absent()
          : Value(couleur),
      ordre: Value(ordre),
      actif: Value(actif),
      updatedAt: Value(updatedAt),
      dirty: Value(dirty),
    );
  }

  factory TypeItem.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TypeItem(
      id: serializer.fromJson<String>(json['id']),
      categorie: serializer.fromJson<String>(json['categorie']),
      valeur: serializer.fromJson<String>(json['valeur']),
      libelle: serializer.fromJson<String>(json['libelle']),
      couleur: serializer.fromJson<String?>(json['couleur']),
      ordre: serializer.fromJson<int>(json['ordre']),
      actif: serializer.fromJson<bool>(json['actif']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      dirty: serializer.fromJson<bool>(json['dirty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'categorie': serializer.toJson<String>(categorie),
      'valeur': serializer.toJson<String>(valeur),
      'libelle': serializer.toJson<String>(libelle),
      'couleur': serializer.toJson<String?>(couleur),
      'ordre': serializer.toJson<int>(ordre),
      'actif': serializer.toJson<bool>(actif),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'dirty': serializer.toJson<bool>(dirty),
    };
  }

  TypeItem copyWith(
          {String? id,
          String? categorie,
          String? valeur,
          String? libelle,
          Value<String?> couleur = const Value.absent(),
          int? ordre,
          bool? actif,
          DateTime? updatedAt,
          bool? dirty}) =>
      TypeItem(
        id: id ?? this.id,
        categorie: categorie ?? this.categorie,
        valeur: valeur ?? this.valeur,
        libelle: libelle ?? this.libelle,
        couleur: couleur.present ? couleur.value : this.couleur,
        ordre: ordre ?? this.ordre,
        actif: actif ?? this.actif,
        updatedAt: updatedAt ?? this.updatedAt,
        dirty: dirty ?? this.dirty,
      );
  TypeItem copyWithCompanion(TypeItemsCompanion data) {
    return TypeItem(
      id: data.id.present ? data.id.value : this.id,
      categorie: data.categorie.present ? data.categorie.value : this.categorie,
      valeur: data.valeur.present ? data.valeur.value : this.valeur,
      libelle: data.libelle.present ? data.libelle.value : this.libelle,
      couleur: data.couleur.present ? data.couleur.value : this.couleur,
      ordre: data.ordre.present ? data.ordre.value : this.ordre,
      actif: data.actif.present ? data.actif.value : this.actif,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      dirty: data.dirty.present ? data.dirty.value : this.dirty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TypeItem(')
          ..write('id: $id, ')
          ..write('categorie: $categorie, ')
          ..write('valeur: $valeur, ')
          ..write('libelle: $libelle, ')
          ..write('couleur: $couleur, ')
          ..write('ordre: $ordre, ')
          ..write('actif: $actif, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, categorie, valeur, libelle, couleur, ordre, actif, updatedAt, dirty);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TypeItem &&
          other.id == this.id &&
          other.categorie == this.categorie &&
          other.valeur == this.valeur &&
          other.libelle == this.libelle &&
          other.couleur == this.couleur &&
          other.ordre == this.ordre &&
          other.actif == this.actif &&
          other.updatedAt == this.updatedAt &&
          other.dirty == this.dirty);
}

class TypeItemsCompanion extends UpdateCompanion<TypeItem> {
  final Value<String> id;
  final Value<String> categorie;
  final Value<String> valeur;
  final Value<String> libelle;
  final Value<String?> couleur;
  final Value<int> ordre;
  final Value<bool> actif;
  final Value<DateTime> updatedAt;
  final Value<bool> dirty;
  final Value<int> rowid;
  const TypeItemsCompanion({
    this.id = const Value.absent(),
    this.categorie = const Value.absent(),
    this.valeur = const Value.absent(),
    this.libelle = const Value.absent(),
    this.couleur = const Value.absent(),
    this.ordre = const Value.absent(),
    this.actif = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TypeItemsCompanion.insert({
    required String id,
    required String categorie,
    required String valeur,
    required String libelle,
    this.couleur = const Value.absent(),
    this.ordre = const Value.absent(),
    this.actif = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.dirty = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        categorie = Value(categorie),
        valeur = Value(valeur),
        libelle = Value(libelle);
  static Insertable<TypeItem> custom({
    Expression<String>? id,
    Expression<String>? categorie,
    Expression<String>? valeur,
    Expression<String>? libelle,
    Expression<String>? couleur,
    Expression<int>? ordre,
    Expression<bool>? actif,
    Expression<DateTime>? updatedAt,
    Expression<bool>? dirty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categorie != null) 'categorie': categorie,
      if (valeur != null) 'valeur': valeur,
      if (libelle != null) 'libelle': libelle,
      if (couleur != null) 'couleur': couleur,
      if (ordre != null) 'ordre': ordre,
      if (actif != null) 'actif': actif,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (dirty != null) 'dirty': dirty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TypeItemsCompanion copyWith(
      {Value<String>? id,
      Value<String>? categorie,
      Value<String>? valeur,
      Value<String>? libelle,
      Value<String?>? couleur,
      Value<int>? ordre,
      Value<bool>? actif,
      Value<DateTime>? updatedAt,
      Value<bool>? dirty,
      Value<int>? rowid}) {
    return TypeItemsCompanion(
      id: id ?? this.id,
      categorie: categorie ?? this.categorie,
      valeur: valeur ?? this.valeur,
      libelle: libelle ?? this.libelle,
      couleur: couleur ?? this.couleur,
      ordre: ordre ?? this.ordre,
      actif: actif ?? this.actif,
      updatedAt: updatedAt ?? this.updatedAt,
      dirty: dirty ?? this.dirty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (categorie.present) {
      map['categorie'] = Variable<String>(categorie.value);
    }
    if (valeur.present) {
      map['valeur'] = Variable<String>(valeur.value);
    }
    if (libelle.present) {
      map['libelle'] = Variable<String>(libelle.value);
    }
    if (couleur.present) {
      map['couleur'] = Variable<String>(couleur.value);
    }
    if (ordre.present) {
      map['ordre'] = Variable<int>(ordre.value);
    }
    if (actif.present) {
      map['actif'] = Variable<bool>(actif.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (dirty.present) {
      map['dirty'] = Variable<bool>(dirty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TypeItemsCompanion(')
          ..write('id: $id, ')
          ..write('categorie: $categorie, ')
          ..write('valeur: $valeur, ')
          ..write('libelle: $libelle, ')
          ..write('couleur: $couleur, ')
          ..write('ordre: $ordre, ')
          ..write('actif: $actif, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('dirty: $dirty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _entiteMeta = const VerificationMeta('entite');
  @override
  late final GeneratedColumn<String> entite = GeneratedColumn<String>(
      'entite', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entiteIdMeta =
      const VerificationMeta('entiteId');
  @override
  late final GeneratedColumn<String> entiteId = GeneratedColumn<String>(
      'entite_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _operationMeta =
      const VerificationMeta('operation');
  @override
  late final GeneratedColumn<String> operation = GeneratedColumn<String>(
      'operation', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _enqueuedAtMeta =
      const VerificationMeta('enqueuedAt');
  @override
  late final GeneratedColumn<DateTime> enqueuedAt = GeneratedColumn<DateTime>(
      'enqueued_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  static const VerificationMeta _tentativesMeta =
      const VerificationMeta('tentatives');
  @override
  late final GeneratedColumn<int> tentatives = GeneratedColumn<int>(
      'tentatives', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _prochaineTentativeMeta =
      const VerificationMeta('prochaineTentative');
  @override
  late final GeneratedColumn<DateTime> prochaineTentative =
      GeneratedColumn<DateTime>('prochaine_tentative', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _derniereErreurMeta =
      const VerificationMeta('derniereErreur');
  @override
  late final GeneratedColumn<String> derniereErreur = GeneratedColumn<String>(
      'derniere_erreur', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        entite,
        entiteId,
        operation,
        payloadJson,
        enqueuedAt,
        tentatives,
        prochaineTentative,
        derniereErreur
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(Insertable<OutboxData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('entite')) {
      context.handle(_entiteMeta,
          entite.isAcceptableOrUnknown(data['entite']!, _entiteMeta));
    } else if (isInserting) {
      context.missing(_entiteMeta);
    }
    if (data.containsKey('entite_id')) {
      context.handle(_entiteIdMeta,
          entiteId.isAcceptableOrUnknown(data['entite_id']!, _entiteIdMeta));
    } else if (isInserting) {
      context.missing(_entiteIdMeta);
    }
    if (data.containsKey('operation')) {
      context.handle(_operationMeta,
          operation.isAcceptableOrUnknown(data['operation']!, _operationMeta));
    } else if (isInserting) {
      context.missing(_operationMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('enqueued_at')) {
      context.handle(
          _enqueuedAtMeta,
          enqueuedAt.isAcceptableOrUnknown(
              data['enqueued_at']!, _enqueuedAtMeta));
    }
    if (data.containsKey('tentatives')) {
      context.handle(
          _tentativesMeta,
          tentatives.isAcceptableOrUnknown(
              data['tentatives']!, _tentativesMeta));
    }
    if (data.containsKey('prochaine_tentative')) {
      context.handle(
          _prochaineTentativeMeta,
          prochaineTentative.isAcceptableOrUnknown(
              data['prochaine_tentative']!, _prochaineTentativeMeta));
    }
    if (data.containsKey('derniere_erreur')) {
      context.handle(
          _derniereErreurMeta,
          derniereErreur.isAcceptableOrUnknown(
              data['derniere_erreur']!, _derniereErreurMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      entite: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entite'])!,
      entiteId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entite_id'])!,
      operation: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}operation'])!,
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      enqueuedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}enqueued_at'])!,
      tentatives: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}tentatives'])!,
      prochaineTentative: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}prochaine_tentative']),
      derniereErreur: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}derniere_erreur']),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxData extends DataClass implements Insertable<OutboxData> {
  final int id;
  final String entite;
  final String entiteId;
  final String operation;
  final String payloadJson;
  final DateTime enqueuedAt;
  final int tentatives;
  final DateTime? prochaineTentative;
  final String? derniereErreur;
  const OutboxData(
      {required this.id,
      required this.entite,
      required this.entiteId,
      required this.operation,
      required this.payloadJson,
      required this.enqueuedAt,
      required this.tentatives,
      this.prochaineTentative,
      this.derniereErreur});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['entite'] = Variable<String>(entite);
    map['entite_id'] = Variable<String>(entiteId);
    map['operation'] = Variable<String>(operation);
    map['payload_json'] = Variable<String>(payloadJson);
    map['enqueued_at'] = Variable<DateTime>(enqueuedAt);
    map['tentatives'] = Variable<int>(tentatives);
    if (!nullToAbsent || prochaineTentative != null) {
      map['prochaine_tentative'] = Variable<DateTime>(prochaineTentative);
    }
    if (!nullToAbsent || derniereErreur != null) {
      map['derniere_erreur'] = Variable<String>(derniereErreur);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      id: Value(id),
      entite: Value(entite),
      entiteId: Value(entiteId),
      operation: Value(operation),
      payloadJson: Value(payloadJson),
      enqueuedAt: Value(enqueuedAt),
      tentatives: Value(tentatives),
      prochaineTentative: prochaineTentative == null && nullToAbsent
          ? const Value.absent()
          : Value(prochaineTentative),
      derniereErreur: derniereErreur == null && nullToAbsent
          ? const Value.absent()
          : Value(derniereErreur),
    );
  }

  factory OutboxData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxData(
      id: serializer.fromJson<int>(json['id']),
      entite: serializer.fromJson<String>(json['entite']),
      entiteId: serializer.fromJson<String>(json['entiteId']),
      operation: serializer.fromJson<String>(json['operation']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      enqueuedAt: serializer.fromJson<DateTime>(json['enqueuedAt']),
      tentatives: serializer.fromJson<int>(json['tentatives']),
      prochaineTentative:
          serializer.fromJson<DateTime?>(json['prochaineTentative']),
      derniereErreur: serializer.fromJson<String?>(json['derniereErreur']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'entite': serializer.toJson<String>(entite),
      'entiteId': serializer.toJson<String>(entiteId),
      'operation': serializer.toJson<String>(operation),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'enqueuedAt': serializer.toJson<DateTime>(enqueuedAt),
      'tentatives': serializer.toJson<int>(tentatives),
      'prochaineTentative': serializer.toJson<DateTime?>(prochaineTentative),
      'derniereErreur': serializer.toJson<String?>(derniereErreur),
    };
  }

  OutboxData copyWith(
          {int? id,
          String? entite,
          String? entiteId,
          String? operation,
          String? payloadJson,
          DateTime? enqueuedAt,
          int? tentatives,
          Value<DateTime?> prochaineTentative = const Value.absent(),
          Value<String?> derniereErreur = const Value.absent()}) =>
      OutboxData(
        id: id ?? this.id,
        entite: entite ?? this.entite,
        entiteId: entiteId ?? this.entiteId,
        operation: operation ?? this.operation,
        payloadJson: payloadJson ?? this.payloadJson,
        enqueuedAt: enqueuedAt ?? this.enqueuedAt,
        tentatives: tentatives ?? this.tentatives,
        prochaineTentative: prochaineTentative.present
            ? prochaineTentative.value
            : this.prochaineTentative,
        derniereErreur:
            derniereErreur.present ? derniereErreur.value : this.derniereErreur,
      );
  OutboxData copyWithCompanion(OutboxCompanion data) {
    return OutboxData(
      id: data.id.present ? data.id.value : this.id,
      entite: data.entite.present ? data.entite.value : this.entite,
      entiteId: data.entiteId.present ? data.entiteId.value : this.entiteId,
      operation: data.operation.present ? data.operation.value : this.operation,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      enqueuedAt:
          data.enqueuedAt.present ? data.enqueuedAt.value : this.enqueuedAt,
      tentatives:
          data.tentatives.present ? data.tentatives.value : this.tentatives,
      prochaineTentative: data.prochaineTentative.present
          ? data.prochaineTentative.value
          : this.prochaineTentative,
      derniereErreur: data.derniereErreur.present
          ? data.derniereErreur.value
          : this.derniereErreur,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxData(')
          ..write('id: $id, ')
          ..write('entite: $entite, ')
          ..write('entiteId: $entiteId, ')
          ..write('operation: $operation, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('enqueuedAt: $enqueuedAt, ')
          ..write('tentatives: $tentatives, ')
          ..write('prochaineTentative: $prochaineTentative, ')
          ..write('derniereErreur: $derniereErreur')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, entite, entiteId, operation, payloadJson,
      enqueuedAt, tentatives, prochaineTentative, derniereErreur);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxData &&
          other.id == this.id &&
          other.entite == this.entite &&
          other.entiteId == this.entiteId &&
          other.operation == this.operation &&
          other.payloadJson == this.payloadJson &&
          other.enqueuedAt == this.enqueuedAt &&
          other.tentatives == this.tentatives &&
          other.prochaineTentative == this.prochaineTentative &&
          other.derniereErreur == this.derniereErreur);
}

class OutboxCompanion extends UpdateCompanion<OutboxData> {
  final Value<int> id;
  final Value<String> entite;
  final Value<String> entiteId;
  final Value<String> operation;
  final Value<String> payloadJson;
  final Value<DateTime> enqueuedAt;
  final Value<int> tentatives;
  final Value<DateTime?> prochaineTentative;
  final Value<String?> derniereErreur;
  const OutboxCompanion({
    this.id = const Value.absent(),
    this.entite = const Value.absent(),
    this.entiteId = const Value.absent(),
    this.operation = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.enqueuedAt = const Value.absent(),
    this.tentatives = const Value.absent(),
    this.prochaineTentative = const Value.absent(),
    this.derniereErreur = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.id = const Value.absent(),
    required String entite,
    required String entiteId,
    required String operation,
    required String payloadJson,
    this.enqueuedAt = const Value.absent(),
    this.tentatives = const Value.absent(),
    this.prochaineTentative = const Value.absent(),
    this.derniereErreur = const Value.absent(),
  })  : entite = Value(entite),
        entiteId = Value(entiteId),
        operation = Value(operation),
        payloadJson = Value(payloadJson);
  static Insertable<OutboxData> custom({
    Expression<int>? id,
    Expression<String>? entite,
    Expression<String>? entiteId,
    Expression<String>? operation,
    Expression<String>? payloadJson,
    Expression<DateTime>? enqueuedAt,
    Expression<int>? tentatives,
    Expression<DateTime>? prochaineTentative,
    Expression<String>? derniereErreur,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (entite != null) 'entite': entite,
      if (entiteId != null) 'entite_id': entiteId,
      if (operation != null) 'operation': operation,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (enqueuedAt != null) 'enqueued_at': enqueuedAt,
      if (tentatives != null) 'tentatives': tentatives,
      if (prochaineTentative != null) 'prochaine_tentative': prochaineTentative,
      if (derniereErreur != null) 'derniere_erreur': derniereErreur,
    });
  }

  OutboxCompanion copyWith(
      {Value<int>? id,
      Value<String>? entite,
      Value<String>? entiteId,
      Value<String>? operation,
      Value<String>? payloadJson,
      Value<DateTime>? enqueuedAt,
      Value<int>? tentatives,
      Value<DateTime?>? prochaineTentative,
      Value<String?>? derniereErreur}) {
    return OutboxCompanion(
      id: id ?? this.id,
      entite: entite ?? this.entite,
      entiteId: entiteId ?? this.entiteId,
      operation: operation ?? this.operation,
      payloadJson: payloadJson ?? this.payloadJson,
      enqueuedAt: enqueuedAt ?? this.enqueuedAt,
      tentatives: tentatives ?? this.tentatives,
      prochaineTentative: prochaineTentative ?? this.prochaineTentative,
      derniereErreur: derniereErreur ?? this.derniereErreur,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (entite.present) {
      map['entite'] = Variable<String>(entite.value);
    }
    if (entiteId.present) {
      map['entite_id'] = Variable<String>(entiteId.value);
    }
    if (operation.present) {
      map['operation'] = Variable<String>(operation.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (enqueuedAt.present) {
      map['enqueued_at'] = Variable<DateTime>(enqueuedAt.value);
    }
    if (tentatives.present) {
      map['tentatives'] = Variable<int>(tentatives.value);
    }
    if (prochaineTentative.present) {
      map['prochaine_tentative'] = Variable<DateTime>(prochaineTentative.value);
    }
    if (derniereErreur.present) {
      map['derniere_erreur'] = Variable<String>(derniereErreur.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('id: $id, ')
          ..write('entite: $entite, ')
          ..write('entiteId: $entiteId, ')
          ..write('operation: $operation, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('enqueuedAt: $enqueuedAt, ')
          ..write('tentatives: $tentatives, ')
          ..write('prochaineTentative: $prochaineTentative, ')
          ..write('derniereErreur: $derniereErreur')
          ..write(')'))
        .toString();
  }
}

abstract class _$BaseLocale extends GeneratedDatabase {
  _$BaseLocale(QueryExecutor e) : super(e);
  $BaseLocaleManager get managers => $BaseLocaleManager(this);
  late final $VentesTable ventes = $VentesTable(this);
  late final $LignesPanierTable lignesPanier = $LignesPanierTable(this);
  late final $SyncEnAttenteTable syncEnAttente = $SyncEnAttenteTable(this);
  late final $UtilisateursTable utilisateurs = $UtilisateursTable(this);
  late final $BoutiquesTable boutiques = $BoutiquesTable(this);
  late final $MatieresTable matieres = $MatieresTable(this);
  late final $MouvementsStockTable mouvementsStock =
      $MouvementsStockTable(this);
  late final $EvenementsTable evenements = $EvenementsTable(this);
  late final $PeriodesFinanceTable periodesFinance =
      $PeriodesFinanceTable(this);
  late final $LotsProductionTable lotsProduction = $LotsProductionTable(this);
  late final $CanauxTable canaux = $CanauxTable(this);
  late final $MessagesChatTable messagesChat = $MessagesChatTable(this);
  late final $NotificationsTable notifications = $NotificationsTable(this);
  late final $TypeItemsTable typeItems = $TypeItemsTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final DaoUtilisateurs daoUtilisateurs =
      DaoUtilisateurs(this as BaseLocale);
  late final DaoBoutiques daoBoutiques = DaoBoutiques(this as BaseLocale);
  late final DaoMatieres daoMatieres = DaoMatieres(this as BaseLocale);
  late final DaoEvenements daoEvenements = DaoEvenements(this as BaseLocale);
  late final DaoFinance daoFinance = DaoFinance(this as BaseLocale);
  late final DaoProduction daoProduction = DaoProduction(this as BaseLocale);
  late final DaoChat daoChat = DaoChat(this as BaseLocale);
  late final DaoNotifications daoNotifications =
      DaoNotifications(this as BaseLocale);
  late final DaoTypes daoTypes = DaoTypes(this as BaseLocale);
  late final DaoVentes daoVentes = DaoVentes(this as BaseLocale);
  late final DaoOutbox daoOutbox = DaoOutbox(this as BaseLocale);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        ventes,
        lignesPanier,
        syncEnAttente,
        utilisateurs,
        boutiques,
        matieres,
        mouvementsStock,
        evenements,
        periodesFinance,
        lotsProduction,
        canaux,
        messagesChat,
        notifications,
        typeItems,
        outbox
      ];
}

typedef $$VentesTableCreateCompanionBuilder = VentesCompanion Function({
  required String id,
  required String boutiqueId,
  required double total,
  Value<double> remise,
  required String moyenPaiement,
  Value<String?> caissierId,
  Value<DateTime> creeLe,
  Value<int> rowid,
});
typedef $$VentesTableUpdateCompanionBuilder = VentesCompanion Function({
  Value<String> id,
  Value<String> boutiqueId,
  Value<double> total,
  Value<double> remise,
  Value<String> moyenPaiement,
  Value<String?> caissierId,
  Value<DateTime> creeLe,
  Value<int> rowid,
});

class $$VentesTableFilterComposer extends Composer<_$BaseLocale, $VentesTable> {
  $$VentesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get total => $composableBuilder(
      column: $table.total, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get remise => $composableBuilder(
      column: $table.remise, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get moyenPaiement => $composableBuilder(
      column: $table.moyenPaiement, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get caissierId => $composableBuilder(
      column: $table.caissierId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get creeLe => $composableBuilder(
      column: $table.creeLe, builder: (column) => ColumnFilters(column));
}

class $$VentesTableOrderingComposer
    extends Composer<_$BaseLocale, $VentesTable> {
  $$VentesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get total => $composableBuilder(
      column: $table.total, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get remise => $composableBuilder(
      column: $table.remise, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get moyenPaiement => $composableBuilder(
      column: $table.moyenPaiement,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get caissierId => $composableBuilder(
      column: $table.caissierId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get creeLe => $composableBuilder(
      column: $table.creeLe, builder: (column) => ColumnOrderings(column));
}

class $$VentesTableAnnotationComposer
    extends Composer<_$BaseLocale, $VentesTable> {
  $$VentesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get boutiqueId => $composableBuilder(
      column: $table.boutiqueId, builder: (column) => column);

  GeneratedColumn<double> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<double> get remise =>
      $composableBuilder(column: $table.remise, builder: (column) => column);

  GeneratedColumn<String> get moyenPaiement => $composableBuilder(
      column: $table.moyenPaiement, builder: (column) => column);

  GeneratedColumn<String> get caissierId => $composableBuilder(
      column: $table.caissierId, builder: (column) => column);

  GeneratedColumn<DateTime> get creeLe =>
      $composableBuilder(column: $table.creeLe, builder: (column) => column);
}

class $$VentesTableTableManager extends RootTableManager<
    _$BaseLocale,
    $VentesTable,
    Vente,
    $$VentesTableFilterComposer,
    $$VentesTableOrderingComposer,
    $$VentesTableAnnotationComposer,
    $$VentesTableCreateCompanionBuilder,
    $$VentesTableUpdateCompanionBuilder,
    (Vente, BaseReferences<_$BaseLocale, $VentesTable, Vente>),
    Vente,
    PrefetchHooks Function()> {
  $$VentesTableTableManager(_$BaseLocale db, $VentesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VentesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VentesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VentesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> boutiqueId = const Value.absent(),
            Value<double> total = const Value.absent(),
            Value<double> remise = const Value.absent(),
            Value<String> moyenPaiement = const Value.absent(),
            Value<String?> caissierId = const Value.absent(),
            Value<DateTime> creeLe = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              VentesCompanion(
            id: id,
            boutiqueId: boutiqueId,
            total: total,
            remise: remise,
            moyenPaiement: moyenPaiement,
            caissierId: caissierId,
            creeLe: creeLe,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String boutiqueId,
            required double total,
            Value<double> remise = const Value.absent(),
            required String moyenPaiement,
            Value<String?> caissierId = const Value.absent(),
            Value<DateTime> creeLe = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              VentesCompanion.insert(
            id: id,
            boutiqueId: boutiqueId,
            total: total,
            remise: remise,
            moyenPaiement: moyenPaiement,
            caissierId: caissierId,
            creeLe: creeLe,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$VentesTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $VentesTable,
    Vente,
    $$VentesTableFilterComposer,
    $$VentesTableOrderingComposer,
    $$VentesTableAnnotationComposer,
    $$VentesTableCreateCompanionBuilder,
    $$VentesTableUpdateCompanionBuilder,
    (Vente, BaseReferences<_$BaseLocale, $VentesTable, Vente>),
    Vente,
    PrefetchHooks Function()>;
typedef $$LignesPanierTableCreateCompanionBuilder = LignesPanierCompanion
    Function({
  Value<int> id,
  required String venteId,
  required String produitId,
  required int quantite,
  required double prixUnitaire,
});
typedef $$LignesPanierTableUpdateCompanionBuilder = LignesPanierCompanion
    Function({
  Value<int> id,
  Value<String> venteId,
  Value<String> produitId,
  Value<int> quantite,
  Value<double> prixUnitaire,
});

class $$LignesPanierTableFilterComposer
    extends Composer<_$BaseLocale, $LignesPanierTable> {
  $$LignesPanierTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get venteId => $composableBuilder(
      column: $table.venteId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get produitId => $composableBuilder(
      column: $table.produitId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get quantite => $composableBuilder(
      column: $table.quantite, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get prixUnitaire => $composableBuilder(
      column: $table.prixUnitaire, builder: (column) => ColumnFilters(column));
}

class $$LignesPanierTableOrderingComposer
    extends Composer<_$BaseLocale, $LignesPanierTable> {
  $$LignesPanierTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get venteId => $composableBuilder(
      column: $table.venteId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get produitId => $composableBuilder(
      column: $table.produitId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get quantite => $composableBuilder(
      column: $table.quantite, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get prixUnitaire => $composableBuilder(
      column: $table.prixUnitaire,
      builder: (column) => ColumnOrderings(column));
}

class $$LignesPanierTableAnnotationComposer
    extends Composer<_$BaseLocale, $LignesPanierTable> {
  $$LignesPanierTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get venteId =>
      $composableBuilder(column: $table.venteId, builder: (column) => column);

  GeneratedColumn<String> get produitId =>
      $composableBuilder(column: $table.produitId, builder: (column) => column);

  GeneratedColumn<int> get quantite =>
      $composableBuilder(column: $table.quantite, builder: (column) => column);

  GeneratedColumn<double> get prixUnitaire => $composableBuilder(
      column: $table.prixUnitaire, builder: (column) => column);
}

class $$LignesPanierTableTableManager extends RootTableManager<
    _$BaseLocale,
    $LignesPanierTable,
    LignesPanierData,
    $$LignesPanierTableFilterComposer,
    $$LignesPanierTableOrderingComposer,
    $$LignesPanierTableAnnotationComposer,
    $$LignesPanierTableCreateCompanionBuilder,
    $$LignesPanierTableUpdateCompanionBuilder,
    (
      LignesPanierData,
      BaseReferences<_$BaseLocale, $LignesPanierTable, LignesPanierData>
    ),
    LignesPanierData,
    PrefetchHooks Function()> {
  $$LignesPanierTableTableManager(_$BaseLocale db, $LignesPanierTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LignesPanierTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LignesPanierTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LignesPanierTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> venteId = const Value.absent(),
            Value<String> produitId = const Value.absent(),
            Value<int> quantite = const Value.absent(),
            Value<double> prixUnitaire = const Value.absent(),
          }) =>
              LignesPanierCompanion(
            id: id,
            venteId: venteId,
            produitId: produitId,
            quantite: quantite,
            prixUnitaire: prixUnitaire,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String venteId,
            required String produitId,
            required int quantite,
            required double prixUnitaire,
          }) =>
              LignesPanierCompanion.insert(
            id: id,
            venteId: venteId,
            produitId: produitId,
            quantite: quantite,
            prixUnitaire: prixUnitaire,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LignesPanierTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $LignesPanierTable,
    LignesPanierData,
    $$LignesPanierTableFilterComposer,
    $$LignesPanierTableOrderingComposer,
    $$LignesPanierTableAnnotationComposer,
    $$LignesPanierTableCreateCompanionBuilder,
    $$LignesPanierTableUpdateCompanionBuilder,
    (
      LignesPanierData,
      BaseReferences<_$BaseLocale, $LignesPanierTable, LignesPanierData>
    ),
    LignesPanierData,
    PrefetchHooks Function()>;
typedef $$SyncEnAttenteTableCreateCompanionBuilder = SyncEnAttenteCompanion
    Function({
  Value<int> id,
  required String venteId,
  Value<DateTime> fileLe,
  Value<int> tentatives,
  Value<String?> derniereErreur,
});
typedef $$SyncEnAttenteTableUpdateCompanionBuilder = SyncEnAttenteCompanion
    Function({
  Value<int> id,
  Value<String> venteId,
  Value<DateTime> fileLe,
  Value<int> tentatives,
  Value<String?> derniereErreur,
});

class $$SyncEnAttenteTableFilterComposer
    extends Composer<_$BaseLocale, $SyncEnAttenteTable> {
  $$SyncEnAttenteTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get venteId => $composableBuilder(
      column: $table.venteId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get fileLe => $composableBuilder(
      column: $table.fileLe, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get tentatives => $composableBuilder(
      column: $table.tentatives, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get derniereErreur => $composableBuilder(
      column: $table.derniereErreur,
      builder: (column) => ColumnFilters(column));
}

class $$SyncEnAttenteTableOrderingComposer
    extends Composer<_$BaseLocale, $SyncEnAttenteTable> {
  $$SyncEnAttenteTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get venteId => $composableBuilder(
      column: $table.venteId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get fileLe => $composableBuilder(
      column: $table.fileLe, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get tentatives => $composableBuilder(
      column: $table.tentatives, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get derniereErreur => $composableBuilder(
      column: $table.derniereErreur,
      builder: (column) => ColumnOrderings(column));
}

class $$SyncEnAttenteTableAnnotationComposer
    extends Composer<_$BaseLocale, $SyncEnAttenteTable> {
  $$SyncEnAttenteTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get venteId =>
      $composableBuilder(column: $table.venteId, builder: (column) => column);

  GeneratedColumn<DateTime> get fileLe =>
      $composableBuilder(column: $table.fileLe, builder: (column) => column);

  GeneratedColumn<int> get tentatives => $composableBuilder(
      column: $table.tentatives, builder: (column) => column);

  GeneratedColumn<String> get derniereErreur => $composableBuilder(
      column: $table.derniereErreur, builder: (column) => column);
}

class $$SyncEnAttenteTableTableManager extends RootTableManager<
    _$BaseLocale,
    $SyncEnAttenteTable,
    SyncEnAttenteData,
    $$SyncEnAttenteTableFilterComposer,
    $$SyncEnAttenteTableOrderingComposer,
    $$SyncEnAttenteTableAnnotationComposer,
    $$SyncEnAttenteTableCreateCompanionBuilder,
    $$SyncEnAttenteTableUpdateCompanionBuilder,
    (
      SyncEnAttenteData,
      BaseReferences<_$BaseLocale, $SyncEnAttenteTable, SyncEnAttenteData>
    ),
    SyncEnAttenteData,
    PrefetchHooks Function()> {
  $$SyncEnAttenteTableTableManager(_$BaseLocale db, $SyncEnAttenteTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncEnAttenteTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncEnAttenteTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncEnAttenteTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> venteId = const Value.absent(),
            Value<DateTime> fileLe = const Value.absent(),
            Value<int> tentatives = const Value.absent(),
            Value<String?> derniereErreur = const Value.absent(),
          }) =>
              SyncEnAttenteCompanion(
            id: id,
            venteId: venteId,
            fileLe: fileLe,
            tentatives: tentatives,
            derniereErreur: derniereErreur,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String venteId,
            Value<DateTime> fileLe = const Value.absent(),
            Value<int> tentatives = const Value.absent(),
            Value<String?> derniereErreur = const Value.absent(),
          }) =>
              SyncEnAttenteCompanion.insert(
            id: id,
            venteId: venteId,
            fileLe: fileLe,
            tentatives: tentatives,
            derniereErreur: derniereErreur,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncEnAttenteTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $SyncEnAttenteTable,
    SyncEnAttenteData,
    $$SyncEnAttenteTableFilterComposer,
    $$SyncEnAttenteTableOrderingComposer,
    $$SyncEnAttenteTableAnnotationComposer,
    $$SyncEnAttenteTableCreateCompanionBuilder,
    $$SyncEnAttenteTableUpdateCompanionBuilder,
    (
      SyncEnAttenteData,
      BaseReferences<_$BaseLocale, $SyncEnAttenteTable, SyncEnAttenteData>
    ),
    SyncEnAttenteData,
    PrefetchHooks Function()>;
typedef $$UtilisateursTableCreateCompanionBuilder = UtilisateursCompanion
    Function({
  required String id,
  required String email,
  required String motDePasseHash,
  required String sel,
  required String role,
  required String nom,
  Value<String> initiales,
  Value<String> poste,
  Value<String> telephone,
  Value<double> salaireBase,
  Value<double> performanceMois,
  Value<int> points,
  Value<String> badges,
  Value<bool> actif,
  Value<DateTime> creeLe,
  Value<DateTime> updatedAt,
  Value<bool> dirty,
  Value<int> rowid,
});
typedef $$UtilisateursTableUpdateCompanionBuilder = UtilisateursCompanion
    Function({
  Value<String> id,
  Value<String> email,
  Value<String> motDePasseHash,
  Value<String> sel,
  Value<String> role,
  Value<String> nom,
  Value<String> initiales,
  Value<String> poste,
  Value<String> telephone,
  Value<double> salaireBase,
  Value<double> performanceMois,
  Value<int> points,
  Value<String> badges,
  Value<bool> actif,
  Value<DateTime> creeLe,
  Value<DateTime> updatedAt,
  Value<bool> dirty,
  Value<int> rowid,
});

class $$UtilisateursTableFilterComposer
    extends Composer<_$BaseLocale, $UtilisateursTable> {
  $$UtilisateursTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get motDePasseHash => $composableBuilder(
      column: $table.motDePasseHash,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sel => $composableBuilder(
      column: $table.sel, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get initiales => $composableBuilder(
      column: $table.initiales, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get poste => $composableBuilder(
      column: $table.poste, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get telephone => $composableBuilder(
      column: $table.telephone, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get salaireBase => $composableBuilder(
      column: $table.salaireBase, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get performanceMois => $composableBuilder(
      column: $table.performanceMois,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get points => $composableBuilder(
      column: $table.points, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get badges => $composableBuilder(
      column: $table.badges, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get actif => $composableBuilder(
      column: $table.actif, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get creeLe => $composableBuilder(
      column: $table.creeLe, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get dirty => $composableBuilder(
      column: $table.dirty, builder: (column) => ColumnFilters(column));
}

class $$UtilisateursTableOrderingComposer
    extends Composer<_$BaseLocale, $UtilisateursTable> {
  $$UtilisateursTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get email => $composableBuilder(
      column: $table.email, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get motDePasseHash => $composableBuilder(
      column: $table.motDePasseHash,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sel => $composableBuilder(
      column: $table.sel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get role => $composableBuilder(
      column: $table.role, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get initiales => $composableBuilder(
      column: $table.initiales, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get poste => $composableBuilder(
      column: $table.poste, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get telephone => $composableBuilder(
      column: $table.telephone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get salaireBase => $composableBuilder(
      column: $table.salaireBase, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get performanceMois => $composableBuilder(
      column: $table.performanceMois,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get points => $composableBuilder(
      column: $table.points, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get badges => $composableBuilder(
      column: $table.badges, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get actif => $composableBuilder(
      column: $table.actif, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get creeLe => $composableBuilder(
      column: $table.creeLe, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get dirty => $composableBuilder(
      column: $table.dirty, builder: (column) => ColumnOrderings(column));
}

class $$UtilisateursTableAnnotationComposer
    extends Composer<_$BaseLocale, $UtilisateursTable> {
  $$UtilisateursTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get motDePasseHash => $composableBuilder(
      column: $table.motDePasseHash, builder: (column) => column);

  GeneratedColumn<String> get sel =>
      $composableBuilder(column: $table.sel, builder: (column) => column);

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get initiales =>
      $composableBuilder(column: $table.initiales, builder: (column) => column);

  GeneratedColumn<String> get poste =>
      $composableBuilder(column: $table.poste, builder: (column) => column);

  GeneratedColumn<String> get telephone =>
      $composableBuilder(column: $table.telephone, builder: (column) => column);

  GeneratedColumn<double> get salaireBase => $composableBuilder(
      column: $table.salaireBase, builder: (column) => column);

  GeneratedColumn<double> get performanceMois => $composableBuilder(
      column: $table.performanceMois, builder: (column) => column);

  GeneratedColumn<int> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  GeneratedColumn<String> get badges =>
      $composableBuilder(column: $table.badges, builder: (column) => column);

  GeneratedColumn<bool> get actif =>
      $composableBuilder(column: $table.actif, builder: (column) => column);

  GeneratedColumn<DateTime> get creeLe =>
      $composableBuilder(column: $table.creeLe, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);
}

class $$UtilisateursTableTableManager extends RootTableManager<
    _$BaseLocale,
    $UtilisateursTable,
    Utilisateur,
    $$UtilisateursTableFilterComposer,
    $$UtilisateursTableOrderingComposer,
    $$UtilisateursTableAnnotationComposer,
    $$UtilisateursTableCreateCompanionBuilder,
    $$UtilisateursTableUpdateCompanionBuilder,
    (
      Utilisateur,
      BaseReferences<_$BaseLocale, $UtilisateursTable, Utilisateur>
    ),
    Utilisateur,
    PrefetchHooks Function()> {
  $$UtilisateursTableTableManager(_$BaseLocale db, $UtilisateursTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UtilisateursTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UtilisateursTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UtilisateursTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> email = const Value.absent(),
            Value<String> motDePasseHash = const Value.absent(),
            Value<String> sel = const Value.absent(),
            Value<String> role = const Value.absent(),
            Value<String> nom = const Value.absent(),
            Value<String> initiales = const Value.absent(),
            Value<String> poste = const Value.absent(),
            Value<String> telephone = const Value.absent(),
            Value<double> salaireBase = const Value.absent(),
            Value<double> performanceMois = const Value.absent(),
            Value<int> points = const Value.absent(),
            Value<String> badges = const Value.absent(),
            Value<bool> actif = const Value.absent(),
            Value<DateTime> creeLe = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> dirty = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UtilisateursCompanion(
            id: id,
            email: email,
            motDePasseHash: motDePasseHash,
            sel: sel,
            role: role,
            nom: nom,
            initiales: initiales,
            poste: poste,
            telephone: telephone,
            salaireBase: salaireBase,
            performanceMois: performanceMois,
            points: points,
            badges: badges,
            actif: actif,
            creeLe: creeLe,
            updatedAt: updatedAt,
            dirty: dirty,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String email,
            required String motDePasseHash,
            required String sel,
            required String role,
            required String nom,
            Value<String> initiales = const Value.absent(),
            Value<String> poste = const Value.absent(),
            Value<String> telephone = const Value.absent(),
            Value<double> salaireBase = const Value.absent(),
            Value<double> performanceMois = const Value.absent(),
            Value<int> points = const Value.absent(),
            Value<String> badges = const Value.absent(),
            Value<bool> actif = const Value.absent(),
            Value<DateTime> creeLe = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> dirty = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              UtilisateursCompanion.insert(
            id: id,
            email: email,
            motDePasseHash: motDePasseHash,
            sel: sel,
            role: role,
            nom: nom,
            initiales: initiales,
            poste: poste,
            telephone: telephone,
            salaireBase: salaireBase,
            performanceMois: performanceMois,
            points: points,
            badges: badges,
            actif: actif,
            creeLe: creeLe,
            updatedAt: updatedAt,
            dirty: dirty,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$UtilisateursTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $UtilisateursTable,
    Utilisateur,
    $$UtilisateursTableFilterComposer,
    $$UtilisateursTableOrderingComposer,
    $$UtilisateursTableAnnotationComposer,
    $$UtilisateursTableCreateCompanionBuilder,
    $$UtilisateursTableUpdateCompanionBuilder,
    (
      Utilisateur,
      BaseReferences<_$BaseLocale, $UtilisateursTable, Utilisateur>
    ),
    Utilisateur,
    PrefetchHooks Function()>;
typedef $$BoutiquesTableCreateCompanionBuilder = BoutiquesCompanion Function({
  required String id,
  required String nom,
  required String ville,
  required String region,
  Value<double> caMois,
  Value<String> statut,
  Value<int> stockRatio,
  Value<double> mapX,
  Value<double> mapY,
  Value<DateTime> updatedAt,
  Value<bool> dirty,
  Value<int> rowid,
});
typedef $$BoutiquesTableUpdateCompanionBuilder = BoutiquesCompanion Function({
  Value<String> id,
  Value<String> nom,
  Value<String> ville,
  Value<String> region,
  Value<double> caMois,
  Value<String> statut,
  Value<int> stockRatio,
  Value<double> mapX,
  Value<double> mapY,
  Value<DateTime> updatedAt,
  Value<bool> dirty,
  Value<int> rowid,
});

class $$BoutiquesTableFilterComposer
    extends Composer<_$BaseLocale, $BoutiquesTable> {
  $$BoutiquesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ville => $composableBuilder(
      column: $table.ville, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get region => $composableBuilder(
      column: $table.region, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get caMois => $composableBuilder(
      column: $table.caMois, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get statut => $composableBuilder(
      column: $table.statut, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get stockRatio => $composableBuilder(
      column: $table.stockRatio, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get mapX => $composableBuilder(
      column: $table.mapX, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get mapY => $composableBuilder(
      column: $table.mapY, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get dirty => $composableBuilder(
      column: $table.dirty, builder: (column) => ColumnFilters(column));
}

class $$BoutiquesTableOrderingComposer
    extends Composer<_$BaseLocale, $BoutiquesTable> {
  $$BoutiquesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ville => $composableBuilder(
      column: $table.ville, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get region => $composableBuilder(
      column: $table.region, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get caMois => $composableBuilder(
      column: $table.caMois, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get statut => $composableBuilder(
      column: $table.statut, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get stockRatio => $composableBuilder(
      column: $table.stockRatio, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get mapX => $composableBuilder(
      column: $table.mapX, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get mapY => $composableBuilder(
      column: $table.mapY, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get dirty => $composableBuilder(
      column: $table.dirty, builder: (column) => ColumnOrderings(column));
}

class $$BoutiquesTableAnnotationComposer
    extends Composer<_$BaseLocale, $BoutiquesTable> {
  $$BoutiquesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get ville =>
      $composableBuilder(column: $table.ville, builder: (column) => column);

  GeneratedColumn<String> get region =>
      $composableBuilder(column: $table.region, builder: (column) => column);

  GeneratedColumn<double> get caMois =>
      $composableBuilder(column: $table.caMois, builder: (column) => column);

  GeneratedColumn<String> get statut =>
      $composableBuilder(column: $table.statut, builder: (column) => column);

  GeneratedColumn<int> get stockRatio => $composableBuilder(
      column: $table.stockRatio, builder: (column) => column);

  GeneratedColumn<double> get mapX =>
      $composableBuilder(column: $table.mapX, builder: (column) => column);

  GeneratedColumn<double> get mapY =>
      $composableBuilder(column: $table.mapY, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);
}

class $$BoutiquesTableTableManager extends RootTableManager<
    _$BaseLocale,
    $BoutiquesTable,
    Boutique,
    $$BoutiquesTableFilterComposer,
    $$BoutiquesTableOrderingComposer,
    $$BoutiquesTableAnnotationComposer,
    $$BoutiquesTableCreateCompanionBuilder,
    $$BoutiquesTableUpdateCompanionBuilder,
    (Boutique, BaseReferences<_$BaseLocale, $BoutiquesTable, Boutique>),
    Boutique,
    PrefetchHooks Function()> {
  $$BoutiquesTableTableManager(_$BaseLocale db, $BoutiquesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BoutiquesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BoutiquesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BoutiquesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> nom = const Value.absent(),
            Value<String> ville = const Value.absent(),
            Value<String> region = const Value.absent(),
            Value<double> caMois = const Value.absent(),
            Value<String> statut = const Value.absent(),
            Value<int> stockRatio = const Value.absent(),
            Value<double> mapX = const Value.absent(),
            Value<double> mapY = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> dirty = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BoutiquesCompanion(
            id: id,
            nom: nom,
            ville: ville,
            region: region,
            caMois: caMois,
            statut: statut,
            stockRatio: stockRatio,
            mapX: mapX,
            mapY: mapY,
            updatedAt: updatedAt,
            dirty: dirty,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String nom,
            required String ville,
            required String region,
            Value<double> caMois = const Value.absent(),
            Value<String> statut = const Value.absent(),
            Value<int> stockRatio = const Value.absent(),
            Value<double> mapX = const Value.absent(),
            Value<double> mapY = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> dirty = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              BoutiquesCompanion.insert(
            id: id,
            nom: nom,
            ville: ville,
            region: region,
            caMois: caMois,
            statut: statut,
            stockRatio: stockRatio,
            mapX: mapX,
            mapY: mapY,
            updatedAt: updatedAt,
            dirty: dirty,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$BoutiquesTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $BoutiquesTable,
    Boutique,
    $$BoutiquesTableFilterComposer,
    $$BoutiquesTableOrderingComposer,
    $$BoutiquesTableAnnotationComposer,
    $$BoutiquesTableCreateCompanionBuilder,
    $$BoutiquesTableUpdateCompanionBuilder,
    (Boutique, BaseReferences<_$BaseLocale, $BoutiquesTable, Boutique>),
    Boutique,
    PrefetchHooks Function()>;
typedef $$MatieresTableCreateCompanionBuilder = MatieresCompanion Function({
  required String id,
  required String nom,
  Value<String> icon,
  required String unite,
  Value<String?> categorie,
  Value<double> actif,
  Value<double> reserve,
  Value<double> prixUnitaire,
  Value<double> seuilCritique,
  Value<bool> estActif,
  Value<DateTime> updatedAt,
  Value<bool> dirty,
  Value<int> rowid,
});
typedef $$MatieresTableUpdateCompanionBuilder = MatieresCompanion Function({
  Value<String> id,
  Value<String> nom,
  Value<String> icon,
  Value<String> unite,
  Value<String?> categorie,
  Value<double> actif,
  Value<double> reserve,
  Value<double> prixUnitaire,
  Value<double> seuilCritique,
  Value<bool> estActif,
  Value<DateTime> updatedAt,
  Value<bool> dirty,
  Value<int> rowid,
});

class $$MatieresTableFilterComposer
    extends Composer<_$BaseLocale, $MatieresTable> {
  $$MatieresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get icon => $composableBuilder(
      column: $table.icon, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unite => $composableBuilder(
      column: $table.unite, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categorie => $composableBuilder(
      column: $table.categorie, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get actif => $composableBuilder(
      column: $table.actif, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get reserve => $composableBuilder(
      column: $table.reserve, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get prixUnitaire => $composableBuilder(
      column: $table.prixUnitaire, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get seuilCritique => $composableBuilder(
      column: $table.seuilCritique, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get estActif => $composableBuilder(
      column: $table.estActif, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get dirty => $composableBuilder(
      column: $table.dirty, builder: (column) => ColumnFilters(column));
}

class $$MatieresTableOrderingComposer
    extends Composer<_$BaseLocale, $MatieresTable> {
  $$MatieresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get icon => $composableBuilder(
      column: $table.icon, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unite => $composableBuilder(
      column: $table.unite, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categorie => $composableBuilder(
      column: $table.categorie, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get actif => $composableBuilder(
      column: $table.actif, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get reserve => $composableBuilder(
      column: $table.reserve, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get prixUnitaire => $composableBuilder(
      column: $table.prixUnitaire,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get seuilCritique => $composableBuilder(
      column: $table.seuilCritique,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get estActif => $composableBuilder(
      column: $table.estActif, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get dirty => $composableBuilder(
      column: $table.dirty, builder: (column) => ColumnOrderings(column));
}

class $$MatieresTableAnnotationComposer
    extends Composer<_$BaseLocale, $MatieresTable> {
  $$MatieresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<String> get unite =>
      $composableBuilder(column: $table.unite, builder: (column) => column);

  GeneratedColumn<String> get categorie =>
      $composableBuilder(column: $table.categorie, builder: (column) => column);

  GeneratedColumn<double> get actif =>
      $composableBuilder(column: $table.actif, builder: (column) => column);

  GeneratedColumn<double> get reserve =>
      $composableBuilder(column: $table.reserve, builder: (column) => column);

  GeneratedColumn<double> get prixUnitaire => $composableBuilder(
      column: $table.prixUnitaire, builder: (column) => column);

  GeneratedColumn<double> get seuilCritique => $composableBuilder(
      column: $table.seuilCritique, builder: (column) => column);

  GeneratedColumn<bool> get estActif =>
      $composableBuilder(column: $table.estActif, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);
}

class $$MatieresTableTableManager extends RootTableManager<
    _$BaseLocale,
    $MatieresTable,
    Matiere,
    $$MatieresTableFilterComposer,
    $$MatieresTableOrderingComposer,
    $$MatieresTableAnnotationComposer,
    $$MatieresTableCreateCompanionBuilder,
    $$MatieresTableUpdateCompanionBuilder,
    (Matiere, BaseReferences<_$BaseLocale, $MatieresTable, Matiere>),
    Matiere,
    PrefetchHooks Function()> {
  $$MatieresTableTableManager(_$BaseLocale db, $MatieresTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MatieresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MatieresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MatieresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> nom = const Value.absent(),
            Value<String> icon = const Value.absent(),
            Value<String> unite = const Value.absent(),
            Value<String?> categorie = const Value.absent(),
            Value<double> actif = const Value.absent(),
            Value<double> reserve = const Value.absent(),
            Value<double> prixUnitaire = const Value.absent(),
            Value<double> seuilCritique = const Value.absent(),
            Value<bool> estActif = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> dirty = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MatieresCompanion(
            id: id,
            nom: nom,
            icon: icon,
            unite: unite,
            categorie: categorie,
            actif: actif,
            reserve: reserve,
            prixUnitaire: prixUnitaire,
            seuilCritique: seuilCritique,
            estActif: estActif,
            updatedAt: updatedAt,
            dirty: dirty,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String nom,
            Value<String> icon = const Value.absent(),
            required String unite,
            Value<String?> categorie = const Value.absent(),
            Value<double> actif = const Value.absent(),
            Value<double> reserve = const Value.absent(),
            Value<double> prixUnitaire = const Value.absent(),
            Value<double> seuilCritique = const Value.absent(),
            Value<bool> estActif = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> dirty = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MatieresCompanion.insert(
            id: id,
            nom: nom,
            icon: icon,
            unite: unite,
            categorie: categorie,
            actif: actif,
            reserve: reserve,
            prixUnitaire: prixUnitaire,
            seuilCritique: seuilCritique,
            estActif: estActif,
            updatedAt: updatedAt,
            dirty: dirty,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MatieresTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $MatieresTable,
    Matiere,
    $$MatieresTableFilterComposer,
    $$MatieresTableOrderingComposer,
    $$MatieresTableAnnotationComposer,
    $$MatieresTableCreateCompanionBuilder,
    $$MatieresTableUpdateCompanionBuilder,
    (Matiere, BaseReferences<_$BaseLocale, $MatieresTable, Matiere>),
    Matiere,
    PrefetchHooks Function()>;
typedef $$MouvementsStockTableCreateCompanionBuilder = MouvementsStockCompanion
    Function({
  required String id,
  required String matiereId,
  required String genre,
  required double quantite,
  Value<String> libelle,
  Value<DateTime> faitLe,
  Value<int> rowid,
});
typedef $$MouvementsStockTableUpdateCompanionBuilder = MouvementsStockCompanion
    Function({
  Value<String> id,
  Value<String> matiereId,
  Value<String> genre,
  Value<double> quantite,
  Value<String> libelle,
  Value<DateTime> faitLe,
  Value<int> rowid,
});

class $$MouvementsStockTableFilterComposer
    extends Composer<_$BaseLocale, $MouvementsStockTable> {
  $$MouvementsStockTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get matiereId => $composableBuilder(
      column: $table.matiereId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get genre => $composableBuilder(
      column: $table.genre, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get quantite => $composableBuilder(
      column: $table.quantite, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get libelle => $composableBuilder(
      column: $table.libelle, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get faitLe => $composableBuilder(
      column: $table.faitLe, builder: (column) => ColumnFilters(column));
}

class $$MouvementsStockTableOrderingComposer
    extends Composer<_$BaseLocale, $MouvementsStockTable> {
  $$MouvementsStockTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get matiereId => $composableBuilder(
      column: $table.matiereId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get genre => $composableBuilder(
      column: $table.genre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get quantite => $composableBuilder(
      column: $table.quantite, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get libelle => $composableBuilder(
      column: $table.libelle, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get faitLe => $composableBuilder(
      column: $table.faitLe, builder: (column) => ColumnOrderings(column));
}

class $$MouvementsStockTableAnnotationComposer
    extends Composer<_$BaseLocale, $MouvementsStockTable> {
  $$MouvementsStockTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get matiereId =>
      $composableBuilder(column: $table.matiereId, builder: (column) => column);

  GeneratedColumn<String> get genre =>
      $composableBuilder(column: $table.genre, builder: (column) => column);

  GeneratedColumn<double> get quantite =>
      $composableBuilder(column: $table.quantite, builder: (column) => column);

  GeneratedColumn<String> get libelle =>
      $composableBuilder(column: $table.libelle, builder: (column) => column);

  GeneratedColumn<DateTime> get faitLe =>
      $composableBuilder(column: $table.faitLe, builder: (column) => column);
}

class $$MouvementsStockTableTableManager extends RootTableManager<
    _$BaseLocale,
    $MouvementsStockTable,
    MouvementsStockData,
    $$MouvementsStockTableFilterComposer,
    $$MouvementsStockTableOrderingComposer,
    $$MouvementsStockTableAnnotationComposer,
    $$MouvementsStockTableCreateCompanionBuilder,
    $$MouvementsStockTableUpdateCompanionBuilder,
    (
      MouvementsStockData,
      BaseReferences<_$BaseLocale, $MouvementsStockTable, MouvementsStockData>
    ),
    MouvementsStockData,
    PrefetchHooks Function()> {
  $$MouvementsStockTableTableManager(
      _$BaseLocale db, $MouvementsStockTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MouvementsStockTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MouvementsStockTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MouvementsStockTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> matiereId = const Value.absent(),
            Value<String> genre = const Value.absent(),
            Value<double> quantite = const Value.absent(),
            Value<String> libelle = const Value.absent(),
            Value<DateTime> faitLe = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MouvementsStockCompanion(
            id: id,
            matiereId: matiereId,
            genre: genre,
            quantite: quantite,
            libelle: libelle,
            faitLe: faitLe,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String matiereId,
            required String genre,
            required double quantite,
            Value<String> libelle = const Value.absent(),
            Value<DateTime> faitLe = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MouvementsStockCompanion.insert(
            id: id,
            matiereId: matiereId,
            genre: genre,
            quantite: quantite,
            libelle: libelle,
            faitLe: faitLe,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MouvementsStockTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $MouvementsStockTable,
    MouvementsStockData,
    $$MouvementsStockTableFilterComposer,
    $$MouvementsStockTableOrderingComposer,
    $$MouvementsStockTableAnnotationComposer,
    $$MouvementsStockTableCreateCompanionBuilder,
    $$MouvementsStockTableUpdateCompanionBuilder,
    (
      MouvementsStockData,
      BaseReferences<_$BaseLocale, $MouvementsStockTable, MouvementsStockData>
    ),
    MouvementsStockData,
    PrefetchHooks Function()>;
typedef $$EvenementsTableCreateCompanionBuilder = EvenementsCompanion Function({
  required String id,
  required int jour,
  required String titre,
  Value<String> quand,
  Value<String> via,
  Value<String> couleur,
  Value<String?> typeEvenement,
  Value<DateTime?> debut,
  Value<String?> lieu,
  Value<String> agenda,
  Value<DateTime> updatedAt,
  Value<bool> dirty,
  Value<int> rowid,
});
typedef $$EvenementsTableUpdateCompanionBuilder = EvenementsCompanion Function({
  Value<String> id,
  Value<int> jour,
  Value<String> titre,
  Value<String> quand,
  Value<String> via,
  Value<String> couleur,
  Value<String?> typeEvenement,
  Value<DateTime?> debut,
  Value<String?> lieu,
  Value<String> agenda,
  Value<DateTime> updatedAt,
  Value<bool> dirty,
  Value<int> rowid,
});

class $$EvenementsTableFilterComposer
    extends Composer<_$BaseLocale, $EvenementsTable> {
  $$EvenementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get jour => $composableBuilder(
      column: $table.jour, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get titre => $composableBuilder(
      column: $table.titre, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get quand => $composableBuilder(
      column: $table.quand, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get via => $composableBuilder(
      column: $table.via, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get couleur => $composableBuilder(
      column: $table.couleur, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get typeEvenement => $composableBuilder(
      column: $table.typeEvenement, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get debut => $composableBuilder(
      column: $table.debut, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lieu => $composableBuilder(
      column: $table.lieu, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get agenda => $composableBuilder(
      column: $table.agenda, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get dirty => $composableBuilder(
      column: $table.dirty, builder: (column) => ColumnFilters(column));
}

class $$EvenementsTableOrderingComposer
    extends Composer<_$BaseLocale, $EvenementsTable> {
  $$EvenementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get jour => $composableBuilder(
      column: $table.jour, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get titre => $composableBuilder(
      column: $table.titre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get quand => $composableBuilder(
      column: $table.quand, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get via => $composableBuilder(
      column: $table.via, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get couleur => $composableBuilder(
      column: $table.couleur, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get typeEvenement => $composableBuilder(
      column: $table.typeEvenement,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get debut => $composableBuilder(
      column: $table.debut, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lieu => $composableBuilder(
      column: $table.lieu, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get agenda => $composableBuilder(
      column: $table.agenda, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get dirty => $composableBuilder(
      column: $table.dirty, builder: (column) => ColumnOrderings(column));
}

class $$EvenementsTableAnnotationComposer
    extends Composer<_$BaseLocale, $EvenementsTable> {
  $$EvenementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get jour =>
      $composableBuilder(column: $table.jour, builder: (column) => column);

  GeneratedColumn<String> get titre =>
      $composableBuilder(column: $table.titre, builder: (column) => column);

  GeneratedColumn<String> get quand =>
      $composableBuilder(column: $table.quand, builder: (column) => column);

  GeneratedColumn<String> get via =>
      $composableBuilder(column: $table.via, builder: (column) => column);

  GeneratedColumn<String> get couleur =>
      $composableBuilder(column: $table.couleur, builder: (column) => column);

  GeneratedColumn<String> get typeEvenement => $composableBuilder(
      column: $table.typeEvenement, builder: (column) => column);

  GeneratedColumn<DateTime> get debut =>
      $composableBuilder(column: $table.debut, builder: (column) => column);

  GeneratedColumn<String> get lieu =>
      $composableBuilder(column: $table.lieu, builder: (column) => column);

  GeneratedColumn<String> get agenda =>
      $composableBuilder(column: $table.agenda, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);
}

class $$EvenementsTableTableManager extends RootTableManager<
    _$BaseLocale,
    $EvenementsTable,
    Evenement,
    $$EvenementsTableFilterComposer,
    $$EvenementsTableOrderingComposer,
    $$EvenementsTableAnnotationComposer,
    $$EvenementsTableCreateCompanionBuilder,
    $$EvenementsTableUpdateCompanionBuilder,
    (Evenement, BaseReferences<_$BaseLocale, $EvenementsTable, Evenement>),
    Evenement,
    PrefetchHooks Function()> {
  $$EvenementsTableTableManager(_$BaseLocale db, $EvenementsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EvenementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EvenementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EvenementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<int> jour = const Value.absent(),
            Value<String> titre = const Value.absent(),
            Value<String> quand = const Value.absent(),
            Value<String> via = const Value.absent(),
            Value<String> couleur = const Value.absent(),
            Value<String?> typeEvenement = const Value.absent(),
            Value<DateTime?> debut = const Value.absent(),
            Value<String?> lieu = const Value.absent(),
            Value<String> agenda = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> dirty = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EvenementsCompanion(
            id: id,
            jour: jour,
            titre: titre,
            quand: quand,
            via: via,
            couleur: couleur,
            typeEvenement: typeEvenement,
            debut: debut,
            lieu: lieu,
            agenda: agenda,
            updatedAt: updatedAt,
            dirty: dirty,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required int jour,
            required String titre,
            Value<String> quand = const Value.absent(),
            Value<String> via = const Value.absent(),
            Value<String> couleur = const Value.absent(),
            Value<String?> typeEvenement = const Value.absent(),
            Value<DateTime?> debut = const Value.absent(),
            Value<String?> lieu = const Value.absent(),
            Value<String> agenda = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> dirty = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              EvenementsCompanion.insert(
            id: id,
            jour: jour,
            titre: titre,
            quand: quand,
            via: via,
            couleur: couleur,
            typeEvenement: typeEvenement,
            debut: debut,
            lieu: lieu,
            agenda: agenda,
            updatedAt: updatedAt,
            dirty: dirty,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$EvenementsTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $EvenementsTable,
    Evenement,
    $$EvenementsTableFilterComposer,
    $$EvenementsTableOrderingComposer,
    $$EvenementsTableAnnotationComposer,
    $$EvenementsTableCreateCompanionBuilder,
    $$EvenementsTableUpdateCompanionBuilder,
    (Evenement, BaseReferences<_$BaseLocale, $EvenementsTable, Evenement>),
    Evenement,
    PrefetchHooks Function()>;
typedef $$PeriodesFinanceTableCreateCompanionBuilder = PeriodesFinanceCompanion
    Function({
  required String id,
  required String mois,
  required String moisLabel,
  required double revenuBrut,
  required double depenses,
  Value<DateTime> updatedAt,
  Value<bool> dirty,
  Value<int> rowid,
});
typedef $$PeriodesFinanceTableUpdateCompanionBuilder = PeriodesFinanceCompanion
    Function({
  Value<String> id,
  Value<String> mois,
  Value<String> moisLabel,
  Value<double> revenuBrut,
  Value<double> depenses,
  Value<DateTime> updatedAt,
  Value<bool> dirty,
  Value<int> rowid,
});

class $$PeriodesFinanceTableFilterComposer
    extends Composer<_$BaseLocale, $PeriodesFinanceTable> {
  $$PeriodesFinanceTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get mois => $composableBuilder(
      column: $table.mois, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get moisLabel => $composableBuilder(
      column: $table.moisLabel, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get revenuBrut => $composableBuilder(
      column: $table.revenuBrut, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get depenses => $composableBuilder(
      column: $table.depenses, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get dirty => $composableBuilder(
      column: $table.dirty, builder: (column) => ColumnFilters(column));
}

class $$PeriodesFinanceTableOrderingComposer
    extends Composer<_$BaseLocale, $PeriodesFinanceTable> {
  $$PeriodesFinanceTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get mois => $composableBuilder(
      column: $table.mois, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get moisLabel => $composableBuilder(
      column: $table.moisLabel, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get revenuBrut => $composableBuilder(
      column: $table.revenuBrut, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get depenses => $composableBuilder(
      column: $table.depenses, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get dirty => $composableBuilder(
      column: $table.dirty, builder: (column) => ColumnOrderings(column));
}

class $$PeriodesFinanceTableAnnotationComposer
    extends Composer<_$BaseLocale, $PeriodesFinanceTable> {
  $$PeriodesFinanceTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get mois =>
      $composableBuilder(column: $table.mois, builder: (column) => column);

  GeneratedColumn<String> get moisLabel =>
      $composableBuilder(column: $table.moisLabel, builder: (column) => column);

  GeneratedColumn<double> get revenuBrut => $composableBuilder(
      column: $table.revenuBrut, builder: (column) => column);

  GeneratedColumn<double> get depenses =>
      $composableBuilder(column: $table.depenses, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);
}

class $$PeriodesFinanceTableTableManager extends RootTableManager<
    _$BaseLocale,
    $PeriodesFinanceTable,
    PeriodesFinanceData,
    $$PeriodesFinanceTableFilterComposer,
    $$PeriodesFinanceTableOrderingComposer,
    $$PeriodesFinanceTableAnnotationComposer,
    $$PeriodesFinanceTableCreateCompanionBuilder,
    $$PeriodesFinanceTableUpdateCompanionBuilder,
    (
      PeriodesFinanceData,
      BaseReferences<_$BaseLocale, $PeriodesFinanceTable, PeriodesFinanceData>
    ),
    PeriodesFinanceData,
    PrefetchHooks Function()> {
  $$PeriodesFinanceTableTableManager(
      _$BaseLocale db, $PeriodesFinanceTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PeriodesFinanceTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PeriodesFinanceTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PeriodesFinanceTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> mois = const Value.absent(),
            Value<String> moisLabel = const Value.absent(),
            Value<double> revenuBrut = const Value.absent(),
            Value<double> depenses = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> dirty = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PeriodesFinanceCompanion(
            id: id,
            mois: mois,
            moisLabel: moisLabel,
            revenuBrut: revenuBrut,
            depenses: depenses,
            updatedAt: updatedAt,
            dirty: dirty,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String mois,
            required String moisLabel,
            required double revenuBrut,
            required double depenses,
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> dirty = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PeriodesFinanceCompanion.insert(
            id: id,
            mois: mois,
            moisLabel: moisLabel,
            revenuBrut: revenuBrut,
            depenses: depenses,
            updatedAt: updatedAt,
            dirty: dirty,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$PeriodesFinanceTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $PeriodesFinanceTable,
    PeriodesFinanceData,
    $$PeriodesFinanceTableFilterComposer,
    $$PeriodesFinanceTableOrderingComposer,
    $$PeriodesFinanceTableAnnotationComposer,
    $$PeriodesFinanceTableCreateCompanionBuilder,
    $$PeriodesFinanceTableUpdateCompanionBuilder,
    (
      PeriodesFinanceData,
      BaseReferences<_$BaseLocale, $PeriodesFinanceTable, PeriodesFinanceData>
    ),
    PeriodesFinanceData,
    PrefetchHooks Function()>;
typedef $$LotsProductionTableCreateCompanionBuilder = LotsProductionCompanion
    Function({
  required String id,
  required String libelle,
  Value<String> statut,
  Value<int> cible,
  Value<int> produit,
  Value<String?> responsableId,
  Value<DateTime?> eta,
  Value<DateTime> updatedAt,
  Value<bool> dirty,
  Value<int> rowid,
});
typedef $$LotsProductionTableUpdateCompanionBuilder = LotsProductionCompanion
    Function({
  Value<String> id,
  Value<String> libelle,
  Value<String> statut,
  Value<int> cible,
  Value<int> produit,
  Value<String?> responsableId,
  Value<DateTime?> eta,
  Value<DateTime> updatedAt,
  Value<bool> dirty,
  Value<int> rowid,
});

class $$LotsProductionTableFilterComposer
    extends Composer<_$BaseLocale, $LotsProductionTable> {
  $$LotsProductionTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get libelle => $composableBuilder(
      column: $table.libelle, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get statut => $composableBuilder(
      column: $table.statut, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get cible => $composableBuilder(
      column: $table.cible, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get produit => $composableBuilder(
      column: $table.produit, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get responsableId => $composableBuilder(
      column: $table.responsableId, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get eta => $composableBuilder(
      column: $table.eta, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get dirty => $composableBuilder(
      column: $table.dirty, builder: (column) => ColumnFilters(column));
}

class $$LotsProductionTableOrderingComposer
    extends Composer<_$BaseLocale, $LotsProductionTable> {
  $$LotsProductionTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get libelle => $composableBuilder(
      column: $table.libelle, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get statut => $composableBuilder(
      column: $table.statut, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get cible => $composableBuilder(
      column: $table.cible, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get produit => $composableBuilder(
      column: $table.produit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get responsableId => $composableBuilder(
      column: $table.responsableId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get eta => $composableBuilder(
      column: $table.eta, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get dirty => $composableBuilder(
      column: $table.dirty, builder: (column) => ColumnOrderings(column));
}

class $$LotsProductionTableAnnotationComposer
    extends Composer<_$BaseLocale, $LotsProductionTable> {
  $$LotsProductionTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get libelle =>
      $composableBuilder(column: $table.libelle, builder: (column) => column);

  GeneratedColumn<String> get statut =>
      $composableBuilder(column: $table.statut, builder: (column) => column);

  GeneratedColumn<int> get cible =>
      $composableBuilder(column: $table.cible, builder: (column) => column);

  GeneratedColumn<int> get produit =>
      $composableBuilder(column: $table.produit, builder: (column) => column);

  GeneratedColumn<String> get responsableId => $composableBuilder(
      column: $table.responsableId, builder: (column) => column);

  GeneratedColumn<DateTime> get eta =>
      $composableBuilder(column: $table.eta, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);
}

class $$LotsProductionTableTableManager extends RootTableManager<
    _$BaseLocale,
    $LotsProductionTable,
    LotsProductionData,
    $$LotsProductionTableFilterComposer,
    $$LotsProductionTableOrderingComposer,
    $$LotsProductionTableAnnotationComposer,
    $$LotsProductionTableCreateCompanionBuilder,
    $$LotsProductionTableUpdateCompanionBuilder,
    (
      LotsProductionData,
      BaseReferences<_$BaseLocale, $LotsProductionTable, LotsProductionData>
    ),
    LotsProductionData,
    PrefetchHooks Function()> {
  $$LotsProductionTableTableManager(_$BaseLocale db, $LotsProductionTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LotsProductionTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LotsProductionTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LotsProductionTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> libelle = const Value.absent(),
            Value<String> statut = const Value.absent(),
            Value<int> cible = const Value.absent(),
            Value<int> produit = const Value.absent(),
            Value<String?> responsableId = const Value.absent(),
            Value<DateTime?> eta = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> dirty = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LotsProductionCompanion(
            id: id,
            libelle: libelle,
            statut: statut,
            cible: cible,
            produit: produit,
            responsableId: responsableId,
            eta: eta,
            updatedAt: updatedAt,
            dirty: dirty,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String libelle,
            Value<String> statut = const Value.absent(),
            Value<int> cible = const Value.absent(),
            Value<int> produit = const Value.absent(),
            Value<String?> responsableId = const Value.absent(),
            Value<DateTime?> eta = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> dirty = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LotsProductionCompanion.insert(
            id: id,
            libelle: libelle,
            statut: statut,
            cible: cible,
            produit: produit,
            responsableId: responsableId,
            eta: eta,
            updatedAt: updatedAt,
            dirty: dirty,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LotsProductionTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $LotsProductionTable,
    LotsProductionData,
    $$LotsProductionTableFilterComposer,
    $$LotsProductionTableOrderingComposer,
    $$LotsProductionTableAnnotationComposer,
    $$LotsProductionTableCreateCompanionBuilder,
    $$LotsProductionTableUpdateCompanionBuilder,
    (
      LotsProductionData,
      BaseReferences<_$BaseLocale, $LotsProductionTable, LotsProductionData>
    ),
    LotsProductionData,
    PrefetchHooks Function()>;
typedef $$CanauxTableCreateCompanionBuilder = CanauxCompanion Function({
  required String id,
  required String nom,
  Value<String> iconGlyph,
  Value<bool> dm,
  Value<String?> avatarInitiales,
  Value<DateTime> updatedAt,
  Value<bool> dirty,
  Value<int> rowid,
});
typedef $$CanauxTableUpdateCompanionBuilder = CanauxCompanion Function({
  Value<String> id,
  Value<String> nom,
  Value<String> iconGlyph,
  Value<bool> dm,
  Value<String?> avatarInitiales,
  Value<DateTime> updatedAt,
  Value<bool> dirty,
  Value<int> rowid,
});

class $$CanauxTableFilterComposer extends Composer<_$BaseLocale, $CanauxTable> {
  $$CanauxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get iconGlyph => $composableBuilder(
      column: $table.iconGlyph, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get dm => $composableBuilder(
      column: $table.dm, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get avatarInitiales => $composableBuilder(
      column: $table.avatarInitiales,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get dirty => $composableBuilder(
      column: $table.dirty, builder: (column) => ColumnFilters(column));
}

class $$CanauxTableOrderingComposer
    extends Composer<_$BaseLocale, $CanauxTable> {
  $$CanauxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nom => $composableBuilder(
      column: $table.nom, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get iconGlyph => $composableBuilder(
      column: $table.iconGlyph, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get dm => $composableBuilder(
      column: $table.dm, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get avatarInitiales => $composableBuilder(
      column: $table.avatarInitiales,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get dirty => $composableBuilder(
      column: $table.dirty, builder: (column) => ColumnOrderings(column));
}

class $$CanauxTableAnnotationComposer
    extends Composer<_$BaseLocale, $CanauxTable> {
  $$CanauxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nom =>
      $composableBuilder(column: $table.nom, builder: (column) => column);

  GeneratedColumn<String> get iconGlyph =>
      $composableBuilder(column: $table.iconGlyph, builder: (column) => column);

  GeneratedColumn<bool> get dm =>
      $composableBuilder(column: $table.dm, builder: (column) => column);

  GeneratedColumn<String> get avatarInitiales => $composableBuilder(
      column: $table.avatarInitiales, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);
}

class $$CanauxTableTableManager extends RootTableManager<
    _$BaseLocale,
    $CanauxTable,
    CanauxData,
    $$CanauxTableFilterComposer,
    $$CanauxTableOrderingComposer,
    $$CanauxTableAnnotationComposer,
    $$CanauxTableCreateCompanionBuilder,
    $$CanauxTableUpdateCompanionBuilder,
    (CanauxData, BaseReferences<_$BaseLocale, $CanauxTable, CanauxData>),
    CanauxData,
    PrefetchHooks Function()> {
  $$CanauxTableTableManager(_$BaseLocale db, $CanauxTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CanauxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CanauxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CanauxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> nom = const Value.absent(),
            Value<String> iconGlyph = const Value.absent(),
            Value<bool> dm = const Value.absent(),
            Value<String?> avatarInitiales = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> dirty = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CanauxCompanion(
            id: id,
            nom: nom,
            iconGlyph: iconGlyph,
            dm: dm,
            avatarInitiales: avatarInitiales,
            updatedAt: updatedAt,
            dirty: dirty,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String nom,
            Value<String> iconGlyph = const Value.absent(),
            Value<bool> dm = const Value.absent(),
            Value<String?> avatarInitiales = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> dirty = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CanauxCompanion.insert(
            id: id,
            nom: nom,
            iconGlyph: iconGlyph,
            dm: dm,
            avatarInitiales: avatarInitiales,
            updatedAt: updatedAt,
            dirty: dirty,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CanauxTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $CanauxTable,
    CanauxData,
    $$CanauxTableFilterComposer,
    $$CanauxTableOrderingComposer,
    $$CanauxTableAnnotationComposer,
    $$CanauxTableCreateCompanionBuilder,
    $$CanauxTableUpdateCompanionBuilder,
    (CanauxData, BaseReferences<_$BaseLocale, $CanauxTable, CanauxData>),
    CanauxData,
    PrefetchHooks Function()>;
typedef $$MessagesChatTableCreateCompanionBuilder = MessagesChatCompanion
    Function({
  required String id,
  required String canalId,
  required String auteur,
  required String texte,
  Value<DateTime> envoyeLe,
  Value<bool> deMoi,
  Value<bool> lu,
  Value<int> rowid,
});
typedef $$MessagesChatTableUpdateCompanionBuilder = MessagesChatCompanion
    Function({
  Value<String> id,
  Value<String> canalId,
  Value<String> auteur,
  Value<String> texte,
  Value<DateTime> envoyeLe,
  Value<bool> deMoi,
  Value<bool> lu,
  Value<int> rowid,
});

class $$MessagesChatTableFilterComposer
    extends Composer<_$BaseLocale, $MessagesChatTable> {
  $$MessagesChatTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get canalId => $composableBuilder(
      column: $table.canalId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get auteur => $composableBuilder(
      column: $table.auteur, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get texte => $composableBuilder(
      column: $table.texte, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get envoyeLe => $composableBuilder(
      column: $table.envoyeLe, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deMoi => $composableBuilder(
      column: $table.deMoi, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get lu => $composableBuilder(
      column: $table.lu, builder: (column) => ColumnFilters(column));
}

class $$MessagesChatTableOrderingComposer
    extends Composer<_$BaseLocale, $MessagesChatTable> {
  $$MessagesChatTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get canalId => $composableBuilder(
      column: $table.canalId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get auteur => $composableBuilder(
      column: $table.auteur, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get texte => $composableBuilder(
      column: $table.texte, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get envoyeLe => $composableBuilder(
      column: $table.envoyeLe, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deMoi => $composableBuilder(
      column: $table.deMoi, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get lu => $composableBuilder(
      column: $table.lu, builder: (column) => ColumnOrderings(column));
}

class $$MessagesChatTableAnnotationComposer
    extends Composer<_$BaseLocale, $MessagesChatTable> {
  $$MessagesChatTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get canalId =>
      $composableBuilder(column: $table.canalId, builder: (column) => column);

  GeneratedColumn<String> get auteur =>
      $composableBuilder(column: $table.auteur, builder: (column) => column);

  GeneratedColumn<String> get texte =>
      $composableBuilder(column: $table.texte, builder: (column) => column);

  GeneratedColumn<DateTime> get envoyeLe =>
      $composableBuilder(column: $table.envoyeLe, builder: (column) => column);

  GeneratedColumn<bool> get deMoi =>
      $composableBuilder(column: $table.deMoi, builder: (column) => column);

  GeneratedColumn<bool> get lu =>
      $composableBuilder(column: $table.lu, builder: (column) => column);
}

class $$MessagesChatTableTableManager extends RootTableManager<
    _$BaseLocale,
    $MessagesChatTable,
    MessagesChatData,
    $$MessagesChatTableFilterComposer,
    $$MessagesChatTableOrderingComposer,
    $$MessagesChatTableAnnotationComposer,
    $$MessagesChatTableCreateCompanionBuilder,
    $$MessagesChatTableUpdateCompanionBuilder,
    (
      MessagesChatData,
      BaseReferences<_$BaseLocale, $MessagesChatTable, MessagesChatData>
    ),
    MessagesChatData,
    PrefetchHooks Function()> {
  $$MessagesChatTableTableManager(_$BaseLocale db, $MessagesChatTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessagesChatTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessagesChatTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessagesChatTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> canalId = const Value.absent(),
            Value<String> auteur = const Value.absent(),
            Value<String> texte = const Value.absent(),
            Value<DateTime> envoyeLe = const Value.absent(),
            Value<bool> deMoi = const Value.absent(),
            Value<bool> lu = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MessagesChatCompanion(
            id: id,
            canalId: canalId,
            auteur: auteur,
            texte: texte,
            envoyeLe: envoyeLe,
            deMoi: deMoi,
            lu: lu,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String canalId,
            required String auteur,
            required String texte,
            Value<DateTime> envoyeLe = const Value.absent(),
            Value<bool> deMoi = const Value.absent(),
            Value<bool> lu = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MessagesChatCompanion.insert(
            id: id,
            canalId: canalId,
            auteur: auteur,
            texte: texte,
            envoyeLe: envoyeLe,
            deMoi: deMoi,
            lu: lu,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MessagesChatTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $MessagesChatTable,
    MessagesChatData,
    $$MessagesChatTableFilterComposer,
    $$MessagesChatTableOrderingComposer,
    $$MessagesChatTableAnnotationComposer,
    $$MessagesChatTableCreateCompanionBuilder,
    $$MessagesChatTableUpdateCompanionBuilder,
    (
      MessagesChatData,
      BaseReferences<_$BaseLocale, $MessagesChatTable, MessagesChatData>
    ),
    MessagesChatData,
    PrefetchHooks Function()>;
typedef $$NotificationsTableCreateCompanionBuilder = NotificationsCompanion
    Function({
  required String id,
  required String genre,
  required String titre,
  Value<String?> sousTitre,
  Value<String?> tag,
  Value<bool> lu,
  Value<DateTime> le,
  Value<int> rowid,
});
typedef $$NotificationsTableUpdateCompanionBuilder = NotificationsCompanion
    Function({
  Value<String> id,
  Value<String> genre,
  Value<String> titre,
  Value<String?> sousTitre,
  Value<String?> tag,
  Value<bool> lu,
  Value<DateTime> le,
  Value<int> rowid,
});

class $$NotificationsTableFilterComposer
    extends Composer<_$BaseLocale, $NotificationsTable> {
  $$NotificationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get genre => $composableBuilder(
      column: $table.genre, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get titre => $composableBuilder(
      column: $table.titre, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sousTitre => $composableBuilder(
      column: $table.sousTitre, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get tag => $composableBuilder(
      column: $table.tag, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get lu => $composableBuilder(
      column: $table.lu, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get le => $composableBuilder(
      column: $table.le, builder: (column) => ColumnFilters(column));
}

class $$NotificationsTableOrderingComposer
    extends Composer<_$BaseLocale, $NotificationsTable> {
  $$NotificationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get genre => $composableBuilder(
      column: $table.genre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get titre => $composableBuilder(
      column: $table.titre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sousTitre => $composableBuilder(
      column: $table.sousTitre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tag => $composableBuilder(
      column: $table.tag, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get lu => $composableBuilder(
      column: $table.lu, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get le => $composableBuilder(
      column: $table.le, builder: (column) => ColumnOrderings(column));
}

class $$NotificationsTableAnnotationComposer
    extends Composer<_$BaseLocale, $NotificationsTable> {
  $$NotificationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get genre =>
      $composableBuilder(column: $table.genre, builder: (column) => column);

  GeneratedColumn<String> get titre =>
      $composableBuilder(column: $table.titre, builder: (column) => column);

  GeneratedColumn<String> get sousTitre =>
      $composableBuilder(column: $table.sousTitre, builder: (column) => column);

  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  GeneratedColumn<bool> get lu =>
      $composableBuilder(column: $table.lu, builder: (column) => column);

  GeneratedColumn<DateTime> get le =>
      $composableBuilder(column: $table.le, builder: (column) => column);
}

class $$NotificationsTableTableManager extends RootTableManager<
    _$BaseLocale,
    $NotificationsTable,
    Notification,
    $$NotificationsTableFilterComposer,
    $$NotificationsTableOrderingComposer,
    $$NotificationsTableAnnotationComposer,
    $$NotificationsTableCreateCompanionBuilder,
    $$NotificationsTableUpdateCompanionBuilder,
    (
      Notification,
      BaseReferences<_$BaseLocale, $NotificationsTable, Notification>
    ),
    Notification,
    PrefetchHooks Function()> {
  $$NotificationsTableTableManager(_$BaseLocale db, $NotificationsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NotificationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NotificationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> genre = const Value.absent(),
            Value<String> titre = const Value.absent(),
            Value<String?> sousTitre = const Value.absent(),
            Value<String?> tag = const Value.absent(),
            Value<bool> lu = const Value.absent(),
            Value<DateTime> le = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              NotificationsCompanion(
            id: id,
            genre: genre,
            titre: titre,
            sousTitre: sousTitre,
            tag: tag,
            lu: lu,
            le: le,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String genre,
            required String titre,
            Value<String?> sousTitre = const Value.absent(),
            Value<String?> tag = const Value.absent(),
            Value<bool> lu = const Value.absent(),
            Value<DateTime> le = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              NotificationsCompanion.insert(
            id: id,
            genre: genre,
            titre: titre,
            sousTitre: sousTitre,
            tag: tag,
            lu: lu,
            le: le,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$NotificationsTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $NotificationsTable,
    Notification,
    $$NotificationsTableFilterComposer,
    $$NotificationsTableOrderingComposer,
    $$NotificationsTableAnnotationComposer,
    $$NotificationsTableCreateCompanionBuilder,
    $$NotificationsTableUpdateCompanionBuilder,
    (
      Notification,
      BaseReferences<_$BaseLocale, $NotificationsTable, Notification>
    ),
    Notification,
    PrefetchHooks Function()>;
typedef $$TypeItemsTableCreateCompanionBuilder = TypeItemsCompanion Function({
  required String id,
  required String categorie,
  required String valeur,
  required String libelle,
  Value<String?> couleur,
  Value<int> ordre,
  Value<bool> actif,
  Value<DateTime> updatedAt,
  Value<bool> dirty,
  Value<int> rowid,
});
typedef $$TypeItemsTableUpdateCompanionBuilder = TypeItemsCompanion Function({
  Value<String> id,
  Value<String> categorie,
  Value<String> valeur,
  Value<String> libelle,
  Value<String?> couleur,
  Value<int> ordre,
  Value<bool> actif,
  Value<DateTime> updatedAt,
  Value<bool> dirty,
  Value<int> rowid,
});

class $$TypeItemsTableFilterComposer
    extends Composer<_$BaseLocale, $TypeItemsTable> {
  $$TypeItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get categorie => $composableBuilder(
      column: $table.categorie, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get valeur => $composableBuilder(
      column: $table.valeur, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get libelle => $composableBuilder(
      column: $table.libelle, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get couleur => $composableBuilder(
      column: $table.couleur, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get ordre => $composableBuilder(
      column: $table.ordre, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get actif => $composableBuilder(
      column: $table.actif, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get dirty => $composableBuilder(
      column: $table.dirty, builder: (column) => ColumnFilters(column));
}

class $$TypeItemsTableOrderingComposer
    extends Composer<_$BaseLocale, $TypeItemsTable> {
  $$TypeItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get categorie => $composableBuilder(
      column: $table.categorie, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get valeur => $composableBuilder(
      column: $table.valeur, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get libelle => $composableBuilder(
      column: $table.libelle, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get couleur => $composableBuilder(
      column: $table.couleur, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get ordre => $composableBuilder(
      column: $table.ordre, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get actif => $composableBuilder(
      column: $table.actif, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get dirty => $composableBuilder(
      column: $table.dirty, builder: (column) => ColumnOrderings(column));
}

class $$TypeItemsTableAnnotationComposer
    extends Composer<_$BaseLocale, $TypeItemsTable> {
  $$TypeItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get categorie =>
      $composableBuilder(column: $table.categorie, builder: (column) => column);

  GeneratedColumn<String> get valeur =>
      $composableBuilder(column: $table.valeur, builder: (column) => column);

  GeneratedColumn<String> get libelle =>
      $composableBuilder(column: $table.libelle, builder: (column) => column);

  GeneratedColumn<String> get couleur =>
      $composableBuilder(column: $table.couleur, builder: (column) => column);

  GeneratedColumn<int> get ordre =>
      $composableBuilder(column: $table.ordre, builder: (column) => column);

  GeneratedColumn<bool> get actif =>
      $composableBuilder(column: $table.actif, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get dirty =>
      $composableBuilder(column: $table.dirty, builder: (column) => column);
}

class $$TypeItemsTableTableManager extends RootTableManager<
    _$BaseLocale,
    $TypeItemsTable,
    TypeItem,
    $$TypeItemsTableFilterComposer,
    $$TypeItemsTableOrderingComposer,
    $$TypeItemsTableAnnotationComposer,
    $$TypeItemsTableCreateCompanionBuilder,
    $$TypeItemsTableUpdateCompanionBuilder,
    (TypeItem, BaseReferences<_$BaseLocale, $TypeItemsTable, TypeItem>),
    TypeItem,
    PrefetchHooks Function()> {
  $$TypeItemsTableTableManager(_$BaseLocale db, $TypeItemsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TypeItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TypeItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TypeItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> categorie = const Value.absent(),
            Value<String> valeur = const Value.absent(),
            Value<String> libelle = const Value.absent(),
            Value<String?> couleur = const Value.absent(),
            Value<int> ordre = const Value.absent(),
            Value<bool> actif = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> dirty = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TypeItemsCompanion(
            id: id,
            categorie: categorie,
            valeur: valeur,
            libelle: libelle,
            couleur: couleur,
            ordre: ordre,
            actif: actif,
            updatedAt: updatedAt,
            dirty: dirty,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String categorie,
            required String valeur,
            required String libelle,
            Value<String?> couleur = const Value.absent(),
            Value<int> ordre = const Value.absent(),
            Value<bool> actif = const Value.absent(),
            Value<DateTime> updatedAt = const Value.absent(),
            Value<bool> dirty = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TypeItemsCompanion.insert(
            id: id,
            categorie: categorie,
            valeur: valeur,
            libelle: libelle,
            couleur: couleur,
            ordre: ordre,
            actif: actif,
            updatedAt: updatedAt,
            dirty: dirty,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TypeItemsTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $TypeItemsTable,
    TypeItem,
    $$TypeItemsTableFilterComposer,
    $$TypeItemsTableOrderingComposer,
    $$TypeItemsTableAnnotationComposer,
    $$TypeItemsTableCreateCompanionBuilder,
    $$TypeItemsTableUpdateCompanionBuilder,
    (TypeItem, BaseReferences<_$BaseLocale, $TypeItemsTable, TypeItem>),
    TypeItem,
    PrefetchHooks Function()>;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> id,
  required String entite,
  required String entiteId,
  required String operation,
  required String payloadJson,
  Value<DateTime> enqueuedAt,
  Value<int> tentatives,
  Value<DateTime?> prochaineTentative,
  Value<String?> derniereErreur,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> id,
  Value<String> entite,
  Value<String> entiteId,
  Value<String> operation,
  Value<String> payloadJson,
  Value<DateTime> enqueuedAt,
  Value<int> tentatives,
  Value<DateTime?> prochaineTentative,
  Value<String?> derniereErreur,
});

class $$OutboxTableFilterComposer extends Composer<_$BaseLocale, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entite => $composableBuilder(
      column: $table.entite, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entiteId => $composableBuilder(
      column: $table.entiteId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get operation => $composableBuilder(
      column: $table.operation, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get enqueuedAt => $composableBuilder(
      column: $table.enqueuedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get tentatives => $composableBuilder(
      column: $table.tentatives, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get prochaineTentative => $composableBuilder(
      column: $table.prochaineTentative,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get derniereErreur => $composableBuilder(
      column: $table.derniereErreur,
      builder: (column) => ColumnFilters(column));
}

class $$OutboxTableOrderingComposer
    extends Composer<_$BaseLocale, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entite => $composableBuilder(
      column: $table.entite, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entiteId => $composableBuilder(
      column: $table.entiteId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get operation => $composableBuilder(
      column: $table.operation, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get enqueuedAt => $composableBuilder(
      column: $table.enqueuedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get tentatives => $composableBuilder(
      column: $table.tentatives, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get prochaineTentative => $composableBuilder(
      column: $table.prochaineTentative,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get derniereErreur => $composableBuilder(
      column: $table.derniereErreur,
      builder: (column) => ColumnOrderings(column));
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$BaseLocale, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get entite =>
      $composableBuilder(column: $table.entite, builder: (column) => column);

  GeneratedColumn<String> get entiteId =>
      $composableBuilder(column: $table.entiteId, builder: (column) => column);

  GeneratedColumn<String> get operation =>
      $composableBuilder(column: $table.operation, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<DateTime> get enqueuedAt => $composableBuilder(
      column: $table.enqueuedAt, builder: (column) => column);

  GeneratedColumn<int> get tentatives => $composableBuilder(
      column: $table.tentatives, builder: (column) => column);

  GeneratedColumn<DateTime> get prochaineTentative => $composableBuilder(
      column: $table.prochaineTentative, builder: (column) => column);

  GeneratedColumn<String> get derniereErreur => $composableBuilder(
      column: $table.derniereErreur, builder: (column) => column);
}

class $$OutboxTableTableManager extends RootTableManager<
    _$BaseLocale,
    $OutboxTable,
    OutboxData,
    $$OutboxTableFilterComposer,
    $$OutboxTableOrderingComposer,
    $$OutboxTableAnnotationComposer,
    $$OutboxTableCreateCompanionBuilder,
    $$OutboxTableUpdateCompanionBuilder,
    (OutboxData, BaseReferences<_$BaseLocale, $OutboxTable, OutboxData>),
    OutboxData,
    PrefetchHooks Function()> {
  $$OutboxTableTableManager(_$BaseLocale db, $OutboxTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> entite = const Value.absent(),
            Value<String> entiteId = const Value.absent(),
            Value<String> operation = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<DateTime> enqueuedAt = const Value.absent(),
            Value<int> tentatives = const Value.absent(),
            Value<DateTime?> prochaineTentative = const Value.absent(),
            Value<String?> derniereErreur = const Value.absent(),
          }) =>
              OutboxCompanion(
            id: id,
            entite: entite,
            entiteId: entiteId,
            operation: operation,
            payloadJson: payloadJson,
            enqueuedAt: enqueuedAt,
            tentatives: tentatives,
            prochaineTentative: prochaineTentative,
            derniereErreur: derniereErreur,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String entite,
            required String entiteId,
            required String operation,
            required String payloadJson,
            Value<DateTime> enqueuedAt = const Value.absent(),
            Value<int> tentatives = const Value.absent(),
            Value<DateTime?> prochaineTentative = const Value.absent(),
            Value<String?> derniereErreur = const Value.absent(),
          }) =>
              OutboxCompanion.insert(
            id: id,
            entite: entite,
            entiteId: entiteId,
            operation: operation,
            payloadJson: payloadJson,
            enqueuedAt: enqueuedAt,
            tentatives: tentatives,
            prochaineTentative: prochaineTentative,
            derniereErreur: derniereErreur,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$OutboxTableProcessedTableManager = ProcessedTableManager<
    _$BaseLocale,
    $OutboxTable,
    OutboxData,
    $$OutboxTableFilterComposer,
    $$OutboxTableOrderingComposer,
    $$OutboxTableAnnotationComposer,
    $$OutboxTableCreateCompanionBuilder,
    $$OutboxTableUpdateCompanionBuilder,
    (OutboxData, BaseReferences<_$BaseLocale, $OutboxTable, OutboxData>),
    OutboxData,
    PrefetchHooks Function()>;

class $BaseLocaleManager {
  final _$BaseLocale _db;
  $BaseLocaleManager(this._db);
  $$VentesTableTableManager get ventes =>
      $$VentesTableTableManager(_db, _db.ventes);
  $$LignesPanierTableTableManager get lignesPanier =>
      $$LignesPanierTableTableManager(_db, _db.lignesPanier);
  $$SyncEnAttenteTableTableManager get syncEnAttente =>
      $$SyncEnAttenteTableTableManager(_db, _db.syncEnAttente);
  $$UtilisateursTableTableManager get utilisateurs =>
      $$UtilisateursTableTableManager(_db, _db.utilisateurs);
  $$BoutiquesTableTableManager get boutiques =>
      $$BoutiquesTableTableManager(_db, _db.boutiques);
  $$MatieresTableTableManager get matieres =>
      $$MatieresTableTableManager(_db, _db.matieres);
  $$MouvementsStockTableTableManager get mouvementsStock =>
      $$MouvementsStockTableTableManager(_db, _db.mouvementsStock);
  $$EvenementsTableTableManager get evenements =>
      $$EvenementsTableTableManager(_db, _db.evenements);
  $$PeriodesFinanceTableTableManager get periodesFinance =>
      $$PeriodesFinanceTableTableManager(_db, _db.periodesFinance);
  $$LotsProductionTableTableManager get lotsProduction =>
      $$LotsProductionTableTableManager(_db, _db.lotsProduction);
  $$CanauxTableTableManager get canaux =>
      $$CanauxTableTableManager(_db, _db.canaux);
  $$MessagesChatTableTableManager get messagesChat =>
      $$MessagesChatTableTableManager(_db, _db.messagesChat);
  $$NotificationsTableTableManager get notifications =>
      $$NotificationsTableTableManager(_db, _db.notifications);
  $$TypeItemsTableTableManager get typeItems =>
      $$TypeItemsTableTableManager(_db, _db.typeItems);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
}

mixin _$DaoUtilisateursMixin on DatabaseAccessor<BaseLocale> {
  $UtilisateursTable get utilisateurs => attachedDatabase.utilisateurs;
  DaoUtilisateursManager get managers => DaoUtilisateursManager(this);
}

class DaoUtilisateursManager {
  final _$DaoUtilisateursMixin _db;
  DaoUtilisateursManager(this._db);
  $$UtilisateursTableTableManager get utilisateurs =>
      $$UtilisateursTableTableManager(_db.attachedDatabase, _db.utilisateurs);
}

mixin _$DaoBoutiquesMixin on DatabaseAccessor<BaseLocale> {
  $BoutiquesTable get boutiques => attachedDatabase.boutiques;
  DaoBoutiquesManager get managers => DaoBoutiquesManager(this);
}

class DaoBoutiquesManager {
  final _$DaoBoutiquesMixin _db;
  DaoBoutiquesManager(this._db);
  $$BoutiquesTableTableManager get boutiques =>
      $$BoutiquesTableTableManager(_db.attachedDatabase, _db.boutiques);
}

mixin _$DaoMatieresMixin on DatabaseAccessor<BaseLocale> {
  $MatieresTable get matieres => attachedDatabase.matieres;
  $MouvementsStockTable get mouvementsStock => attachedDatabase.mouvementsStock;
  DaoMatieresManager get managers => DaoMatieresManager(this);
}

class DaoMatieresManager {
  final _$DaoMatieresMixin _db;
  DaoMatieresManager(this._db);
  $$MatieresTableTableManager get matieres =>
      $$MatieresTableTableManager(_db.attachedDatabase, _db.matieres);
  $$MouvementsStockTableTableManager get mouvementsStock =>
      $$MouvementsStockTableTableManager(
          _db.attachedDatabase, _db.mouvementsStock);
}

mixin _$DaoEvenementsMixin on DatabaseAccessor<BaseLocale> {
  $EvenementsTable get evenements => attachedDatabase.evenements;
  DaoEvenementsManager get managers => DaoEvenementsManager(this);
}

class DaoEvenementsManager {
  final _$DaoEvenementsMixin _db;
  DaoEvenementsManager(this._db);
  $$EvenementsTableTableManager get evenements =>
      $$EvenementsTableTableManager(_db.attachedDatabase, _db.evenements);
}

mixin _$DaoFinanceMixin on DatabaseAccessor<BaseLocale> {
  $PeriodesFinanceTable get periodesFinance => attachedDatabase.periodesFinance;
  DaoFinanceManager get managers => DaoFinanceManager(this);
}

class DaoFinanceManager {
  final _$DaoFinanceMixin _db;
  DaoFinanceManager(this._db);
  $$PeriodesFinanceTableTableManager get periodesFinance =>
      $$PeriodesFinanceTableTableManager(
          _db.attachedDatabase, _db.periodesFinance);
}

mixin _$DaoProductionMixin on DatabaseAccessor<BaseLocale> {
  $LotsProductionTable get lotsProduction => attachedDatabase.lotsProduction;
  DaoProductionManager get managers => DaoProductionManager(this);
}

class DaoProductionManager {
  final _$DaoProductionMixin _db;
  DaoProductionManager(this._db);
  $$LotsProductionTableTableManager get lotsProduction =>
      $$LotsProductionTableTableManager(
          _db.attachedDatabase, _db.lotsProduction);
}

mixin _$DaoChatMixin on DatabaseAccessor<BaseLocale> {
  $CanauxTable get canaux => attachedDatabase.canaux;
  $MessagesChatTable get messagesChat => attachedDatabase.messagesChat;
  DaoChatManager get managers => DaoChatManager(this);
}

class DaoChatManager {
  final _$DaoChatMixin _db;
  DaoChatManager(this._db);
  $$CanauxTableTableManager get canaux =>
      $$CanauxTableTableManager(_db.attachedDatabase, _db.canaux);
  $$MessagesChatTableTableManager get messagesChat =>
      $$MessagesChatTableTableManager(_db.attachedDatabase, _db.messagesChat);
}

mixin _$DaoNotificationsMixin on DatabaseAccessor<BaseLocale> {
  $NotificationsTable get notifications => attachedDatabase.notifications;
  DaoNotificationsManager get managers => DaoNotificationsManager(this);
}

class DaoNotificationsManager {
  final _$DaoNotificationsMixin _db;
  DaoNotificationsManager(this._db);
  $$NotificationsTableTableManager get notifications =>
      $$NotificationsTableTableManager(_db.attachedDatabase, _db.notifications);
}

mixin _$DaoTypesMixin on DatabaseAccessor<BaseLocale> {
  $TypeItemsTable get typeItems => attachedDatabase.typeItems;
  DaoTypesManager get managers => DaoTypesManager(this);
}

class DaoTypesManager {
  final _$DaoTypesMixin _db;
  DaoTypesManager(this._db);
  $$TypeItemsTableTableManager get typeItems =>
      $$TypeItemsTableTableManager(_db.attachedDatabase, _db.typeItems);
}

mixin _$DaoVentesMixin on DatabaseAccessor<BaseLocale> {
  $VentesTable get ventes => attachedDatabase.ventes;
  DaoVentesManager get managers => DaoVentesManager(this);
}

class DaoVentesManager {
  final _$DaoVentesMixin _db;
  DaoVentesManager(this._db);
  $$VentesTableTableManager get ventes =>
      $$VentesTableTableManager(_db.attachedDatabase, _db.ventes);
}

mixin _$DaoOutboxMixin on DatabaseAccessor<BaseLocale> {
  $OutboxTable get outbox => attachedDatabase.outbox;
  DaoOutboxManager get managers => DaoOutboxManager(this);
}

class DaoOutboxManager {
  final _$DaoOutboxMixin _db;
  DaoOutboxManager(this._db);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db.attachedDatabase, _db.outbox);
}
