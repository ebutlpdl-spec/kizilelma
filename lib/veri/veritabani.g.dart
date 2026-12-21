// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'veritabani.dart';

// ignore_for_file: type=lint
class $SoruKayitlariTable extends SoruKayitlari
    with TableInfo<$SoruKayitlariTable, SoruKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SoruKayitlariTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guncellendiMeta = const VerificationMeta(
    'guncellendi',
  );
  @override
  late final GeneratedColumn<DateTime> guncellendi = GeneratedColumn<DateTime>(
    'guncellendi',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _silindiMeta = const VerificationMeta(
    'silindi',
  );
  @override
  late final GeneratedColumn<bool> silindi = GeneratedColumn<bool>(
    'silindi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("silindi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _kirliMeta = const VerificationMeta('kirli');
  @override
  late final GeneratedColumn<bool> kirli = GeneratedColumn<bool>(
    'kirli',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("kirli" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _tarihMeta = const VerificationMeta('tarih');
  @override
  late final GeneratedColumn<DateTime> tarih = GeneratedColumn<DateTime>(
    'tarih',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gunMeta = const VerificationMeta('gun');
  @override
  late final GeneratedColumn<String> gun = GeneratedColumn<String>(
    'gun',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _alanMeta = const VerificationMeta('alan');
  @override
  late final GeneratedColumn<String> alan = GeneratedColumn<String>(
    'alan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dersMeta = const VerificationMeta('ders');
  @override
  late final GeneratedColumn<String> ders = GeneratedColumn<String>(
    'ders',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _konuMeta = const VerificationMeta('konu');
  @override
  late final GeneratedColumn<String> konu = GeneratedColumn<String>(
    'konu',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kaynakIdMeta = const VerificationMeta(
    'kaynakId',
  );
  @override
  late final GeneratedColumn<String> kaynakId = GeneratedColumn<String>(
    'kaynak_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mufredatMeta = const VerificationMeta(
    'mufredat',
  );
  @override
  late final GeneratedColumn<String> mufredat = GeneratedColumn<String>(
    'mufredat',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sureDkMeta = const VerificationMeta('sureDk');
  @override
  late final GeneratedColumn<int> sureDk = GeneratedColumn<int>(
    'sure_dk',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dogruMeta = const VerificationMeta('dogru');
  @override
  late final GeneratedColumn<int> dogru = GeneratedColumn<int>(
    'dogru',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _yanlisMeta = const VerificationMeta('yanlis');
  @override
  late final GeneratedColumn<int> yanlis = GeneratedColumn<int>(
    'yanlis',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bosMeta = const VerificationMeta('bos');
  @override
  late final GeneratedColumn<int> bos = GeneratedColumn<int>(
    'bos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bilgiEksigiMeta = const VerificationMeta(
    'bilgiEksigi',
  );
  @override
  late final GeneratedColumn<int> bilgiEksigi = GeneratedColumn<int>(
    'bilgi_eksigi',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _islemHatasiMeta = const VerificationMeta(
    'islemHatasi',
  );
  @override
  late final GeneratedColumn<int> islemHatasi = GeneratedColumn<int>(
    'islem_hatasi',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dikkatMeta = const VerificationMeta('dikkat');
  @override
  late final GeneratedColumn<int> dikkat = GeneratedColumn<int>(
    'dikkat',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sureYetmediMeta = const VerificationMeta(
    'sureYetmedi',
  );
  @override
  late final GeneratedColumn<int> sureYetmedi = GeneratedColumn<int>(
    'sure_yetmedi',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guncellendi,
    silindi,
    kirli,
    tarih,
    gun,
    alan,
    ders,
    konu,
    kaynakId,
    mufredat,
    sureDk,
    dogru,
    yanlis,
    bos,
    bilgiEksigi,
    islemHatasi,
    dikkat,
    sureYetmedi,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'soru_kayitlari';
  @override
  VerificationContext validateIntegrity(
    Insertable<SoruKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('guncellendi')) {
      context.handle(
        _guncellendiMeta,
        guncellendi.isAcceptableOrUnknown(
          data['guncellendi']!,
          _guncellendiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_guncellendiMeta);
    }
    if (data.containsKey('silindi')) {
      context.handle(
        _silindiMeta,
        silindi.isAcceptableOrUnknown(data['silindi']!, _silindiMeta),
      );
    }
    if (data.containsKey('kirli')) {
      context.handle(
        _kirliMeta,
        kirli.isAcceptableOrUnknown(data['kirli']!, _kirliMeta),
      );
    }
    if (data.containsKey('tarih')) {
      context.handle(
        _tarihMeta,
        tarih.isAcceptableOrUnknown(data['tarih']!, _tarihMeta),
      );
    } else if (isInserting) {
      context.missing(_tarihMeta);
    }
    if (data.containsKey('gun')) {
      context.handle(
        _gunMeta,
        gun.isAcceptableOrUnknown(data['gun']!, _gunMeta),
      );
    } else if (isInserting) {
      context.missing(_gunMeta);
    }
    if (data.containsKey('alan')) {
      context.handle(
        _alanMeta,
        alan.isAcceptableOrUnknown(data['alan']!, _alanMeta),
      );
    } else if (isInserting) {
      context.missing(_alanMeta);
    }
    if (data.containsKey('ders')) {
      context.handle(
        _dersMeta,
        ders.isAcceptableOrUnknown(data['ders']!, _dersMeta),
      );
    } else if (isInserting) {
      context.missing(_dersMeta);
    }
    if (data.containsKey('konu')) {
      context.handle(
        _konuMeta,
        konu.isAcceptableOrUnknown(data['konu']!, _konuMeta),
      );
    }
    if (data.containsKey('kaynak_id')) {
      context.handle(
        _kaynakIdMeta,
        kaynakId.isAcceptableOrUnknown(data['kaynak_id']!, _kaynakIdMeta),
      );
    }
    if (data.containsKey('mufredat')) {
      context.handle(
        _mufredatMeta,
        mufredat.isAcceptableOrUnknown(data['mufredat']!, _mufredatMeta),
      );
    }
    if (data.containsKey('sure_dk')) {
      context.handle(
        _sureDkMeta,
        sureDk.isAcceptableOrUnknown(data['sure_dk']!, _sureDkMeta),
      );
    }
    if (data.containsKey('dogru')) {
      context.handle(
        _dogruMeta,
        dogru.isAcceptableOrUnknown(data['dogru']!, _dogruMeta),
      );
    }
    if (data.containsKey('yanlis')) {
      context.handle(
        _yanlisMeta,
        yanlis.isAcceptableOrUnknown(data['yanlis']!, _yanlisMeta),
      );
    }
    if (data.containsKey('bos')) {
      context.handle(
        _bosMeta,
        bos.isAcceptableOrUnknown(data['bos']!, _bosMeta),
      );
    }
    if (data.containsKey('bilgi_eksigi')) {
      context.handle(
        _bilgiEksigiMeta,
        bilgiEksigi.isAcceptableOrUnknown(
          data['bilgi_eksigi']!,
          _bilgiEksigiMeta,
        ),
      );
    }
    if (data.containsKey('islem_hatasi')) {
      context.handle(
        _islemHatasiMeta,
        islemHatasi.isAcceptableOrUnknown(
          data['islem_hatasi']!,
          _islemHatasiMeta,
        ),
      );
    }
    if (data.containsKey('dikkat')) {
      context.handle(
        _dikkatMeta,
        dikkat.isAcceptableOrUnknown(data['dikkat']!, _dikkatMeta),
      );
    }
    if (data.containsKey('sure_yetmedi')) {
      context.handle(
        _sureYetmediMeta,
        sureYetmedi.isAcceptableOrUnknown(
          data['sure_yetmedi']!,
          _sureYetmediMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SoruKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SoruKaydi(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      guncellendi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}guncellendi'],
      )!,
      silindi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}silindi'],
      )!,
      kirli: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}kirli'],
      )!,
      tarih: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tarih'],
      )!,
      gun: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gun'],
      )!,
      alan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alan'],
      )!,
      ders: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ders'],
      )!,
      konu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}konu'],
      ),
      kaynakId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kaynak_id'],
      ),
      mufredat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mufredat'],
      ),
      sureDk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sure_dk'],
      )!,
      dogru: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dogru'],
      )!,
      yanlis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}yanlis'],
      )!,
      bos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bos'],
      )!,
      bilgiEksigi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bilgi_eksigi'],
      )!,
      islemHatasi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}islem_hatasi'],
      )!,
      dikkat: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}dikkat'],
      )!,
      sureYetmedi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sure_yetmedi'],
      )!,
    );
  }

  @override
  $SoruKayitlariTable createAlias(String alias) {
    return $SoruKayitlariTable(attachedDatabase, alias);
  }
}

class SoruKaydi extends DataClass implements Insertable<SoruKaydi> {
  final String id;
  final DateTime guncellendi;
  final bool silindi;
  final bool kirli;
  final DateTime tarih;
  final String gun;
  final String alan;
  final String ders;
  final String? konu;
  final String? kaynakId;

  /// klasik / maarif (boşsa klasik). Sürüm 2'de eklendi.
  final String? mufredat;
  final int sureDk;
  final int dogru;
  final int yanlis;
  final int bos;
  final int bilgiEksigi;
  final int islemHatasi;
  final int dikkat;
  final int sureYetmedi;
  const SoruKaydi({
    required this.id,
    required this.guncellendi,
    required this.silindi,
    required this.kirli,
    required this.tarih,
    required this.gun,
    required this.alan,
    required this.ders,
    this.konu,
    this.kaynakId,
    this.mufredat,
    required this.sureDk,
    required this.dogru,
    required this.yanlis,
    required this.bos,
    required this.bilgiEksigi,
    required this.islemHatasi,
    required this.dikkat,
    required this.sureYetmedi,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['guncellendi'] = Variable<DateTime>(guncellendi);
    map['silindi'] = Variable<bool>(silindi);
    map['kirli'] = Variable<bool>(kirli);
    map['tarih'] = Variable<DateTime>(tarih);
    map['gun'] = Variable<String>(gun);
    map['alan'] = Variable<String>(alan);
    map['ders'] = Variable<String>(ders);
    if (!nullToAbsent || konu != null) {
      map['konu'] = Variable<String>(konu);
    }
    if (!nullToAbsent || kaynakId != null) {
      map['kaynak_id'] = Variable<String>(kaynakId);
    }
    if (!nullToAbsent || mufredat != null) {
      map['mufredat'] = Variable<String>(mufredat);
    }
    map['sure_dk'] = Variable<int>(sureDk);
    map['dogru'] = Variable<int>(dogru);
    map['yanlis'] = Variable<int>(yanlis);
    map['bos'] = Variable<int>(bos);
    map['bilgi_eksigi'] = Variable<int>(bilgiEksigi);
    map['islem_hatasi'] = Variable<int>(islemHatasi);
    map['dikkat'] = Variable<int>(dikkat);
    map['sure_yetmedi'] = Variable<int>(sureYetmedi);
    return map;
  }

  SoruKayitlariCompanion toCompanion(bool nullToAbsent) {
    return SoruKayitlariCompanion(
      id: Value(id),
      guncellendi: Value(guncellendi),
      silindi: Value(silindi),
      kirli: Value(kirli),
      tarih: Value(tarih),
      gun: Value(gun),
      alan: Value(alan),
      ders: Value(ders),
      konu: konu == null && nullToAbsent ? const Value.absent() : Value(konu),
      kaynakId: kaynakId == null && nullToAbsent
          ? const Value.absent()
          : Value(kaynakId),
      mufredat: mufredat == null && nullToAbsent
          ? const Value.absent()
          : Value(mufredat),
      sureDk: Value(sureDk),
      dogru: Value(dogru),
      yanlis: Value(yanlis),
      bos: Value(bos),
      bilgiEksigi: Value(bilgiEksigi),
      islemHatasi: Value(islemHatasi),
      dikkat: Value(dikkat),
      sureYetmedi: Value(sureYetmedi),
    );
  }

  factory SoruKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SoruKaydi(
      id: serializer.fromJson<String>(json['id']),
      guncellendi: serializer.fromJson<DateTime>(json['guncellendi']),
      silindi: serializer.fromJson<bool>(json['silindi']),
      kirli: serializer.fromJson<bool>(json['kirli']),
      tarih: serializer.fromJson<DateTime>(json['tarih']),
      gun: serializer.fromJson<String>(json['gun']),
      alan: serializer.fromJson<String>(json['alan']),
      ders: serializer.fromJson<String>(json['ders']),
      konu: serializer.fromJson<String?>(json['konu']),
      kaynakId: serializer.fromJson<String?>(json['kaynakId']),
      mufredat: serializer.fromJson<String?>(json['mufredat']),
      sureDk: serializer.fromJson<int>(json['sureDk']),
      dogru: serializer.fromJson<int>(json['dogru']),
      yanlis: serializer.fromJson<int>(json['yanlis']),
      bos: serializer.fromJson<int>(json['bos']),
      bilgiEksigi: serializer.fromJson<int>(json['bilgiEksigi']),
      islemHatasi: serializer.fromJson<int>(json['islemHatasi']),
      dikkat: serializer.fromJson<int>(json['dikkat']),
      sureYetmedi: serializer.fromJson<int>(json['sureYetmedi']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'guncellendi': serializer.toJson<DateTime>(guncellendi),
      'silindi': serializer.toJson<bool>(silindi),
      'kirli': serializer.toJson<bool>(kirli),
      'tarih': serializer.toJson<DateTime>(tarih),
      'gun': serializer.toJson<String>(gun),
      'alan': serializer.toJson<String>(alan),
      'ders': serializer.toJson<String>(ders),
      'konu': serializer.toJson<String?>(konu),
      'kaynakId': serializer.toJson<String?>(kaynakId),
      'mufredat': serializer.toJson<String?>(mufredat),
      'sureDk': serializer.toJson<int>(sureDk),
      'dogru': serializer.toJson<int>(dogru),
      'yanlis': serializer.toJson<int>(yanlis),
      'bos': serializer.toJson<int>(bos),
      'bilgiEksigi': serializer.toJson<int>(bilgiEksigi),
      'islemHatasi': serializer.toJson<int>(islemHatasi),
      'dikkat': serializer.toJson<int>(dikkat),
      'sureYetmedi': serializer.toJson<int>(sureYetmedi),
    };
  }

  SoruKaydi copyWith({
    String? id,
    DateTime? guncellendi,
    bool? silindi,
    bool? kirli,
    DateTime? tarih,
    String? gun,
    String? alan,
    String? ders,
    Value<String?> konu = const Value.absent(),
    Value<String?> kaynakId = const Value.absent(),
    Value<String?> mufredat = const Value.absent(),
    int? sureDk,
    int? dogru,
    int? yanlis,
    int? bos,
    int? bilgiEksigi,
    int? islemHatasi,
    int? dikkat,
    int? sureYetmedi,
  }) => SoruKaydi(
    id: id ?? this.id,
    guncellendi: guncellendi ?? this.guncellendi,
    silindi: silindi ?? this.silindi,
    kirli: kirli ?? this.kirli,
    tarih: tarih ?? this.tarih,
    gun: gun ?? this.gun,
    alan: alan ?? this.alan,
    ders: ders ?? this.ders,
    konu: konu.present ? konu.value : this.konu,
    kaynakId: kaynakId.present ? kaynakId.value : this.kaynakId,
    mufredat: mufredat.present ? mufredat.value : this.mufredat,
    sureDk: sureDk ?? this.sureDk,
    dogru: dogru ?? this.dogru,
    yanlis: yanlis ?? this.yanlis,
    bos: bos ?? this.bos,
    bilgiEksigi: bilgiEksigi ?? this.bilgiEksigi,
    islemHatasi: islemHatasi ?? this.islemHatasi,
    dikkat: dikkat ?? this.dikkat,
    sureYetmedi: sureYetmedi ?? this.sureYetmedi,
  );
  SoruKaydi copyWithCompanion(SoruKayitlariCompanion data) {
    return SoruKaydi(
      id: data.id.present ? data.id.value : this.id,
      guncellendi: data.guncellendi.present
          ? data.guncellendi.value
          : this.guncellendi,
      silindi: data.silindi.present ? data.silindi.value : this.silindi,
      kirli: data.kirli.present ? data.kirli.value : this.kirli,
      tarih: data.tarih.present ? data.tarih.value : this.tarih,
      gun: data.gun.present ? data.gun.value : this.gun,
      alan: data.alan.present ? data.alan.value : this.alan,
      ders: data.ders.present ? data.ders.value : this.ders,
      konu: data.konu.present ? data.konu.value : this.konu,
      kaynakId: data.kaynakId.present ? data.kaynakId.value : this.kaynakId,
      mufredat: data.mufredat.present ? data.mufredat.value : this.mufredat,
      sureDk: data.sureDk.present ? data.sureDk.value : this.sureDk,
      dogru: data.dogru.present ? data.dogru.value : this.dogru,
      yanlis: data.yanlis.present ? data.yanlis.value : this.yanlis,
      bos: data.bos.present ? data.bos.value : this.bos,
      bilgiEksigi: data.bilgiEksigi.present
          ? data.bilgiEksigi.value
          : this.bilgiEksigi,
      islemHatasi: data.islemHatasi.present
          ? data.islemHatasi.value
          : this.islemHatasi,
      dikkat: data.dikkat.present ? data.dikkat.value : this.dikkat,
      sureYetmedi: data.sureYetmedi.present
          ? data.sureYetmedi.value
          : this.sureYetmedi,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SoruKaydi(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('tarih: $tarih, ')
          ..write('gun: $gun, ')
          ..write('alan: $alan, ')
          ..write('ders: $ders, ')
          ..write('konu: $konu, ')
          ..write('kaynakId: $kaynakId, ')
          ..write('mufredat: $mufredat, ')
          ..write('sureDk: $sureDk, ')
          ..write('dogru: $dogru, ')
          ..write('yanlis: $yanlis, ')
          ..write('bos: $bos, ')
          ..write('bilgiEksigi: $bilgiEksigi, ')
          ..write('islemHatasi: $islemHatasi, ')
          ..write('dikkat: $dikkat, ')
          ..write('sureYetmedi: $sureYetmedi')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    guncellendi,
    silindi,
    kirli,
    tarih,
    gun,
    alan,
    ders,
    konu,
    kaynakId,
    mufredat,
    sureDk,
    dogru,
    yanlis,
    bos,
    bilgiEksigi,
    islemHatasi,
    dikkat,
    sureYetmedi,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SoruKaydi &&
          other.id == this.id &&
          other.guncellendi == this.guncellendi &&
          other.silindi == this.silindi &&
          other.kirli == this.kirli &&
          other.tarih == this.tarih &&
          other.gun == this.gun &&
          other.alan == this.alan &&
          other.ders == this.ders &&
          other.konu == this.konu &&
          other.kaynakId == this.kaynakId &&
          other.mufredat == this.mufredat &&
          other.sureDk == this.sureDk &&
          other.dogru == this.dogru &&
          other.yanlis == this.yanlis &&
          other.bos == this.bos &&
          other.bilgiEksigi == this.bilgiEksigi &&
          other.islemHatasi == this.islemHatasi &&
          other.dikkat == this.dikkat &&
          other.sureYetmedi == this.sureYetmedi);
}

class SoruKayitlariCompanion extends UpdateCompanion<SoruKaydi> {
  final Value<String> id;
  final Value<DateTime> guncellendi;
  final Value<bool> silindi;
  final Value<bool> kirli;
  final Value<DateTime> tarih;
  final Value<String> gun;
  final Value<String> alan;
  final Value<String> ders;
  final Value<String?> konu;
  final Value<String?> kaynakId;
  final Value<String?> mufredat;
  final Value<int> sureDk;
  final Value<int> dogru;
  final Value<int> yanlis;
  final Value<int> bos;
  final Value<int> bilgiEksigi;
  final Value<int> islemHatasi;
  final Value<int> dikkat;
  final Value<int> sureYetmedi;
  final Value<int> rowid;
  const SoruKayitlariCompanion({
    this.id = const Value.absent(),
    this.guncellendi = const Value.absent(),
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    this.tarih = const Value.absent(),
    this.gun = const Value.absent(),
    this.alan = const Value.absent(),
    this.ders = const Value.absent(),
    this.konu = const Value.absent(),
    this.kaynakId = const Value.absent(),
    this.mufredat = const Value.absent(),
    this.sureDk = const Value.absent(),
    this.dogru = const Value.absent(),
    this.yanlis = const Value.absent(),
    this.bos = const Value.absent(),
    this.bilgiEksigi = const Value.absent(),
    this.islemHatasi = const Value.absent(),
    this.dikkat = const Value.absent(),
    this.sureYetmedi = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SoruKayitlariCompanion.insert({
    required String id,
    required DateTime guncellendi,
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    required DateTime tarih,
    required String gun,
    required String alan,
    required String ders,
    this.konu = const Value.absent(),
    this.kaynakId = const Value.absent(),
    this.mufredat = const Value.absent(),
    this.sureDk = const Value.absent(),
    this.dogru = const Value.absent(),
    this.yanlis = const Value.absent(),
    this.bos = const Value.absent(),
    this.bilgiEksigi = const Value.absent(),
    this.islemHatasi = const Value.absent(),
    this.dikkat = const Value.absent(),
    this.sureYetmedi = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       guncellendi = Value(guncellendi),
       tarih = Value(tarih),
       gun = Value(gun),
       alan = Value(alan),
       ders = Value(ders);
  static Insertable<SoruKaydi> custom({
    Expression<String>? id,
    Expression<DateTime>? guncellendi,
    Expression<bool>? silindi,
    Expression<bool>? kirli,
    Expression<DateTime>? tarih,
    Expression<String>? gun,
    Expression<String>? alan,
    Expression<String>? ders,
    Expression<String>? konu,
    Expression<String>? kaynakId,
    Expression<String>? mufredat,
    Expression<int>? sureDk,
    Expression<int>? dogru,
    Expression<int>? yanlis,
    Expression<int>? bos,
    Expression<int>? bilgiEksigi,
    Expression<int>? islemHatasi,
    Expression<int>? dikkat,
    Expression<int>? sureYetmedi,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guncellendi != null) 'guncellendi': guncellendi,
      if (silindi != null) 'silindi': silindi,
      if (kirli != null) 'kirli': kirli,
      if (tarih != null) 'tarih': tarih,
      if (gun != null) 'gun': gun,
      if (alan != null) 'alan': alan,
      if (ders != null) 'ders': ders,
      if (konu != null) 'konu': konu,
      if (kaynakId != null) 'kaynak_id': kaynakId,
      if (mufredat != null) 'mufredat': mufredat,
      if (sureDk != null) 'sure_dk': sureDk,
      if (dogru != null) 'dogru': dogru,
      if (yanlis != null) 'yanlis': yanlis,
      if (bos != null) 'bos': bos,
      if (bilgiEksigi != null) 'bilgi_eksigi': bilgiEksigi,
      if (islemHatasi != null) 'islem_hatasi': islemHatasi,
      if (dikkat != null) 'dikkat': dikkat,
      if (sureYetmedi != null) 'sure_yetmedi': sureYetmedi,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SoruKayitlariCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? guncellendi,
    Value<bool>? silindi,
    Value<bool>? kirli,
    Value<DateTime>? tarih,
    Value<String>? gun,
    Value<String>? alan,
    Value<String>? ders,
    Value<String?>? konu,
    Value<String?>? kaynakId,
    Value<String?>? mufredat,
    Value<int>? sureDk,
    Value<int>? dogru,
    Value<int>? yanlis,
    Value<int>? bos,
    Value<int>? bilgiEksigi,
    Value<int>? islemHatasi,
    Value<int>? dikkat,
    Value<int>? sureYetmedi,
    Value<int>? rowid,
  }) {
    return SoruKayitlariCompanion(
      id: id ?? this.id,
      guncellendi: guncellendi ?? this.guncellendi,
      silindi: silindi ?? this.silindi,
      kirli: kirli ?? this.kirli,
      tarih: tarih ?? this.tarih,
      gun: gun ?? this.gun,
      alan: alan ?? this.alan,
      ders: ders ?? this.ders,
      konu: konu ?? this.konu,
      kaynakId: kaynakId ?? this.kaynakId,
      mufredat: mufredat ?? this.mufredat,
      sureDk: sureDk ?? this.sureDk,
      dogru: dogru ?? this.dogru,
      yanlis: yanlis ?? this.yanlis,
      bos: bos ?? this.bos,
      bilgiEksigi: bilgiEksigi ?? this.bilgiEksigi,
      islemHatasi: islemHatasi ?? this.islemHatasi,
      dikkat: dikkat ?? this.dikkat,
      sureYetmedi: sureYetmedi ?? this.sureYetmedi,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (guncellendi.present) {
      map['guncellendi'] = Variable<DateTime>(guncellendi.value);
    }
    if (silindi.present) {
      map['silindi'] = Variable<bool>(silindi.value);
    }
    if (kirli.present) {
      map['kirli'] = Variable<bool>(kirli.value);
    }
    if (tarih.present) {
      map['tarih'] = Variable<DateTime>(tarih.value);
    }
    if (gun.present) {
      map['gun'] = Variable<String>(gun.value);
    }
    if (alan.present) {
      map['alan'] = Variable<String>(alan.value);
    }
    if (ders.present) {
      map['ders'] = Variable<String>(ders.value);
    }
    if (konu.present) {
      map['konu'] = Variable<String>(konu.value);
    }
    if (kaynakId.present) {
      map['kaynak_id'] = Variable<String>(kaynakId.value);
    }
    if (mufredat.present) {
      map['mufredat'] = Variable<String>(mufredat.value);
    }
    if (sureDk.present) {
      map['sure_dk'] = Variable<int>(sureDk.value);
    }
    if (dogru.present) {
      map['dogru'] = Variable<int>(dogru.value);
    }
    if (yanlis.present) {
      map['yanlis'] = Variable<int>(yanlis.value);
    }
    if (bos.present) {
      map['bos'] = Variable<int>(bos.value);
    }
    if (bilgiEksigi.present) {
      map['bilgi_eksigi'] = Variable<int>(bilgiEksigi.value);
    }
    if (islemHatasi.present) {
      map['islem_hatasi'] = Variable<int>(islemHatasi.value);
    }
    if (dikkat.present) {
      map['dikkat'] = Variable<int>(dikkat.value);
    }
    if (sureYetmedi.present) {
      map['sure_yetmedi'] = Variable<int>(sureYetmedi.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SoruKayitlariCompanion(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('tarih: $tarih, ')
          ..write('gun: $gun, ')
          ..write('alan: $alan, ')
          ..write('ders: $ders, ')
          ..write('konu: $konu, ')
          ..write('kaynakId: $kaynakId, ')
          ..write('mufredat: $mufredat, ')
          ..write('sureDk: $sureDk, ')
          ..write('dogru: $dogru, ')
          ..write('yanlis: $yanlis, ')
          ..write('bos: $bos, ')
          ..write('bilgiEksigi: $bilgiEksigi, ')
          ..write('islemHatasi: $islemHatasi, ')
          ..write('dikkat: $dikkat, ')
          ..write('sureYetmedi: $sureYetmedi, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OdakSeanslariTable extends OdakSeanslari
    with TableInfo<$OdakSeanslariTable, OdakSeansi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OdakSeanslariTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guncellendiMeta = const VerificationMeta(
    'guncellendi',
  );
  @override
  late final GeneratedColumn<DateTime> guncellendi = GeneratedColumn<DateTime>(
    'guncellendi',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _silindiMeta = const VerificationMeta(
    'silindi',
  );
  @override
  late final GeneratedColumn<bool> silindi = GeneratedColumn<bool>(
    'silindi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("silindi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _kirliMeta = const VerificationMeta('kirli');
  @override
  late final GeneratedColumn<bool> kirli = GeneratedColumn<bool>(
    'kirli',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("kirli" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _baslangicMeta = const VerificationMeta(
    'baslangic',
  );
  @override
  late final GeneratedColumn<DateTime> baslangic = GeneratedColumn<DateTime>(
    'baslangic',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bitisMeta = const VerificationMeta('bitis');
  @override
  late final GeneratedColumn<DateTime> bitis = GeneratedColumn<DateTime>(
    'bitis',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _olculenSnMeta = const VerificationMeta(
    'olculenSn',
  );
  @override
  late final GeneratedColumn<int> olculenSn = GeneratedColumn<int>(
    'olculen_sn',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elleMeta = const VerificationMeta('elle');
  @override
  late final GeneratedColumn<bool> elle = GeneratedColumn<bool>(
    'elle',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("elle" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dersMeta = const VerificationMeta('ders');
  @override
  late final GeneratedColumn<String> ders = GeneratedColumn<String>(
    'ders',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gunMeta = const VerificationMeta('gun');
  @override
  late final GeneratedColumn<String> gun = GeneratedColumn<String>(
    'gun',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cikisSayisiMeta = const VerificationMeta(
    'cikisSayisi',
  );
  @override
  late final GeneratedColumn<int> cikisSayisi = GeneratedColumn<int>(
    'cikis_sayisi',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guncellendi,
    silindi,
    kirli,
    baslangic,
    bitis,
    olculenSn,
    elle,
    ders,
    gun,
    cikisSayisi,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'odak_seanslari';
  @override
  VerificationContext validateIntegrity(
    Insertable<OdakSeansi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('guncellendi')) {
      context.handle(
        _guncellendiMeta,
        guncellendi.isAcceptableOrUnknown(
          data['guncellendi']!,
          _guncellendiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_guncellendiMeta);
    }
    if (data.containsKey('silindi')) {
      context.handle(
        _silindiMeta,
        silindi.isAcceptableOrUnknown(data['silindi']!, _silindiMeta),
      );
    }
    if (data.containsKey('kirli')) {
      context.handle(
        _kirliMeta,
        kirli.isAcceptableOrUnknown(data['kirli']!, _kirliMeta),
      );
    }
    if (data.containsKey('baslangic')) {
      context.handle(
        _baslangicMeta,
        baslangic.isAcceptableOrUnknown(data['baslangic']!, _baslangicMeta),
      );
    } else if (isInserting) {
      context.missing(_baslangicMeta);
    }
    if (data.containsKey('bitis')) {
      context.handle(
        _bitisMeta,
        bitis.isAcceptableOrUnknown(data['bitis']!, _bitisMeta),
      );
    } else if (isInserting) {
      context.missing(_bitisMeta);
    }
    if (data.containsKey('olculen_sn')) {
      context.handle(
        _olculenSnMeta,
        olculenSn.isAcceptableOrUnknown(data['olculen_sn']!, _olculenSnMeta),
      );
    } else if (isInserting) {
      context.missing(_olculenSnMeta);
    }
    if (data.containsKey('elle')) {
      context.handle(
        _elleMeta,
        elle.isAcceptableOrUnknown(data['elle']!, _elleMeta),
      );
    }
    if (data.containsKey('ders')) {
      context.handle(
        _dersMeta,
        ders.isAcceptableOrUnknown(data['ders']!, _dersMeta),
      );
    }
    if (data.containsKey('gun')) {
      context.handle(
        _gunMeta,
        gun.isAcceptableOrUnknown(data['gun']!, _gunMeta),
      );
    } else if (isInserting) {
      context.missing(_gunMeta);
    }
    if (data.containsKey('cikis_sayisi')) {
      context.handle(
        _cikisSayisiMeta,
        cikisSayisi.isAcceptableOrUnknown(
          data['cikis_sayisi']!,
          _cikisSayisiMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OdakSeansi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OdakSeansi(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      guncellendi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}guncellendi'],
      )!,
      silindi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}silindi'],
      )!,
      kirli: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}kirli'],
      )!,
      baslangic: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}baslangic'],
      )!,
      bitis: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}bitis'],
      )!,
      olculenSn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}olculen_sn'],
      )!,
      elle: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}elle'],
      )!,
      ders: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ders'],
      ),
      gun: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gun'],
      )!,
      cikisSayisi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cikis_sayisi'],
      )!,
    );
  }

  @override
  $OdakSeanslariTable createAlias(String alias) {
    return $OdakSeanslariTable(attachedDatabase, alias);
  }
}

class OdakSeansi extends DataClass implements Insertable<OdakSeansi> {
  final String id;
  final DateTime guncellendi;
  final bool silindi;
  final bool kirli;
  final DateTime baslangic;
  final DateTime bitis;
  final int olculenSn;

  /// Elle eklenen süre: kişisel istatistiğe girer, oda sıralamasına girmez.
  final bool elle;
  final String? ders;
  final String gun;
  final int cikisSayisi;
  const OdakSeansi({
    required this.id,
    required this.guncellendi,
    required this.silindi,
    required this.kirli,
    required this.baslangic,
    required this.bitis,
    required this.olculenSn,
    required this.elle,
    this.ders,
    required this.gun,
    required this.cikisSayisi,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['guncellendi'] = Variable<DateTime>(guncellendi);
    map['silindi'] = Variable<bool>(silindi);
    map['kirli'] = Variable<bool>(kirli);
    map['baslangic'] = Variable<DateTime>(baslangic);
    map['bitis'] = Variable<DateTime>(bitis);
    map['olculen_sn'] = Variable<int>(olculenSn);
    map['elle'] = Variable<bool>(elle);
    if (!nullToAbsent || ders != null) {
      map['ders'] = Variable<String>(ders);
    }
    map['gun'] = Variable<String>(gun);
    map['cikis_sayisi'] = Variable<int>(cikisSayisi);
    return map;
  }

  OdakSeanslariCompanion toCompanion(bool nullToAbsent) {
    return OdakSeanslariCompanion(
      id: Value(id),
      guncellendi: Value(guncellendi),
      silindi: Value(silindi),
      kirli: Value(kirli),
      baslangic: Value(baslangic),
      bitis: Value(bitis),
      olculenSn: Value(olculenSn),
      elle: Value(elle),
      ders: ders == null && nullToAbsent ? const Value.absent() : Value(ders),
      gun: Value(gun),
      cikisSayisi: Value(cikisSayisi),
    );
  }

  factory OdakSeansi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OdakSeansi(
      id: serializer.fromJson<String>(json['id']),
      guncellendi: serializer.fromJson<DateTime>(json['guncellendi']),
      silindi: serializer.fromJson<bool>(json['silindi']),
      kirli: serializer.fromJson<bool>(json['kirli']),
      baslangic: serializer.fromJson<DateTime>(json['baslangic']),
      bitis: serializer.fromJson<DateTime>(json['bitis']),
      olculenSn: serializer.fromJson<int>(json['olculenSn']),
      elle: serializer.fromJson<bool>(json['elle']),
      ders: serializer.fromJson<String?>(json['ders']),
      gun: serializer.fromJson<String>(json['gun']),
      cikisSayisi: serializer.fromJson<int>(json['cikisSayisi']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'guncellendi': serializer.toJson<DateTime>(guncellendi),
      'silindi': serializer.toJson<bool>(silindi),
      'kirli': serializer.toJson<bool>(kirli),
      'baslangic': serializer.toJson<DateTime>(baslangic),
      'bitis': serializer.toJson<DateTime>(bitis),
      'olculenSn': serializer.toJson<int>(olculenSn),
      'elle': serializer.toJson<bool>(elle),
      'ders': serializer.toJson<String?>(ders),
      'gun': serializer.toJson<String>(gun),
      'cikisSayisi': serializer.toJson<int>(cikisSayisi),
    };
  }

  OdakSeansi copyWith({
    String? id,
    DateTime? guncellendi,
    bool? silindi,
    bool? kirli,
    DateTime? baslangic,
    DateTime? bitis,
    int? olculenSn,
    bool? elle,
    Value<String?> ders = const Value.absent(),
    String? gun,
    int? cikisSayisi,
  }) => OdakSeansi(
    id: id ?? this.id,
    guncellendi: guncellendi ?? this.guncellendi,
    silindi: silindi ?? this.silindi,
    kirli: kirli ?? this.kirli,
    baslangic: baslangic ?? this.baslangic,
    bitis: bitis ?? this.bitis,
    olculenSn: olculenSn ?? this.olculenSn,
    elle: elle ?? this.elle,
    ders: ders.present ? ders.value : this.ders,
    gun: gun ?? this.gun,
    cikisSayisi: cikisSayisi ?? this.cikisSayisi,
  );
  OdakSeansi copyWithCompanion(OdakSeanslariCompanion data) {
    return OdakSeansi(
      id: data.id.present ? data.id.value : this.id,
      guncellendi: data.guncellendi.present
          ? data.guncellendi.value
          : this.guncellendi,
      silindi: data.silindi.present ? data.silindi.value : this.silindi,
      kirli: data.kirli.present ? data.kirli.value : this.kirli,
      baslangic: data.baslangic.present ? data.baslangic.value : this.baslangic,
      bitis: data.bitis.present ? data.bitis.value : this.bitis,
      olculenSn: data.olculenSn.present ? data.olculenSn.value : this.olculenSn,
      elle: data.elle.present ? data.elle.value : this.elle,
      ders: data.ders.present ? data.ders.value : this.ders,
      gun: data.gun.present ? data.gun.value : this.gun,
      cikisSayisi: data.cikisSayisi.present
          ? data.cikisSayisi.value
          : this.cikisSayisi,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OdakSeansi(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('baslangic: $baslangic, ')
          ..write('bitis: $bitis, ')
          ..write('olculenSn: $olculenSn, ')
          ..write('elle: $elle, ')
          ..write('ders: $ders, ')
          ..write('gun: $gun, ')
          ..write('cikisSayisi: $cikisSayisi')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    guncellendi,
    silindi,
    kirli,
    baslangic,
    bitis,
    olculenSn,
    elle,
    ders,
    gun,
    cikisSayisi,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OdakSeansi &&
          other.id == this.id &&
          other.guncellendi == this.guncellendi &&
          other.silindi == this.silindi &&
          other.kirli == this.kirli &&
          other.baslangic == this.baslangic &&
          other.bitis == this.bitis &&
          other.olculenSn == this.olculenSn &&
          other.elle == this.elle &&
          other.ders == this.ders &&
          other.gun == this.gun &&
          other.cikisSayisi == this.cikisSayisi);
}

class OdakSeanslariCompanion extends UpdateCompanion<OdakSeansi> {
  final Value<String> id;
  final Value<DateTime> guncellendi;
  final Value<bool> silindi;
  final Value<bool> kirli;
  final Value<DateTime> baslangic;
  final Value<DateTime> bitis;
  final Value<int> olculenSn;
  final Value<bool> elle;
  final Value<String?> ders;
  final Value<String> gun;
  final Value<int> cikisSayisi;
  final Value<int> rowid;
  const OdakSeanslariCompanion({
    this.id = const Value.absent(),
    this.guncellendi = const Value.absent(),
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    this.baslangic = const Value.absent(),
    this.bitis = const Value.absent(),
    this.olculenSn = const Value.absent(),
    this.elle = const Value.absent(),
    this.ders = const Value.absent(),
    this.gun = const Value.absent(),
    this.cikisSayisi = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OdakSeanslariCompanion.insert({
    required String id,
    required DateTime guncellendi,
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    required DateTime baslangic,
    required DateTime bitis,
    required int olculenSn,
    this.elle = const Value.absent(),
    this.ders = const Value.absent(),
    required String gun,
    this.cikisSayisi = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       guncellendi = Value(guncellendi),
       baslangic = Value(baslangic),
       bitis = Value(bitis),
       olculenSn = Value(olculenSn),
       gun = Value(gun);
  static Insertable<OdakSeansi> custom({
    Expression<String>? id,
    Expression<DateTime>? guncellendi,
    Expression<bool>? silindi,
    Expression<bool>? kirli,
    Expression<DateTime>? baslangic,
    Expression<DateTime>? bitis,
    Expression<int>? olculenSn,
    Expression<bool>? elle,
    Expression<String>? ders,
    Expression<String>? gun,
    Expression<int>? cikisSayisi,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guncellendi != null) 'guncellendi': guncellendi,
      if (silindi != null) 'silindi': silindi,
      if (kirli != null) 'kirli': kirli,
      if (baslangic != null) 'baslangic': baslangic,
      if (bitis != null) 'bitis': bitis,
      if (olculenSn != null) 'olculen_sn': olculenSn,
      if (elle != null) 'elle': elle,
      if (ders != null) 'ders': ders,
      if (gun != null) 'gun': gun,
      if (cikisSayisi != null) 'cikis_sayisi': cikisSayisi,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OdakSeanslariCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? guncellendi,
    Value<bool>? silindi,
    Value<bool>? kirli,
    Value<DateTime>? baslangic,
    Value<DateTime>? bitis,
    Value<int>? olculenSn,
    Value<bool>? elle,
    Value<String?>? ders,
    Value<String>? gun,
    Value<int>? cikisSayisi,
    Value<int>? rowid,
  }) {
    return OdakSeanslariCompanion(
      id: id ?? this.id,
      guncellendi: guncellendi ?? this.guncellendi,
      silindi: silindi ?? this.silindi,
      kirli: kirli ?? this.kirli,
      baslangic: baslangic ?? this.baslangic,
      bitis: bitis ?? this.bitis,
      olculenSn: olculenSn ?? this.olculenSn,
      elle: elle ?? this.elle,
      ders: ders ?? this.ders,
      gun: gun ?? this.gun,
      cikisSayisi: cikisSayisi ?? this.cikisSayisi,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (guncellendi.present) {
      map['guncellendi'] = Variable<DateTime>(guncellendi.value);
    }
    if (silindi.present) {
      map['silindi'] = Variable<bool>(silindi.value);
    }
    if (kirli.present) {
      map['kirli'] = Variable<bool>(kirli.value);
    }
    if (baslangic.present) {
      map['baslangic'] = Variable<DateTime>(baslangic.value);
    }
    if (bitis.present) {
      map['bitis'] = Variable<DateTime>(bitis.value);
    }
    if (olculenSn.present) {
      map['olculen_sn'] = Variable<int>(olculenSn.value);
    }
    if (elle.present) {
      map['elle'] = Variable<bool>(elle.value);
    }
    if (ders.present) {
      map['ders'] = Variable<String>(ders.value);
    }
    if (gun.present) {
      map['gun'] = Variable<String>(gun.value);
    }
    if (cikisSayisi.present) {
      map['cikis_sayisi'] = Variable<int>(cikisSayisi.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OdakSeanslariCompanion(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('baslangic: $baslangic, ')
          ..write('bitis: $bitis, ')
          ..write('olculenSn: $olculenSn, ')
          ..write('elle: $elle, ')
          ..write('ders: $ders, ')
          ..write('gun: $gun, ')
          ..write('cikisSayisi: $cikisSayisi, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GorevlerTable extends Gorevler with TableInfo<$GorevlerTable, Gorev> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GorevlerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guncellendiMeta = const VerificationMeta(
    'guncellendi',
  );
  @override
  late final GeneratedColumn<DateTime> guncellendi = GeneratedColumn<DateTime>(
    'guncellendi',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _silindiMeta = const VerificationMeta(
    'silindi',
  );
  @override
  late final GeneratedColumn<bool> silindi = GeneratedColumn<bool>(
    'silindi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("silindi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _kirliMeta = const VerificationMeta('kirli');
  @override
  late final GeneratedColumn<bool> kirli = GeneratedColumn<bool>(
    'kirli',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("kirli" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _baslikMeta = const VerificationMeta('baslik');
  @override
  late final GeneratedColumn<String> baslik = GeneratedColumn<String>(
    'baslik',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dersMeta = const VerificationMeta('ders');
  @override
  late final GeneratedColumn<String> ders = GeneratedColumn<String>(
    'ders',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tarihMeta = const VerificationMeta('tarih');
  @override
  late final GeneratedColumn<String> tarih = GeneratedColumn<String>(
    'tarih',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _saatDkMeta = const VerificationMeta('saatDk');
  @override
  late final GeneratedColumn<int> saatDk = GeneratedColumn<int>(
    'saat_dk',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sureDkMeta = const VerificationMeta('sureDk');
  @override
  late final GeneratedColumn<int> sureDk = GeneratedColumn<int>(
    'sure_dk',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hatirlaticiMeta = const VerificationMeta(
    'hatirlatici',
  );
  @override
  late final GeneratedColumn<bool> hatirlatici = GeneratedColumn<bool>(
    'hatirlatici',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hatirlatici" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _alarmMeta = const VerificationMeta('alarm');
  @override
  late final GeneratedColumn<bool> alarm = GeneratedColumn<bool>(
    'alarm',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("alarm" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _yapildiMeta = const VerificationMeta(
    'yapildi',
  );
  @override
  late final GeneratedColumn<bool> yapildi = GeneratedColumn<bool>(
    'yapildi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("yapildi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _ilkTarihMeta = const VerificationMeta(
    'ilkTarih',
  );
  @override
  late final GeneratedColumn<String> ilkTarih = GeneratedColumn<String>(
    'ilk_tarih',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sablonIdMeta = const VerificationMeta(
    'sablonId',
  );
  @override
  late final GeneratedColumn<String> sablonId = GeneratedColumn<String>(
    'sablon_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _renkMeta = const VerificationMeta('renk');
  @override
  late final GeneratedColumn<int> renk = GeneratedColumn<int>(
    'renk',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notMetniMeta = const VerificationMeta(
    'notMetni',
  );
  @override
  late final GeneratedColumn<String> notMetni = GeneratedColumn<String>(
    'not_metni',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hatirlatmaDkMeta = const VerificationMeta(
    'hatirlatmaDk',
  );
  @override
  late final GeneratedColumn<int> hatirlatmaDk = GeneratedColumn<int>(
    'hatirlatma_dk',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tekrarMeta = const VerificationMeta('tekrar');
  @override
  late final GeneratedColumn<String> tekrar = GeneratedColumn<String>(
    'tekrar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tekrarBitisMeta = const VerificationMeta(
    'tekrarBitis',
  );
  @override
  late final GeneratedColumn<String> tekrarBitis = GeneratedColumn<String>(
    'tekrar_bitis',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seriIdMeta = const VerificationMeta('seriId');
  @override
  late final GeneratedColumn<String> seriId = GeneratedColumn<String>(
    'seri_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _etkinlikMeta = const VerificationMeta(
    'etkinlik',
  );
  @override
  late final GeneratedColumn<bool> etkinlik = GeneratedColumn<bool>(
    'etkinlik',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("etkinlik" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _konuTekrarIdMeta = const VerificationMeta(
    'konuTekrarId',
  );
  @override
  late final GeneratedColumn<String> konuTekrarId = GeneratedColumn<String>(
    'konu_tekrar_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tekrarAdimiMeta = const VerificationMeta(
    'tekrarAdimi',
  );
  @override
  late final GeneratedColumn<int> tekrarAdimi = GeneratedColumn<int>(
    'tekrar_adimi',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guncellendi,
    silindi,
    kirli,
    baslik,
    ders,
    tarih,
    saatDk,
    sureDk,
    hatirlatici,
    alarm,
    yapildi,
    ilkTarih,
    sablonId,
    renk,
    notMetni,
    hatirlatmaDk,
    tekrar,
    tekrarBitis,
    seriId,
    etkinlik,
    konuTekrarId,
    tekrarAdimi,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gorevler';
  @override
  VerificationContext validateIntegrity(
    Insertable<Gorev> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('guncellendi')) {
      context.handle(
        _guncellendiMeta,
        guncellendi.isAcceptableOrUnknown(
          data['guncellendi']!,
          _guncellendiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_guncellendiMeta);
    }
    if (data.containsKey('silindi')) {
      context.handle(
        _silindiMeta,
        silindi.isAcceptableOrUnknown(data['silindi']!, _silindiMeta),
      );
    }
    if (data.containsKey('kirli')) {
      context.handle(
        _kirliMeta,
        kirli.isAcceptableOrUnknown(data['kirli']!, _kirliMeta),
      );
    }
    if (data.containsKey('baslik')) {
      context.handle(
        _baslikMeta,
        baslik.isAcceptableOrUnknown(data['baslik']!, _baslikMeta),
      );
    } else if (isInserting) {
      context.missing(_baslikMeta);
    }
    if (data.containsKey('ders')) {
      context.handle(
        _dersMeta,
        ders.isAcceptableOrUnknown(data['ders']!, _dersMeta),
      );
    }
    if (data.containsKey('tarih')) {
      context.handle(
        _tarihMeta,
        tarih.isAcceptableOrUnknown(data['tarih']!, _tarihMeta),
      );
    } else if (isInserting) {
      context.missing(_tarihMeta);
    }
    if (data.containsKey('saat_dk')) {
      context.handle(
        _saatDkMeta,
        saatDk.isAcceptableOrUnknown(data['saat_dk']!, _saatDkMeta),
      );
    }
    if (data.containsKey('sure_dk')) {
      context.handle(
        _sureDkMeta,
        sureDk.isAcceptableOrUnknown(data['sure_dk']!, _sureDkMeta),
      );
    }
    if (data.containsKey('hatirlatici')) {
      context.handle(
        _hatirlaticiMeta,
        hatirlatici.isAcceptableOrUnknown(
          data['hatirlatici']!,
          _hatirlaticiMeta,
        ),
      );
    }
    if (data.containsKey('alarm')) {
      context.handle(
        _alarmMeta,
        alarm.isAcceptableOrUnknown(data['alarm']!, _alarmMeta),
      );
    }
    if (data.containsKey('yapildi')) {
      context.handle(
        _yapildiMeta,
        yapildi.isAcceptableOrUnknown(data['yapildi']!, _yapildiMeta),
      );
    }
    if (data.containsKey('ilk_tarih')) {
      context.handle(
        _ilkTarihMeta,
        ilkTarih.isAcceptableOrUnknown(data['ilk_tarih']!, _ilkTarihMeta),
      );
    }
    if (data.containsKey('sablon_id')) {
      context.handle(
        _sablonIdMeta,
        sablonId.isAcceptableOrUnknown(data['sablon_id']!, _sablonIdMeta),
      );
    }
    if (data.containsKey('renk')) {
      context.handle(
        _renkMeta,
        renk.isAcceptableOrUnknown(data['renk']!, _renkMeta),
      );
    }
    if (data.containsKey('not_metni')) {
      context.handle(
        _notMetniMeta,
        notMetni.isAcceptableOrUnknown(data['not_metni']!, _notMetniMeta),
      );
    }
    if (data.containsKey('hatirlatma_dk')) {
      context.handle(
        _hatirlatmaDkMeta,
        hatirlatmaDk.isAcceptableOrUnknown(
          data['hatirlatma_dk']!,
          _hatirlatmaDkMeta,
        ),
      );
    }
    if (data.containsKey('tekrar')) {
      context.handle(
        _tekrarMeta,
        tekrar.isAcceptableOrUnknown(data['tekrar']!, _tekrarMeta),
      );
    }
    if (data.containsKey('tekrar_bitis')) {
      context.handle(
        _tekrarBitisMeta,
        tekrarBitis.isAcceptableOrUnknown(
          data['tekrar_bitis']!,
          _tekrarBitisMeta,
        ),
      );
    }
    if (data.containsKey('seri_id')) {
      context.handle(
        _seriIdMeta,
        seriId.isAcceptableOrUnknown(data['seri_id']!, _seriIdMeta),
      );
    }
    if (data.containsKey('etkinlik')) {
      context.handle(
        _etkinlikMeta,
        etkinlik.isAcceptableOrUnknown(data['etkinlik']!, _etkinlikMeta),
      );
    }
    if (data.containsKey('konu_tekrar_id')) {
      context.handle(
        _konuTekrarIdMeta,
        konuTekrarId.isAcceptableOrUnknown(
          data['konu_tekrar_id']!,
          _konuTekrarIdMeta,
        ),
      );
    }
    if (data.containsKey('tekrar_adimi')) {
      context.handle(
        _tekrarAdimiMeta,
        tekrarAdimi.isAcceptableOrUnknown(
          data['tekrar_adimi']!,
          _tekrarAdimiMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Gorev map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Gorev(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      guncellendi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}guncellendi'],
      )!,
      silindi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}silindi'],
      )!,
      kirli: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}kirli'],
      )!,
      baslik: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}baslik'],
      )!,
      ders: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ders'],
      ),
      tarih: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tarih'],
      )!,
      saatDk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saat_dk'],
      ),
      sureDk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sure_dk'],
      ),
      hatirlatici: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hatirlatici'],
      )!,
      alarm: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}alarm'],
      )!,
      yapildi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}yapildi'],
      )!,
      ilkTarih: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ilk_tarih'],
      ),
      sablonId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sablon_id'],
      ),
      renk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}renk'],
      ),
      notMetni: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}not_metni'],
      ),
      hatirlatmaDk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hatirlatma_dk'],
      ),
      tekrar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tekrar'],
      ),
      tekrarBitis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tekrar_bitis'],
      ),
      seriId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}seri_id'],
      ),
      etkinlik: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}etkinlik'],
      )!,
      konuTekrarId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}konu_tekrar_id'],
      ),
      tekrarAdimi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tekrar_adimi'],
      ),
    );
  }

  @override
  $GorevlerTable createAlias(String alias) {
    return $GorevlerTable(attachedDatabase, alias);
  }
}

class Gorev extends DataClass implements Insertable<Gorev> {
  final String id;
  final DateTime guncellendi;
  final bool silindi;
  final bool kirli;
  final String baslik;
  final String? ders;
  final String tarih;
  final int? saatDk;
  final int? sureDk;
  final bool hatirlatici;
  final bool alarm;
  final bool yapildi;

  /// Otomatik aktarmada görevin ilk tarihi saklanır.
  final String? ilkTarih;
  final String? sablonId;
  final int? renk;
  final String? notMetni;
  final int? hatirlatmaDk;
  final String? tekrar;
  final String? tekrarBitis;
  final String? seriId;
  final bool etkinlik;
  final String? konuTekrarId;
  final int? tekrarAdimi;
  const Gorev({
    required this.id,
    required this.guncellendi,
    required this.silindi,
    required this.kirli,
    required this.baslik,
    this.ders,
    required this.tarih,
    this.saatDk,
    this.sureDk,
    required this.hatirlatici,
    required this.alarm,
    required this.yapildi,
    this.ilkTarih,
    this.sablonId,
    this.renk,
    this.notMetni,
    this.hatirlatmaDk,
    this.tekrar,
    this.tekrarBitis,
    this.seriId,
    required this.etkinlik,
    this.konuTekrarId,
    this.tekrarAdimi,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['guncellendi'] = Variable<DateTime>(guncellendi);
    map['silindi'] = Variable<bool>(silindi);
    map['kirli'] = Variable<bool>(kirli);
    map['baslik'] = Variable<String>(baslik);
    if (!nullToAbsent || ders != null) {
      map['ders'] = Variable<String>(ders);
    }
    map['tarih'] = Variable<String>(tarih);
    if (!nullToAbsent || saatDk != null) {
      map['saat_dk'] = Variable<int>(saatDk);
    }
    if (!nullToAbsent || sureDk != null) {
      map['sure_dk'] = Variable<int>(sureDk);
    }
    map['hatirlatici'] = Variable<bool>(hatirlatici);
    map['alarm'] = Variable<bool>(alarm);
    map['yapildi'] = Variable<bool>(yapildi);
    if (!nullToAbsent || ilkTarih != null) {
      map['ilk_tarih'] = Variable<String>(ilkTarih);
    }
    if (!nullToAbsent || sablonId != null) {
      map['sablon_id'] = Variable<String>(sablonId);
    }
    if (!nullToAbsent || renk != null) {
      map['renk'] = Variable<int>(renk);
    }
    if (!nullToAbsent || notMetni != null) {
      map['not_metni'] = Variable<String>(notMetni);
    }
    if (!nullToAbsent || hatirlatmaDk != null) {
      map['hatirlatma_dk'] = Variable<int>(hatirlatmaDk);
    }
    if (!nullToAbsent || tekrar != null) {
      map['tekrar'] = Variable<String>(tekrar);
    }
    if (!nullToAbsent || tekrarBitis != null) {
      map['tekrar_bitis'] = Variable<String>(tekrarBitis);
    }
    if (!nullToAbsent || seriId != null) {
      map['seri_id'] = Variable<String>(seriId);
    }
    map['etkinlik'] = Variable<bool>(etkinlik);
    if (!nullToAbsent || konuTekrarId != null) {
      map['konu_tekrar_id'] = Variable<String>(konuTekrarId);
    }
    if (!nullToAbsent || tekrarAdimi != null) {
      map['tekrar_adimi'] = Variable<int>(tekrarAdimi);
    }
    return map;
  }

  GorevlerCompanion toCompanion(bool nullToAbsent) {
    return GorevlerCompanion(
      id: Value(id),
      guncellendi: Value(guncellendi),
      silindi: Value(silindi),
      kirli: Value(kirli),
      baslik: Value(baslik),
      ders: ders == null && nullToAbsent ? const Value.absent() : Value(ders),
      tarih: Value(tarih),
      saatDk: saatDk == null && nullToAbsent
          ? const Value.absent()
          : Value(saatDk),
      sureDk: sureDk == null && nullToAbsent
          ? const Value.absent()
          : Value(sureDk),
      hatirlatici: Value(hatirlatici),
      alarm: Value(alarm),
      yapildi: Value(yapildi),
      ilkTarih: ilkTarih == null && nullToAbsent
          ? const Value.absent()
          : Value(ilkTarih),
      sablonId: sablonId == null && nullToAbsent
          ? const Value.absent()
          : Value(sablonId),
      renk: renk == null && nullToAbsent ? const Value.absent() : Value(renk),
      notMetni: notMetni == null && nullToAbsent
          ? const Value.absent()
          : Value(notMetni),
      hatirlatmaDk: hatirlatmaDk == null && nullToAbsent
          ? const Value.absent()
          : Value(hatirlatmaDk),
      tekrar: tekrar == null && nullToAbsent
          ? const Value.absent()
          : Value(tekrar),
      tekrarBitis: tekrarBitis == null && nullToAbsent
          ? const Value.absent()
          : Value(tekrarBitis),
      seriId: seriId == null && nullToAbsent
          ? const Value.absent()
          : Value(seriId),
      etkinlik: Value(etkinlik),
      konuTekrarId: konuTekrarId == null && nullToAbsent
          ? const Value.absent()
          : Value(konuTekrarId),
      tekrarAdimi: tekrarAdimi == null && nullToAbsent
          ? const Value.absent()
          : Value(tekrarAdimi),
    );
  }

  factory Gorev.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Gorev(
      id: serializer.fromJson<String>(json['id']),
      guncellendi: serializer.fromJson<DateTime>(json['guncellendi']),
      silindi: serializer.fromJson<bool>(json['silindi']),
      kirli: serializer.fromJson<bool>(json['kirli']),
      baslik: serializer.fromJson<String>(json['baslik']),
      ders: serializer.fromJson<String?>(json['ders']),
      tarih: serializer.fromJson<String>(json['tarih']),
      saatDk: serializer.fromJson<int?>(json['saatDk']),
      sureDk: serializer.fromJson<int?>(json['sureDk']),
      hatirlatici: serializer.fromJson<bool>(json['hatirlatici']),
      alarm: serializer.fromJson<bool>(json['alarm']),
      yapildi: serializer.fromJson<bool>(json['yapildi']),
      ilkTarih: serializer.fromJson<String?>(json['ilkTarih']),
      sablonId: serializer.fromJson<String?>(json['sablonId']),
      renk: serializer.fromJson<int?>(json['renk']),
      notMetni: serializer.fromJson<String?>(json['notMetni']),
      hatirlatmaDk: serializer.fromJson<int?>(json['hatirlatmaDk']),
      tekrar: serializer.fromJson<String?>(json['tekrar']),
      tekrarBitis: serializer.fromJson<String?>(json['tekrarBitis']),
      seriId: serializer.fromJson<String?>(json['seriId']),
      etkinlik: serializer.fromJson<bool>(json['etkinlik']),
      konuTekrarId: serializer.fromJson<String?>(json['konuTekrarId']),
      tekrarAdimi: serializer.fromJson<int?>(json['tekrarAdimi']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'guncellendi': serializer.toJson<DateTime>(guncellendi),
      'silindi': serializer.toJson<bool>(silindi),
      'kirli': serializer.toJson<bool>(kirli),
      'baslik': serializer.toJson<String>(baslik),
      'ders': serializer.toJson<String?>(ders),
      'tarih': serializer.toJson<String>(tarih),
      'saatDk': serializer.toJson<int?>(saatDk),
      'sureDk': serializer.toJson<int?>(sureDk),
      'hatirlatici': serializer.toJson<bool>(hatirlatici),
      'alarm': serializer.toJson<bool>(alarm),
      'yapildi': serializer.toJson<bool>(yapildi),
      'ilkTarih': serializer.toJson<String?>(ilkTarih),
      'sablonId': serializer.toJson<String?>(sablonId),
      'renk': serializer.toJson<int?>(renk),
      'notMetni': serializer.toJson<String?>(notMetni),
      'hatirlatmaDk': serializer.toJson<int?>(hatirlatmaDk),
      'tekrar': serializer.toJson<String?>(tekrar),
      'tekrarBitis': serializer.toJson<String?>(tekrarBitis),
      'seriId': serializer.toJson<String?>(seriId),
      'etkinlik': serializer.toJson<bool>(etkinlik),
      'konuTekrarId': serializer.toJson<String?>(konuTekrarId),
      'tekrarAdimi': serializer.toJson<int?>(tekrarAdimi),
    };
  }

  Gorev copyWith({
    String? id,
    DateTime? guncellendi,
    bool? silindi,
    bool? kirli,
    String? baslik,
    Value<String?> ders = const Value.absent(),
    String? tarih,
    Value<int?> saatDk = const Value.absent(),
    Value<int?> sureDk = const Value.absent(),
    bool? hatirlatici,
    bool? alarm,
    bool? yapildi,
    Value<String?> ilkTarih = const Value.absent(),
    Value<String?> sablonId = const Value.absent(),
    Value<int?> renk = const Value.absent(),
    Value<String?> notMetni = const Value.absent(),
    Value<int?> hatirlatmaDk = const Value.absent(),
    Value<String?> tekrar = const Value.absent(),
    Value<String?> tekrarBitis = const Value.absent(),
    Value<String?> seriId = const Value.absent(),
    bool? etkinlik,
    Value<String?> konuTekrarId = const Value.absent(),
    Value<int?> tekrarAdimi = const Value.absent(),
  }) => Gorev(
    id: id ?? this.id,
    guncellendi: guncellendi ?? this.guncellendi,
    silindi: silindi ?? this.silindi,
    kirli: kirli ?? this.kirli,
    baslik: baslik ?? this.baslik,
    ders: ders.present ? ders.value : this.ders,
    tarih: tarih ?? this.tarih,
    saatDk: saatDk.present ? saatDk.value : this.saatDk,
    sureDk: sureDk.present ? sureDk.value : this.sureDk,
    hatirlatici: hatirlatici ?? this.hatirlatici,
    alarm: alarm ?? this.alarm,
    yapildi: yapildi ?? this.yapildi,
    ilkTarih: ilkTarih.present ? ilkTarih.value : this.ilkTarih,
    sablonId: sablonId.present ? sablonId.value : this.sablonId,
    renk: renk.present ? renk.value : this.renk,
    notMetni: notMetni.present ? notMetni.value : this.notMetni,
    hatirlatmaDk: hatirlatmaDk.present ? hatirlatmaDk.value : this.hatirlatmaDk,
    tekrar: tekrar.present ? tekrar.value : this.tekrar,
    tekrarBitis: tekrarBitis.present ? tekrarBitis.value : this.tekrarBitis,
    seriId: seriId.present ? seriId.value : this.seriId,
    etkinlik: etkinlik ?? this.etkinlik,
    konuTekrarId: konuTekrarId.present ? konuTekrarId.value : this.konuTekrarId,
    tekrarAdimi: tekrarAdimi.present ? tekrarAdimi.value : this.tekrarAdimi,
  );
  Gorev copyWithCompanion(GorevlerCompanion data) {
    return Gorev(
      id: data.id.present ? data.id.value : this.id,
      guncellendi: data.guncellendi.present
          ? data.guncellendi.value
          : this.guncellendi,
      silindi: data.silindi.present ? data.silindi.value : this.silindi,
      kirli: data.kirli.present ? data.kirli.value : this.kirli,
      baslik: data.baslik.present ? data.baslik.value : this.baslik,
      ders: data.ders.present ? data.ders.value : this.ders,
      tarih: data.tarih.present ? data.tarih.value : this.tarih,
      saatDk: data.saatDk.present ? data.saatDk.value : this.saatDk,
      sureDk: data.sureDk.present ? data.sureDk.value : this.sureDk,
      hatirlatici: data.hatirlatici.present
          ? data.hatirlatici.value
          : this.hatirlatici,
      alarm: data.alarm.present ? data.alarm.value : this.alarm,
      yapildi: data.yapildi.present ? data.yapildi.value : this.yapildi,
      ilkTarih: data.ilkTarih.present ? data.ilkTarih.value : this.ilkTarih,
      sablonId: data.sablonId.present ? data.sablonId.value : this.sablonId,
      renk: data.renk.present ? data.renk.value : this.renk,
      notMetni: data.notMetni.present ? data.notMetni.value : this.notMetni,
      hatirlatmaDk: data.hatirlatmaDk.present
          ? data.hatirlatmaDk.value
          : this.hatirlatmaDk,
      tekrar: data.tekrar.present ? data.tekrar.value : this.tekrar,
      tekrarBitis: data.tekrarBitis.present
          ? data.tekrarBitis.value
          : this.tekrarBitis,
      seriId: data.seriId.present ? data.seriId.value : this.seriId,
      etkinlik: data.etkinlik.present ? data.etkinlik.value : this.etkinlik,
      konuTekrarId: data.konuTekrarId.present
          ? data.konuTekrarId.value
          : this.konuTekrarId,
      tekrarAdimi: data.tekrarAdimi.present
          ? data.tekrarAdimi.value
          : this.tekrarAdimi,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Gorev(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('baslik: $baslik, ')
          ..write('ders: $ders, ')
          ..write('tarih: $tarih, ')
          ..write('saatDk: $saatDk, ')
          ..write('sureDk: $sureDk, ')
          ..write('hatirlatici: $hatirlatici, ')
          ..write('alarm: $alarm, ')
          ..write('yapildi: $yapildi, ')
          ..write('ilkTarih: $ilkTarih, ')
          ..write('sablonId: $sablonId, ')
          ..write('renk: $renk, ')
          ..write('notMetni: $notMetni, ')
          ..write('hatirlatmaDk: $hatirlatmaDk, ')
          ..write('tekrar: $tekrar, ')
          ..write('tekrarBitis: $tekrarBitis, ')
          ..write('seriId: $seriId, ')
          ..write('etkinlik: $etkinlik, ')
          ..write('konuTekrarId: $konuTekrarId, ')
          ..write('tekrarAdimi: $tekrarAdimi')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    guncellendi,
    silindi,
    kirli,
    baslik,
    ders,
    tarih,
    saatDk,
    sureDk,
    hatirlatici,
    alarm,
    yapildi,
    ilkTarih,
    sablonId,
    renk,
    notMetni,
    hatirlatmaDk,
    tekrar,
    tekrarBitis,
    seriId,
    etkinlik,
    konuTekrarId,
    tekrarAdimi,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Gorev &&
          other.id == this.id &&
          other.guncellendi == this.guncellendi &&
          other.silindi == this.silindi &&
          other.kirli == this.kirli &&
          other.baslik == this.baslik &&
          other.ders == this.ders &&
          other.tarih == this.tarih &&
          other.saatDk == this.saatDk &&
          other.sureDk == this.sureDk &&
          other.hatirlatici == this.hatirlatici &&
          other.alarm == this.alarm &&
          other.yapildi == this.yapildi &&
          other.ilkTarih == this.ilkTarih &&
          other.sablonId == this.sablonId &&
          other.renk == this.renk &&
          other.notMetni == this.notMetni &&
          other.hatirlatmaDk == this.hatirlatmaDk &&
          other.tekrar == this.tekrar &&
          other.tekrarBitis == this.tekrarBitis &&
          other.seriId == this.seriId &&
          other.etkinlik == this.etkinlik &&
          other.konuTekrarId == this.konuTekrarId &&
          other.tekrarAdimi == this.tekrarAdimi);
}

class GorevlerCompanion extends UpdateCompanion<Gorev> {
  final Value<String> id;
  final Value<DateTime> guncellendi;
  final Value<bool> silindi;
  final Value<bool> kirli;
  final Value<String> baslik;
  final Value<String?> ders;
  final Value<String> tarih;
  final Value<int?> saatDk;
  final Value<int?> sureDk;
  final Value<bool> hatirlatici;
  final Value<bool> alarm;
  final Value<bool> yapildi;
  final Value<String?> ilkTarih;
  final Value<String?> sablonId;
  final Value<int?> renk;
  final Value<String?> notMetni;
  final Value<int?> hatirlatmaDk;
  final Value<String?> tekrar;
  final Value<String?> tekrarBitis;
  final Value<String?> seriId;
  final Value<bool> etkinlik;
  final Value<String?> konuTekrarId;
  final Value<int?> tekrarAdimi;
  final Value<int> rowid;
  const GorevlerCompanion({
    this.id = const Value.absent(),
    this.guncellendi = const Value.absent(),
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    this.baslik = const Value.absent(),
    this.ders = const Value.absent(),
    this.tarih = const Value.absent(),
    this.saatDk = const Value.absent(),
    this.sureDk = const Value.absent(),
    this.hatirlatici = const Value.absent(),
    this.alarm = const Value.absent(),
    this.yapildi = const Value.absent(),
    this.ilkTarih = const Value.absent(),
    this.sablonId = const Value.absent(),
    this.renk = const Value.absent(),
    this.notMetni = const Value.absent(),
    this.hatirlatmaDk = const Value.absent(),
    this.tekrar = const Value.absent(),
    this.tekrarBitis = const Value.absent(),
    this.seriId = const Value.absent(),
    this.etkinlik = const Value.absent(),
    this.konuTekrarId = const Value.absent(),
    this.tekrarAdimi = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GorevlerCompanion.insert({
    required String id,
    required DateTime guncellendi,
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    required String baslik,
    this.ders = const Value.absent(),
    required String tarih,
    this.saatDk = const Value.absent(),
    this.sureDk = const Value.absent(),
    this.hatirlatici = const Value.absent(),
    this.alarm = const Value.absent(),
    this.yapildi = const Value.absent(),
    this.ilkTarih = const Value.absent(),
    this.sablonId = const Value.absent(),
    this.renk = const Value.absent(),
    this.notMetni = const Value.absent(),
    this.hatirlatmaDk = const Value.absent(),
    this.tekrar = const Value.absent(),
    this.tekrarBitis = const Value.absent(),
    this.seriId = const Value.absent(),
    this.etkinlik = const Value.absent(),
    this.konuTekrarId = const Value.absent(),
    this.tekrarAdimi = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       guncellendi = Value(guncellendi),
       baslik = Value(baslik),
       tarih = Value(tarih);
  static Insertable<Gorev> custom({
    Expression<String>? id,
    Expression<DateTime>? guncellendi,
    Expression<bool>? silindi,
    Expression<bool>? kirli,
    Expression<String>? baslik,
    Expression<String>? ders,
    Expression<String>? tarih,
    Expression<int>? saatDk,
    Expression<int>? sureDk,
    Expression<bool>? hatirlatici,
    Expression<bool>? alarm,
    Expression<bool>? yapildi,
    Expression<String>? ilkTarih,
    Expression<String>? sablonId,
    Expression<int>? renk,
    Expression<String>? notMetni,
    Expression<int>? hatirlatmaDk,
    Expression<String>? tekrar,
    Expression<String>? tekrarBitis,
    Expression<String>? seriId,
    Expression<bool>? etkinlik,
    Expression<String>? konuTekrarId,
    Expression<int>? tekrarAdimi,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guncellendi != null) 'guncellendi': guncellendi,
      if (silindi != null) 'silindi': silindi,
      if (kirli != null) 'kirli': kirli,
      if (baslik != null) 'baslik': baslik,
      if (ders != null) 'ders': ders,
      if (tarih != null) 'tarih': tarih,
      if (saatDk != null) 'saat_dk': saatDk,
      if (sureDk != null) 'sure_dk': sureDk,
      if (hatirlatici != null) 'hatirlatici': hatirlatici,
      if (alarm != null) 'alarm': alarm,
      if (yapildi != null) 'yapildi': yapildi,
      if (ilkTarih != null) 'ilk_tarih': ilkTarih,
      if (sablonId != null) 'sablon_id': sablonId,
      if (renk != null) 'renk': renk,
      if (notMetni != null) 'not_metni': notMetni,
      if (hatirlatmaDk != null) 'hatirlatma_dk': hatirlatmaDk,
      if (tekrar != null) 'tekrar': tekrar,
      if (tekrarBitis != null) 'tekrar_bitis': tekrarBitis,
      if (seriId != null) 'seri_id': seriId,
      if (etkinlik != null) 'etkinlik': etkinlik,
      if (konuTekrarId != null) 'konu_tekrar_id': konuTekrarId,
      if (tekrarAdimi != null) 'tekrar_adimi': tekrarAdimi,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GorevlerCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? guncellendi,
    Value<bool>? silindi,
    Value<bool>? kirli,
    Value<String>? baslik,
    Value<String?>? ders,
    Value<String>? tarih,
    Value<int?>? saatDk,
    Value<int?>? sureDk,
    Value<bool>? hatirlatici,
    Value<bool>? alarm,
    Value<bool>? yapildi,
    Value<String?>? ilkTarih,
    Value<String?>? sablonId,
    Value<int?>? renk,
    Value<String?>? notMetni,
    Value<int?>? hatirlatmaDk,
    Value<String?>? tekrar,
    Value<String?>? tekrarBitis,
    Value<String?>? seriId,
    Value<bool>? etkinlik,
    Value<String?>? konuTekrarId,
    Value<int?>? tekrarAdimi,
    Value<int>? rowid,
  }) {
    return GorevlerCompanion(
      id: id ?? this.id,
      guncellendi: guncellendi ?? this.guncellendi,
      silindi: silindi ?? this.silindi,
      kirli: kirli ?? this.kirli,
      baslik: baslik ?? this.baslik,
      ders: ders ?? this.ders,
      tarih: tarih ?? this.tarih,
      saatDk: saatDk ?? this.saatDk,
      sureDk: sureDk ?? this.sureDk,
      hatirlatici: hatirlatici ?? this.hatirlatici,
      alarm: alarm ?? this.alarm,
      yapildi: yapildi ?? this.yapildi,
      ilkTarih: ilkTarih ?? this.ilkTarih,
      sablonId: sablonId ?? this.sablonId,
      renk: renk ?? this.renk,
      notMetni: notMetni ?? this.notMetni,
      hatirlatmaDk: hatirlatmaDk ?? this.hatirlatmaDk,
      tekrar: tekrar ?? this.tekrar,
      tekrarBitis: tekrarBitis ?? this.tekrarBitis,
      seriId: seriId ?? this.seriId,
      etkinlik: etkinlik ?? this.etkinlik,
      konuTekrarId: konuTekrarId ?? this.konuTekrarId,
      tekrarAdimi: tekrarAdimi ?? this.tekrarAdimi,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (guncellendi.present) {
      map['guncellendi'] = Variable<DateTime>(guncellendi.value);
    }
    if (silindi.present) {
      map['silindi'] = Variable<bool>(silindi.value);
    }
    if (kirli.present) {
      map['kirli'] = Variable<bool>(kirli.value);
    }
    if (baslik.present) {
      map['baslik'] = Variable<String>(baslik.value);
    }
    if (ders.present) {
      map['ders'] = Variable<String>(ders.value);
    }
    if (tarih.present) {
      map['tarih'] = Variable<String>(tarih.value);
    }
    if (saatDk.present) {
      map['saat_dk'] = Variable<int>(saatDk.value);
    }
    if (sureDk.present) {
      map['sure_dk'] = Variable<int>(sureDk.value);
    }
    if (hatirlatici.present) {
      map['hatirlatici'] = Variable<bool>(hatirlatici.value);
    }
    if (alarm.present) {
      map['alarm'] = Variable<bool>(alarm.value);
    }
    if (yapildi.present) {
      map['yapildi'] = Variable<bool>(yapildi.value);
    }
    if (ilkTarih.present) {
      map['ilk_tarih'] = Variable<String>(ilkTarih.value);
    }
    if (sablonId.present) {
      map['sablon_id'] = Variable<String>(sablonId.value);
    }
    if (renk.present) {
      map['renk'] = Variable<int>(renk.value);
    }
    if (notMetni.present) {
      map['not_metni'] = Variable<String>(notMetni.value);
    }
    if (hatirlatmaDk.present) {
      map['hatirlatma_dk'] = Variable<int>(hatirlatmaDk.value);
    }
    if (tekrar.present) {
      map['tekrar'] = Variable<String>(tekrar.value);
    }
    if (tekrarBitis.present) {
      map['tekrar_bitis'] = Variable<String>(tekrarBitis.value);
    }
    if (seriId.present) {
      map['seri_id'] = Variable<String>(seriId.value);
    }
    if (etkinlik.present) {
      map['etkinlik'] = Variable<bool>(etkinlik.value);
    }
    if (konuTekrarId.present) {
      map['konu_tekrar_id'] = Variable<String>(konuTekrarId.value);
    }
    if (tekrarAdimi.present) {
      map['tekrar_adimi'] = Variable<int>(tekrarAdimi.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GorevlerCompanion(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('baslik: $baslik, ')
          ..write('ders: $ders, ')
          ..write('tarih: $tarih, ')
          ..write('saatDk: $saatDk, ')
          ..write('sureDk: $sureDk, ')
          ..write('hatirlatici: $hatirlatici, ')
          ..write('alarm: $alarm, ')
          ..write('yapildi: $yapildi, ')
          ..write('ilkTarih: $ilkTarih, ')
          ..write('sablonId: $sablonId, ')
          ..write('renk: $renk, ')
          ..write('notMetni: $notMetni, ')
          ..write('hatirlatmaDk: $hatirlatmaDk, ')
          ..write('tekrar: $tekrar, ')
          ..write('tekrarBitis: $tekrarBitis, ')
          ..write('seriId: $seriId, ')
          ..write('etkinlik: $etkinlik, ')
          ..write('konuTekrarId: $konuTekrarId, ')
          ..write('tekrarAdimi: $tekrarAdimi, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SablonlarTable extends Sablonlar
    with TableInfo<$SablonlarTable, Sablon> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SablonlarTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guncellendiMeta = const VerificationMeta(
    'guncellendi',
  );
  @override
  late final GeneratedColumn<DateTime> guncellendi = GeneratedColumn<DateTime>(
    'guncellendi',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _silindiMeta = const VerificationMeta(
    'silindi',
  );
  @override
  late final GeneratedColumn<bool> silindi = GeneratedColumn<bool>(
    'silindi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("silindi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _kirliMeta = const VerificationMeta('kirli');
  @override
  late final GeneratedColumn<bool> kirli = GeneratedColumn<bool>(
    'kirli',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("kirli" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _adMeta = const VerificationMeta('ad');
  @override
  late final GeneratedColumn<String> ad = GeneratedColumn<String>(
    'ad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _turMeta = const VerificationMeta('tur');
  @override
  late final GeneratedColumn<String> tur = GeneratedColumn<String>(
    'tur',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gunlerMeta = const VerificationMeta('gunler');
  @override
  late final GeneratedColumn<String> gunler = GeneratedColumn<String>(
    'gunler',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _gorevlerMeta = const VerificationMeta(
    'gorevler',
  );
  @override
  late final GeneratedColumn<String> gorevler = GeneratedColumn<String>(
    'gorevler',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guncellendi,
    silindi,
    kirli,
    ad,
    tur,
    gunler,
    gorevler,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sablonlar';
  @override
  VerificationContext validateIntegrity(
    Insertable<Sablon> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('guncellendi')) {
      context.handle(
        _guncellendiMeta,
        guncellendi.isAcceptableOrUnknown(
          data['guncellendi']!,
          _guncellendiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_guncellendiMeta);
    }
    if (data.containsKey('silindi')) {
      context.handle(
        _silindiMeta,
        silindi.isAcceptableOrUnknown(data['silindi']!, _silindiMeta),
      );
    }
    if (data.containsKey('kirli')) {
      context.handle(
        _kirliMeta,
        kirli.isAcceptableOrUnknown(data['kirli']!, _kirliMeta),
      );
    }
    if (data.containsKey('ad')) {
      context.handle(_adMeta, ad.isAcceptableOrUnknown(data['ad']!, _adMeta));
    } else if (isInserting) {
      context.missing(_adMeta);
    }
    if (data.containsKey('tur')) {
      context.handle(
        _turMeta,
        tur.isAcceptableOrUnknown(data['tur']!, _turMeta),
      );
    } else if (isInserting) {
      context.missing(_turMeta);
    }
    if (data.containsKey('gunler')) {
      context.handle(
        _gunlerMeta,
        gunler.isAcceptableOrUnknown(data['gunler']!, _gunlerMeta),
      );
    }
    if (data.containsKey('gorevler')) {
      context.handle(
        _gorevlerMeta,
        gorevler.isAcceptableOrUnknown(data['gorevler']!, _gorevlerMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Sablon map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sablon(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      guncellendi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}guncellendi'],
      )!,
      silindi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}silindi'],
      )!,
      kirli: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}kirli'],
      )!,
      ad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ad'],
      )!,
      tur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tur'],
      )!,
      gunler: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gunler'],
      )!,
      gorevler: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gorevler'],
      )!,
    );
  }

  @override
  $SablonlarTable createAlias(String alias) {
    return $SablonlarTable(attachedDatabase, alias);
  }
}

class Sablon extends DataClass implements Insertable<Sablon> {
  final String id;
  final DateTime guncellendi;
  final bool silindi;
  final bool kirli;
  final String ad;
  final String tur;

  /// Günlük şablon için seçilen haftanın günleri: "1,2,3,4,5"
  final String gunler;

  /// JSON liste: [{"baslik":..., "ders":..., "saatDk":..., "sureDk":..., "gun": 1..7}]
  final String gorevler;
  const Sablon({
    required this.id,
    required this.guncellendi,
    required this.silindi,
    required this.kirli,
    required this.ad,
    required this.tur,
    required this.gunler,
    required this.gorevler,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['guncellendi'] = Variable<DateTime>(guncellendi);
    map['silindi'] = Variable<bool>(silindi);
    map['kirli'] = Variable<bool>(kirli);
    map['ad'] = Variable<String>(ad);
    map['tur'] = Variable<String>(tur);
    map['gunler'] = Variable<String>(gunler);
    map['gorevler'] = Variable<String>(gorevler);
    return map;
  }

  SablonlarCompanion toCompanion(bool nullToAbsent) {
    return SablonlarCompanion(
      id: Value(id),
      guncellendi: Value(guncellendi),
      silindi: Value(silindi),
      kirli: Value(kirli),
      ad: Value(ad),
      tur: Value(tur),
      gunler: Value(gunler),
      gorevler: Value(gorevler),
    );
  }

  factory Sablon.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sablon(
      id: serializer.fromJson<String>(json['id']),
      guncellendi: serializer.fromJson<DateTime>(json['guncellendi']),
      silindi: serializer.fromJson<bool>(json['silindi']),
      kirli: serializer.fromJson<bool>(json['kirli']),
      ad: serializer.fromJson<String>(json['ad']),
      tur: serializer.fromJson<String>(json['tur']),
      gunler: serializer.fromJson<String>(json['gunler']),
      gorevler: serializer.fromJson<String>(json['gorevler']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'guncellendi': serializer.toJson<DateTime>(guncellendi),
      'silindi': serializer.toJson<bool>(silindi),
      'kirli': serializer.toJson<bool>(kirli),
      'ad': serializer.toJson<String>(ad),
      'tur': serializer.toJson<String>(tur),
      'gunler': serializer.toJson<String>(gunler),
      'gorevler': serializer.toJson<String>(gorevler),
    };
  }

  Sablon copyWith({
    String? id,
    DateTime? guncellendi,
    bool? silindi,
    bool? kirli,
    String? ad,
    String? tur,
    String? gunler,
    String? gorevler,
  }) => Sablon(
    id: id ?? this.id,
    guncellendi: guncellendi ?? this.guncellendi,
    silindi: silindi ?? this.silindi,
    kirli: kirli ?? this.kirli,
    ad: ad ?? this.ad,
    tur: tur ?? this.tur,
    gunler: gunler ?? this.gunler,
    gorevler: gorevler ?? this.gorevler,
  );
  Sablon copyWithCompanion(SablonlarCompanion data) {
    return Sablon(
      id: data.id.present ? data.id.value : this.id,
      guncellendi: data.guncellendi.present
          ? data.guncellendi.value
          : this.guncellendi,
      silindi: data.silindi.present ? data.silindi.value : this.silindi,
      kirli: data.kirli.present ? data.kirli.value : this.kirli,
      ad: data.ad.present ? data.ad.value : this.ad,
      tur: data.tur.present ? data.tur.value : this.tur,
      gunler: data.gunler.present ? data.gunler.value : this.gunler,
      gorevler: data.gorevler.present ? data.gorevler.value : this.gorevler,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sablon(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('ad: $ad, ')
          ..write('tur: $tur, ')
          ..write('gunler: $gunler, ')
          ..write('gorevler: $gorevler')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, guncellendi, silindi, kirli, ad, tur, gunler, gorevler);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sablon &&
          other.id == this.id &&
          other.guncellendi == this.guncellendi &&
          other.silindi == this.silindi &&
          other.kirli == this.kirli &&
          other.ad == this.ad &&
          other.tur == this.tur &&
          other.gunler == this.gunler &&
          other.gorevler == this.gorevler);
}

class SablonlarCompanion extends UpdateCompanion<Sablon> {
  final Value<String> id;
  final Value<DateTime> guncellendi;
  final Value<bool> silindi;
  final Value<bool> kirli;
  final Value<String> ad;
  final Value<String> tur;
  final Value<String> gunler;
  final Value<String> gorevler;
  final Value<int> rowid;
  const SablonlarCompanion({
    this.id = const Value.absent(),
    this.guncellendi = const Value.absent(),
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    this.ad = const Value.absent(),
    this.tur = const Value.absent(),
    this.gunler = const Value.absent(),
    this.gorevler = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SablonlarCompanion.insert({
    required String id,
    required DateTime guncellendi,
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    required String ad,
    required String tur,
    this.gunler = const Value.absent(),
    this.gorevler = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       guncellendi = Value(guncellendi),
       ad = Value(ad),
       tur = Value(tur);
  static Insertable<Sablon> custom({
    Expression<String>? id,
    Expression<DateTime>? guncellendi,
    Expression<bool>? silindi,
    Expression<bool>? kirli,
    Expression<String>? ad,
    Expression<String>? tur,
    Expression<String>? gunler,
    Expression<String>? gorevler,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guncellendi != null) 'guncellendi': guncellendi,
      if (silindi != null) 'silindi': silindi,
      if (kirli != null) 'kirli': kirli,
      if (ad != null) 'ad': ad,
      if (tur != null) 'tur': tur,
      if (gunler != null) 'gunler': gunler,
      if (gorevler != null) 'gorevler': gorevler,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SablonlarCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? guncellendi,
    Value<bool>? silindi,
    Value<bool>? kirli,
    Value<String>? ad,
    Value<String>? tur,
    Value<String>? gunler,
    Value<String>? gorevler,
    Value<int>? rowid,
  }) {
    return SablonlarCompanion(
      id: id ?? this.id,
      guncellendi: guncellendi ?? this.guncellendi,
      silindi: silindi ?? this.silindi,
      kirli: kirli ?? this.kirli,
      ad: ad ?? this.ad,
      tur: tur ?? this.tur,
      gunler: gunler ?? this.gunler,
      gorevler: gorevler ?? this.gorevler,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (guncellendi.present) {
      map['guncellendi'] = Variable<DateTime>(guncellendi.value);
    }
    if (silindi.present) {
      map['silindi'] = Variable<bool>(silindi.value);
    }
    if (kirli.present) {
      map['kirli'] = Variable<bool>(kirli.value);
    }
    if (ad.present) {
      map['ad'] = Variable<String>(ad.value);
    }
    if (tur.present) {
      map['tur'] = Variable<String>(tur.value);
    }
    if (gunler.present) {
      map['gunler'] = Variable<String>(gunler.value);
    }
    if (gorevler.present) {
      map['gorevler'] = Variable<String>(gorevler.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SablonlarCompanion(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('ad: $ad, ')
          ..write('tur: $tur, ')
          ..write('gunler: $gunler, ')
          ..write('gorevler: $gorevler, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AylikHedeflerTable extends AylikHedefler
    with TableInfo<$AylikHedeflerTable, AylikHedef> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AylikHedeflerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guncellendiMeta = const VerificationMeta(
    'guncellendi',
  );
  @override
  late final GeneratedColumn<DateTime> guncellendi = GeneratedColumn<DateTime>(
    'guncellendi',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _silindiMeta = const VerificationMeta(
    'silindi',
  );
  @override
  late final GeneratedColumn<bool> silindi = GeneratedColumn<bool>(
    'silindi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("silindi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _kirliMeta = const VerificationMeta('kirli');
  @override
  late final GeneratedColumn<bool> kirli = GeneratedColumn<bool>(
    'kirli',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("kirli" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _ayMeta = const VerificationMeta('ay');
  @override
  late final GeneratedColumn<String> ay = GeneratedColumn<String>(
    'ay',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _odakSaatMeta = const VerificationMeta(
    'odakSaat',
  );
  @override
  late final GeneratedColumn<int> odakSaat = GeneratedColumn<int>(
    'odak_saat',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _soruSayisiMeta = const VerificationMeta(
    'soruSayisi',
  );
  @override
  late final GeneratedColumn<int> soruSayisi = GeneratedColumn<int>(
    'soru_sayisi',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guncellendi,
    silindi,
    kirli,
    ay,
    odakSaat,
    soruSayisi,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'aylik_hedefler';
  @override
  VerificationContext validateIntegrity(
    Insertable<AylikHedef> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('guncellendi')) {
      context.handle(
        _guncellendiMeta,
        guncellendi.isAcceptableOrUnknown(
          data['guncellendi']!,
          _guncellendiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_guncellendiMeta);
    }
    if (data.containsKey('silindi')) {
      context.handle(
        _silindiMeta,
        silindi.isAcceptableOrUnknown(data['silindi']!, _silindiMeta),
      );
    }
    if (data.containsKey('kirli')) {
      context.handle(
        _kirliMeta,
        kirli.isAcceptableOrUnknown(data['kirli']!, _kirliMeta),
      );
    }
    if (data.containsKey('ay')) {
      context.handle(_ayMeta, ay.isAcceptableOrUnknown(data['ay']!, _ayMeta));
    } else if (isInserting) {
      context.missing(_ayMeta);
    }
    if (data.containsKey('odak_saat')) {
      context.handle(
        _odakSaatMeta,
        odakSaat.isAcceptableOrUnknown(data['odak_saat']!, _odakSaatMeta),
      );
    }
    if (data.containsKey('soru_sayisi')) {
      context.handle(
        _soruSayisiMeta,
        soruSayisi.isAcceptableOrUnknown(data['soru_sayisi']!, _soruSayisiMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AylikHedef map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AylikHedef(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      guncellendi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}guncellendi'],
      )!,
      silindi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}silindi'],
      )!,
      kirli: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}kirli'],
      )!,
      ay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ay'],
      )!,
      odakSaat: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}odak_saat'],
      )!,
      soruSayisi: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}soru_sayisi'],
      )!,
    );
  }

  @override
  $AylikHedeflerTable createAlias(String alias) {
    return $AylikHedeflerTable(attachedDatabase, alias);
  }
}

class AylikHedef extends DataClass implements Insertable<AylikHedef> {
  final String id;
  final DateTime guncellendi;
  final bool silindi;
  final bool kirli;
  final String ay;
  final int odakSaat;
  final int soruSayisi;
  const AylikHedef({
    required this.id,
    required this.guncellendi,
    required this.silindi,
    required this.kirli,
    required this.ay,
    required this.odakSaat,
    required this.soruSayisi,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['guncellendi'] = Variable<DateTime>(guncellendi);
    map['silindi'] = Variable<bool>(silindi);
    map['kirli'] = Variable<bool>(kirli);
    map['ay'] = Variable<String>(ay);
    map['odak_saat'] = Variable<int>(odakSaat);
    map['soru_sayisi'] = Variable<int>(soruSayisi);
    return map;
  }

  AylikHedeflerCompanion toCompanion(bool nullToAbsent) {
    return AylikHedeflerCompanion(
      id: Value(id),
      guncellendi: Value(guncellendi),
      silindi: Value(silindi),
      kirli: Value(kirli),
      ay: Value(ay),
      odakSaat: Value(odakSaat),
      soruSayisi: Value(soruSayisi),
    );
  }

  factory AylikHedef.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AylikHedef(
      id: serializer.fromJson<String>(json['id']),
      guncellendi: serializer.fromJson<DateTime>(json['guncellendi']),
      silindi: serializer.fromJson<bool>(json['silindi']),
      kirli: serializer.fromJson<bool>(json['kirli']),
      ay: serializer.fromJson<String>(json['ay']),
      odakSaat: serializer.fromJson<int>(json['odakSaat']),
      soruSayisi: serializer.fromJson<int>(json['soruSayisi']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'guncellendi': serializer.toJson<DateTime>(guncellendi),
      'silindi': serializer.toJson<bool>(silindi),
      'kirli': serializer.toJson<bool>(kirli),
      'ay': serializer.toJson<String>(ay),
      'odakSaat': serializer.toJson<int>(odakSaat),
      'soruSayisi': serializer.toJson<int>(soruSayisi),
    };
  }

  AylikHedef copyWith({
    String? id,
    DateTime? guncellendi,
    bool? silindi,
    bool? kirli,
    String? ay,
    int? odakSaat,
    int? soruSayisi,
  }) => AylikHedef(
    id: id ?? this.id,
    guncellendi: guncellendi ?? this.guncellendi,
    silindi: silindi ?? this.silindi,
    kirli: kirli ?? this.kirli,
    ay: ay ?? this.ay,
    odakSaat: odakSaat ?? this.odakSaat,
    soruSayisi: soruSayisi ?? this.soruSayisi,
  );
  AylikHedef copyWithCompanion(AylikHedeflerCompanion data) {
    return AylikHedef(
      id: data.id.present ? data.id.value : this.id,
      guncellendi: data.guncellendi.present
          ? data.guncellendi.value
          : this.guncellendi,
      silindi: data.silindi.present ? data.silindi.value : this.silindi,
      kirli: data.kirli.present ? data.kirli.value : this.kirli,
      ay: data.ay.present ? data.ay.value : this.ay,
      odakSaat: data.odakSaat.present ? data.odakSaat.value : this.odakSaat,
      soruSayisi: data.soruSayisi.present
          ? data.soruSayisi.value
          : this.soruSayisi,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AylikHedef(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('ay: $ay, ')
          ..write('odakSaat: $odakSaat, ')
          ..write('soruSayisi: $soruSayisi')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, guncellendi, silindi, kirli, ay, odakSaat, soruSayisi);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AylikHedef &&
          other.id == this.id &&
          other.guncellendi == this.guncellendi &&
          other.silindi == this.silindi &&
          other.kirli == this.kirli &&
          other.ay == this.ay &&
          other.odakSaat == this.odakSaat &&
          other.soruSayisi == this.soruSayisi);
}

class AylikHedeflerCompanion extends UpdateCompanion<AylikHedef> {
  final Value<String> id;
  final Value<DateTime> guncellendi;
  final Value<bool> silindi;
  final Value<bool> kirli;
  final Value<String> ay;
  final Value<int> odakSaat;
  final Value<int> soruSayisi;
  final Value<int> rowid;
  const AylikHedeflerCompanion({
    this.id = const Value.absent(),
    this.guncellendi = const Value.absent(),
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    this.ay = const Value.absent(),
    this.odakSaat = const Value.absent(),
    this.soruSayisi = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AylikHedeflerCompanion.insert({
    required String id,
    required DateTime guncellendi,
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    required String ay,
    this.odakSaat = const Value.absent(),
    this.soruSayisi = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       guncellendi = Value(guncellendi),
       ay = Value(ay);
  static Insertable<AylikHedef> custom({
    Expression<String>? id,
    Expression<DateTime>? guncellendi,
    Expression<bool>? silindi,
    Expression<bool>? kirli,
    Expression<String>? ay,
    Expression<int>? odakSaat,
    Expression<int>? soruSayisi,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guncellendi != null) 'guncellendi': guncellendi,
      if (silindi != null) 'silindi': silindi,
      if (kirli != null) 'kirli': kirli,
      if (ay != null) 'ay': ay,
      if (odakSaat != null) 'odak_saat': odakSaat,
      if (soruSayisi != null) 'soru_sayisi': soruSayisi,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AylikHedeflerCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? guncellendi,
    Value<bool>? silindi,
    Value<bool>? kirli,
    Value<String>? ay,
    Value<int>? odakSaat,
    Value<int>? soruSayisi,
    Value<int>? rowid,
  }) {
    return AylikHedeflerCompanion(
      id: id ?? this.id,
      guncellendi: guncellendi ?? this.guncellendi,
      silindi: silindi ?? this.silindi,
      kirli: kirli ?? this.kirli,
      ay: ay ?? this.ay,
      odakSaat: odakSaat ?? this.odakSaat,
      soruSayisi: soruSayisi ?? this.soruSayisi,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (guncellendi.present) {
      map['guncellendi'] = Variable<DateTime>(guncellendi.value);
    }
    if (silindi.present) {
      map['silindi'] = Variable<bool>(silindi.value);
    }
    if (kirli.present) {
      map['kirli'] = Variable<bool>(kirli.value);
    }
    if (ay.present) {
      map['ay'] = Variable<String>(ay.value);
    }
    if (odakSaat.present) {
      map['odak_saat'] = Variable<int>(odakSaat.value);
    }
    if (soruSayisi.present) {
      map['soru_sayisi'] = Variable<int>(soruSayisi.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AylikHedeflerCompanion(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('ay: $ay, ')
          ..write('odakSaat: $odakSaat, ')
          ..write('soruSayisi: $soruSayisi, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DefterKayitlariTable extends DefterKayitlari
    with TableInfo<$DefterKayitlariTable, DefterKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DefterKayitlariTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guncellendiMeta = const VerificationMeta(
    'guncellendi',
  );
  @override
  late final GeneratedColumn<DateTime> guncellendi = GeneratedColumn<DateTime>(
    'guncellendi',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _silindiMeta = const VerificationMeta(
    'silindi',
  );
  @override
  late final GeneratedColumn<bool> silindi = GeneratedColumn<bool>(
    'silindi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("silindi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _kirliMeta = const VerificationMeta('kirli');
  @override
  late final GeneratedColumn<bool> kirli = GeneratedColumn<bool>(
    'kirli',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("kirli" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _defterMeta = const VerificationMeta('defter');
  @override
  late final GeneratedColumn<String> defter = GeneratedColumn<String>(
    'defter',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dersMeta = const VerificationMeta('ders');
  @override
  late final GeneratedColumn<String> ders = GeneratedColumn<String>(
    'ders',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _konuMeta = const VerificationMeta('konu');
  @override
  late final GeneratedColumn<String> konu = GeneratedColumn<String>(
    'konu',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mufredatMeta = const VerificationMeta(
    'mufredat',
  );
  @override
  late final GeneratedColumn<String> mufredat = GeneratedColumn<String>(
    'mufredat',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kaynakIdMeta = const VerificationMeta(
    'kaynakId',
  );
  @override
  late final GeneratedColumn<String> kaynakId = GeneratedColumn<String>(
    'kaynak_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _yerMeta = const VerificationMeta('yer');
  @override
  late final GeneratedColumn<String> yer = GeneratedColumn<String>(
    'yer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notMetniMeta = const VerificationMeta(
    'notMetni',
  );
  @override
  late final GeneratedColumn<String> notMetni = GeneratedColumn<String>(
    'not_metni',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hataTuruMeta = const VerificationMeta(
    'hataTuru',
  );
  @override
  late final GeneratedColumn<String> hataTuru = GeneratedColumn<String>(
    'hata_turu',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _etiketMeta = const VerificationMeta('etiket');
  @override
  late final GeneratedColumn<String> etiket = GeneratedColumn<String>(
    'etiket',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _zorlukMeta = const VerificationMeta('zorluk');
  @override
  late final GeneratedColumn<int> zorluk = GeneratedColumn<int>(
    'zorluk',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fotoVarMeta = const VerificationMeta(
    'fotoVar',
  );
  @override
  late final GeneratedColumn<bool> fotoVar = GeneratedColumn<bool>(
    'foto_var',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("foto_var" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _tekrarAsamaMeta = const VerificationMeta(
    'tekrarAsama',
  );
  @override
  late final GeneratedColumn<int> tekrarAsama = GeneratedColumn<int>(
    'tekrar_asama',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _tekrarTarihiMeta = const VerificationMeta(
    'tekrarTarihi',
  );
  @override
  late final GeneratedColumn<String> tekrarTarihi = GeneratedColumn<String>(
    'tekrar_tarihi',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _olusturulduMeta = const VerificationMeta(
    'olusturuldu',
  );
  @override
  late final GeneratedColumn<DateTime> olusturuldu = GeneratedColumn<DateTime>(
    'olusturuldu',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _klasorIdMeta = const VerificationMeta(
    'klasorId',
  );
  @override
  late final GeneratedColumn<String> klasorId = GeneratedColumn<String>(
    'klasor_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guncellendi,
    silindi,
    kirli,
    defter,
    ders,
    konu,
    mufredat,
    kaynakId,
    yer,
    notMetni,
    hataTuru,
    etiket,
    zorluk,
    fotoVar,
    tekrarAsama,
    tekrarTarihi,
    olusturuldu,
    klasorId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'defter_kayitlari';
  @override
  VerificationContext validateIntegrity(
    Insertable<DefterKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('guncellendi')) {
      context.handle(
        _guncellendiMeta,
        guncellendi.isAcceptableOrUnknown(
          data['guncellendi']!,
          _guncellendiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_guncellendiMeta);
    }
    if (data.containsKey('silindi')) {
      context.handle(
        _silindiMeta,
        silindi.isAcceptableOrUnknown(data['silindi']!, _silindiMeta),
      );
    }
    if (data.containsKey('kirli')) {
      context.handle(
        _kirliMeta,
        kirli.isAcceptableOrUnknown(data['kirli']!, _kirliMeta),
      );
    }
    if (data.containsKey('defter')) {
      context.handle(
        _defterMeta,
        defter.isAcceptableOrUnknown(data['defter']!, _defterMeta),
      );
    } else if (isInserting) {
      context.missing(_defterMeta);
    }
    if (data.containsKey('ders')) {
      context.handle(
        _dersMeta,
        ders.isAcceptableOrUnknown(data['ders']!, _dersMeta),
      );
    }
    if (data.containsKey('konu')) {
      context.handle(
        _konuMeta,
        konu.isAcceptableOrUnknown(data['konu']!, _konuMeta),
      );
    }
    if (data.containsKey('mufredat')) {
      context.handle(
        _mufredatMeta,
        mufredat.isAcceptableOrUnknown(data['mufredat']!, _mufredatMeta),
      );
    }
    if (data.containsKey('kaynak_id')) {
      context.handle(
        _kaynakIdMeta,
        kaynakId.isAcceptableOrUnknown(data['kaynak_id']!, _kaynakIdMeta),
      );
    }
    if (data.containsKey('yer')) {
      context.handle(
        _yerMeta,
        yer.isAcceptableOrUnknown(data['yer']!, _yerMeta),
      );
    }
    if (data.containsKey('not_metni')) {
      context.handle(
        _notMetniMeta,
        notMetni.isAcceptableOrUnknown(data['not_metni']!, _notMetniMeta),
      );
    }
    if (data.containsKey('hata_turu')) {
      context.handle(
        _hataTuruMeta,
        hataTuru.isAcceptableOrUnknown(data['hata_turu']!, _hataTuruMeta),
      );
    }
    if (data.containsKey('etiket')) {
      context.handle(
        _etiketMeta,
        etiket.isAcceptableOrUnknown(data['etiket']!, _etiketMeta),
      );
    }
    if (data.containsKey('zorluk')) {
      context.handle(
        _zorlukMeta,
        zorluk.isAcceptableOrUnknown(data['zorluk']!, _zorlukMeta),
      );
    }
    if (data.containsKey('foto_var')) {
      context.handle(
        _fotoVarMeta,
        fotoVar.isAcceptableOrUnknown(data['foto_var']!, _fotoVarMeta),
      );
    }
    if (data.containsKey('tekrar_asama')) {
      context.handle(
        _tekrarAsamaMeta,
        tekrarAsama.isAcceptableOrUnknown(
          data['tekrar_asama']!,
          _tekrarAsamaMeta,
        ),
      );
    }
    if (data.containsKey('tekrar_tarihi')) {
      context.handle(
        _tekrarTarihiMeta,
        tekrarTarihi.isAcceptableOrUnknown(
          data['tekrar_tarihi']!,
          _tekrarTarihiMeta,
        ),
      );
    }
    if (data.containsKey('olusturuldu')) {
      context.handle(
        _olusturulduMeta,
        olusturuldu.isAcceptableOrUnknown(
          data['olusturuldu']!,
          _olusturulduMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_olusturulduMeta);
    }
    if (data.containsKey('klasor_id')) {
      context.handle(
        _klasorIdMeta,
        klasorId.isAcceptableOrUnknown(data['klasor_id']!, _klasorIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DefterKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DefterKaydi(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      guncellendi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}guncellendi'],
      )!,
      silindi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}silindi'],
      )!,
      kirli: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}kirli'],
      )!,
      defter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}defter'],
      )!,
      ders: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ders'],
      ),
      konu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}konu'],
      ),
      mufredat: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mufredat'],
      ),
      kaynakId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kaynak_id'],
      ),
      yer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}yer'],
      ),
      notMetni: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}not_metni'],
      ),
      hataTuru: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hata_turu'],
      ),
      etiket: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etiket'],
      ),
      zorluk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}zorluk'],
      ),
      fotoVar: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}foto_var'],
      )!,
      tekrarAsama: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tekrar_asama'],
      )!,
      tekrarTarihi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tekrar_tarihi'],
      ),
      olusturuldu: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}olusturuldu'],
      )!,
      klasorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}klasor_id'],
      ),
    );
  }

  @override
  $DefterKayitlariTable createAlias(String alias) {
    return $DefterKayitlariTable(attachedDatabase, alias);
  }
}

class DefterKaydi extends DataClass implements Insertable<DefterKaydi> {
  final String id;
  final DateTime guncellendi;
  final bool silindi;
  final bool kirli;

  /// yanlislar / iyi_sorular / notlar / onemli
  final String defter;
  final String? ders;
  final String? konu;

  /// klasik / maarif (boşsa klasik). Sürüm 2'de eklendi.
  final String? mufredat;
  final String? kaynakId;

  /// Kaynaktaki yer: "s. 142 / 7" ya da "Deneme 5 · soru 12"
  final String? yer;
  final String? notMetni;
  final String? hataTuru;

  /// İyi sorular: ogretici / zorlayici
  final String? etiket;
  final int? zorluk;
  final bool fotoVar;
  final int tekrarAsama;
  final String? tekrarTarihi;
  final DateTime olusturuldu;

  /// Sürüm 5: kaydın durduğu klasör (boşsa defterin ana sayfasında).
  final String? klasorId;
  const DefterKaydi({
    required this.id,
    required this.guncellendi,
    required this.silindi,
    required this.kirli,
    required this.defter,
    this.ders,
    this.konu,
    this.mufredat,
    this.kaynakId,
    this.yer,
    this.notMetni,
    this.hataTuru,
    this.etiket,
    this.zorluk,
    required this.fotoVar,
    required this.tekrarAsama,
    this.tekrarTarihi,
    required this.olusturuldu,
    this.klasorId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['guncellendi'] = Variable<DateTime>(guncellendi);
    map['silindi'] = Variable<bool>(silindi);
    map['kirli'] = Variable<bool>(kirli);
    map['defter'] = Variable<String>(defter);
    if (!nullToAbsent || ders != null) {
      map['ders'] = Variable<String>(ders);
    }
    if (!nullToAbsent || konu != null) {
      map['konu'] = Variable<String>(konu);
    }
    if (!nullToAbsent || mufredat != null) {
      map['mufredat'] = Variable<String>(mufredat);
    }
    if (!nullToAbsent || kaynakId != null) {
      map['kaynak_id'] = Variable<String>(kaynakId);
    }
    if (!nullToAbsent || yer != null) {
      map['yer'] = Variable<String>(yer);
    }
    if (!nullToAbsent || notMetni != null) {
      map['not_metni'] = Variable<String>(notMetni);
    }
    if (!nullToAbsent || hataTuru != null) {
      map['hata_turu'] = Variable<String>(hataTuru);
    }
    if (!nullToAbsent || etiket != null) {
      map['etiket'] = Variable<String>(etiket);
    }
    if (!nullToAbsent || zorluk != null) {
      map['zorluk'] = Variable<int>(zorluk);
    }
    map['foto_var'] = Variable<bool>(fotoVar);
    map['tekrar_asama'] = Variable<int>(tekrarAsama);
    if (!nullToAbsent || tekrarTarihi != null) {
      map['tekrar_tarihi'] = Variable<String>(tekrarTarihi);
    }
    map['olusturuldu'] = Variable<DateTime>(olusturuldu);
    if (!nullToAbsent || klasorId != null) {
      map['klasor_id'] = Variable<String>(klasorId);
    }
    return map;
  }

  DefterKayitlariCompanion toCompanion(bool nullToAbsent) {
    return DefterKayitlariCompanion(
      id: Value(id),
      guncellendi: Value(guncellendi),
      silindi: Value(silindi),
      kirli: Value(kirli),
      defter: Value(defter),
      ders: ders == null && nullToAbsent ? const Value.absent() : Value(ders),
      konu: konu == null && nullToAbsent ? const Value.absent() : Value(konu),
      mufredat: mufredat == null && nullToAbsent
          ? const Value.absent()
          : Value(mufredat),
      kaynakId: kaynakId == null && nullToAbsent
          ? const Value.absent()
          : Value(kaynakId),
      yer: yer == null && nullToAbsent ? const Value.absent() : Value(yer),
      notMetni: notMetni == null && nullToAbsent
          ? const Value.absent()
          : Value(notMetni),
      hataTuru: hataTuru == null && nullToAbsent
          ? const Value.absent()
          : Value(hataTuru),
      etiket: etiket == null && nullToAbsent
          ? const Value.absent()
          : Value(etiket),
      zorluk: zorluk == null && nullToAbsent
          ? const Value.absent()
          : Value(zorluk),
      fotoVar: Value(fotoVar),
      tekrarAsama: Value(tekrarAsama),
      tekrarTarihi: tekrarTarihi == null && nullToAbsent
          ? const Value.absent()
          : Value(tekrarTarihi),
      olusturuldu: Value(olusturuldu),
      klasorId: klasorId == null && nullToAbsent
          ? const Value.absent()
          : Value(klasorId),
    );
  }

  factory DefterKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DefterKaydi(
      id: serializer.fromJson<String>(json['id']),
      guncellendi: serializer.fromJson<DateTime>(json['guncellendi']),
      silindi: serializer.fromJson<bool>(json['silindi']),
      kirli: serializer.fromJson<bool>(json['kirli']),
      defter: serializer.fromJson<String>(json['defter']),
      ders: serializer.fromJson<String?>(json['ders']),
      konu: serializer.fromJson<String?>(json['konu']),
      mufredat: serializer.fromJson<String?>(json['mufredat']),
      kaynakId: serializer.fromJson<String?>(json['kaynakId']),
      yer: serializer.fromJson<String?>(json['yer']),
      notMetni: serializer.fromJson<String?>(json['notMetni']),
      hataTuru: serializer.fromJson<String?>(json['hataTuru']),
      etiket: serializer.fromJson<String?>(json['etiket']),
      zorluk: serializer.fromJson<int?>(json['zorluk']),
      fotoVar: serializer.fromJson<bool>(json['fotoVar']),
      tekrarAsama: serializer.fromJson<int>(json['tekrarAsama']),
      tekrarTarihi: serializer.fromJson<String?>(json['tekrarTarihi']),
      olusturuldu: serializer.fromJson<DateTime>(json['olusturuldu']),
      klasorId: serializer.fromJson<String?>(json['klasorId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'guncellendi': serializer.toJson<DateTime>(guncellendi),
      'silindi': serializer.toJson<bool>(silindi),
      'kirli': serializer.toJson<bool>(kirli),
      'defter': serializer.toJson<String>(defter),
      'ders': serializer.toJson<String?>(ders),
      'konu': serializer.toJson<String?>(konu),
      'mufredat': serializer.toJson<String?>(mufredat),
      'kaynakId': serializer.toJson<String?>(kaynakId),
      'yer': serializer.toJson<String?>(yer),
      'notMetni': serializer.toJson<String?>(notMetni),
      'hataTuru': serializer.toJson<String?>(hataTuru),
      'etiket': serializer.toJson<String?>(etiket),
      'zorluk': serializer.toJson<int?>(zorluk),
      'fotoVar': serializer.toJson<bool>(fotoVar),
      'tekrarAsama': serializer.toJson<int>(tekrarAsama),
      'tekrarTarihi': serializer.toJson<String?>(tekrarTarihi),
      'olusturuldu': serializer.toJson<DateTime>(olusturuldu),
      'klasorId': serializer.toJson<String?>(klasorId),
    };
  }

  DefterKaydi copyWith({
    String? id,
    DateTime? guncellendi,
    bool? silindi,
    bool? kirli,
    String? defter,
    Value<String?> ders = const Value.absent(),
    Value<String?> konu = const Value.absent(),
    Value<String?> mufredat = const Value.absent(),
    Value<String?> kaynakId = const Value.absent(),
    Value<String?> yer = const Value.absent(),
    Value<String?> notMetni = const Value.absent(),
    Value<String?> hataTuru = const Value.absent(),
    Value<String?> etiket = const Value.absent(),
    Value<int?> zorluk = const Value.absent(),
    bool? fotoVar,
    int? tekrarAsama,
    Value<String?> tekrarTarihi = const Value.absent(),
    DateTime? olusturuldu,
    Value<String?> klasorId = const Value.absent(),
  }) => DefterKaydi(
    id: id ?? this.id,
    guncellendi: guncellendi ?? this.guncellendi,
    silindi: silindi ?? this.silindi,
    kirli: kirli ?? this.kirli,
    defter: defter ?? this.defter,
    ders: ders.present ? ders.value : this.ders,
    konu: konu.present ? konu.value : this.konu,
    mufredat: mufredat.present ? mufredat.value : this.mufredat,
    kaynakId: kaynakId.present ? kaynakId.value : this.kaynakId,
    yer: yer.present ? yer.value : this.yer,
    notMetni: notMetni.present ? notMetni.value : this.notMetni,
    hataTuru: hataTuru.present ? hataTuru.value : this.hataTuru,
    etiket: etiket.present ? etiket.value : this.etiket,
    zorluk: zorluk.present ? zorluk.value : this.zorluk,
    fotoVar: fotoVar ?? this.fotoVar,
    tekrarAsama: tekrarAsama ?? this.tekrarAsama,
    tekrarTarihi: tekrarTarihi.present ? tekrarTarihi.value : this.tekrarTarihi,
    olusturuldu: olusturuldu ?? this.olusturuldu,
    klasorId: klasorId.present ? klasorId.value : this.klasorId,
  );
  DefterKaydi copyWithCompanion(DefterKayitlariCompanion data) {
    return DefterKaydi(
      id: data.id.present ? data.id.value : this.id,
      guncellendi: data.guncellendi.present
          ? data.guncellendi.value
          : this.guncellendi,
      silindi: data.silindi.present ? data.silindi.value : this.silindi,
      kirli: data.kirli.present ? data.kirli.value : this.kirli,
      defter: data.defter.present ? data.defter.value : this.defter,
      ders: data.ders.present ? data.ders.value : this.ders,
      konu: data.konu.present ? data.konu.value : this.konu,
      mufredat: data.mufredat.present ? data.mufredat.value : this.mufredat,
      kaynakId: data.kaynakId.present ? data.kaynakId.value : this.kaynakId,
      yer: data.yer.present ? data.yer.value : this.yer,
      notMetni: data.notMetni.present ? data.notMetni.value : this.notMetni,
      hataTuru: data.hataTuru.present ? data.hataTuru.value : this.hataTuru,
      etiket: data.etiket.present ? data.etiket.value : this.etiket,
      zorluk: data.zorluk.present ? data.zorluk.value : this.zorluk,
      fotoVar: data.fotoVar.present ? data.fotoVar.value : this.fotoVar,
      tekrarAsama: data.tekrarAsama.present
          ? data.tekrarAsama.value
          : this.tekrarAsama,
      tekrarTarihi: data.tekrarTarihi.present
          ? data.tekrarTarihi.value
          : this.tekrarTarihi,
      olusturuldu: data.olusturuldu.present
          ? data.olusturuldu.value
          : this.olusturuldu,
      klasorId: data.klasorId.present ? data.klasorId.value : this.klasorId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DefterKaydi(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('defter: $defter, ')
          ..write('ders: $ders, ')
          ..write('konu: $konu, ')
          ..write('mufredat: $mufredat, ')
          ..write('kaynakId: $kaynakId, ')
          ..write('yer: $yer, ')
          ..write('notMetni: $notMetni, ')
          ..write('hataTuru: $hataTuru, ')
          ..write('etiket: $etiket, ')
          ..write('zorluk: $zorluk, ')
          ..write('fotoVar: $fotoVar, ')
          ..write('tekrarAsama: $tekrarAsama, ')
          ..write('tekrarTarihi: $tekrarTarihi, ')
          ..write('olusturuldu: $olusturuldu, ')
          ..write('klasorId: $klasorId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    guncellendi,
    silindi,
    kirli,
    defter,
    ders,
    konu,
    mufredat,
    kaynakId,
    yer,
    notMetni,
    hataTuru,
    etiket,
    zorluk,
    fotoVar,
    tekrarAsama,
    tekrarTarihi,
    olusturuldu,
    klasorId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DefterKaydi &&
          other.id == this.id &&
          other.guncellendi == this.guncellendi &&
          other.silindi == this.silindi &&
          other.kirli == this.kirli &&
          other.defter == this.defter &&
          other.ders == this.ders &&
          other.konu == this.konu &&
          other.mufredat == this.mufredat &&
          other.kaynakId == this.kaynakId &&
          other.yer == this.yer &&
          other.notMetni == this.notMetni &&
          other.hataTuru == this.hataTuru &&
          other.etiket == this.etiket &&
          other.zorluk == this.zorluk &&
          other.fotoVar == this.fotoVar &&
          other.tekrarAsama == this.tekrarAsama &&
          other.tekrarTarihi == this.tekrarTarihi &&
          other.olusturuldu == this.olusturuldu &&
          other.klasorId == this.klasorId);
}

class DefterKayitlariCompanion extends UpdateCompanion<DefterKaydi> {
  final Value<String> id;
  final Value<DateTime> guncellendi;
  final Value<bool> silindi;
  final Value<bool> kirli;
  final Value<String> defter;
  final Value<String?> ders;
  final Value<String?> konu;
  final Value<String?> mufredat;
  final Value<String?> kaynakId;
  final Value<String?> yer;
  final Value<String?> notMetni;
  final Value<String?> hataTuru;
  final Value<String?> etiket;
  final Value<int?> zorluk;
  final Value<bool> fotoVar;
  final Value<int> tekrarAsama;
  final Value<String?> tekrarTarihi;
  final Value<DateTime> olusturuldu;
  final Value<String?> klasorId;
  final Value<int> rowid;
  const DefterKayitlariCompanion({
    this.id = const Value.absent(),
    this.guncellendi = const Value.absent(),
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    this.defter = const Value.absent(),
    this.ders = const Value.absent(),
    this.konu = const Value.absent(),
    this.mufredat = const Value.absent(),
    this.kaynakId = const Value.absent(),
    this.yer = const Value.absent(),
    this.notMetni = const Value.absent(),
    this.hataTuru = const Value.absent(),
    this.etiket = const Value.absent(),
    this.zorluk = const Value.absent(),
    this.fotoVar = const Value.absent(),
    this.tekrarAsama = const Value.absent(),
    this.tekrarTarihi = const Value.absent(),
    this.olusturuldu = const Value.absent(),
    this.klasorId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DefterKayitlariCompanion.insert({
    required String id,
    required DateTime guncellendi,
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    required String defter,
    this.ders = const Value.absent(),
    this.konu = const Value.absent(),
    this.mufredat = const Value.absent(),
    this.kaynakId = const Value.absent(),
    this.yer = const Value.absent(),
    this.notMetni = const Value.absent(),
    this.hataTuru = const Value.absent(),
    this.etiket = const Value.absent(),
    this.zorluk = const Value.absent(),
    this.fotoVar = const Value.absent(),
    this.tekrarAsama = const Value.absent(),
    this.tekrarTarihi = const Value.absent(),
    required DateTime olusturuldu,
    this.klasorId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       guncellendi = Value(guncellendi),
       defter = Value(defter),
       olusturuldu = Value(olusturuldu);
  static Insertable<DefterKaydi> custom({
    Expression<String>? id,
    Expression<DateTime>? guncellendi,
    Expression<bool>? silindi,
    Expression<bool>? kirli,
    Expression<String>? defter,
    Expression<String>? ders,
    Expression<String>? konu,
    Expression<String>? mufredat,
    Expression<String>? kaynakId,
    Expression<String>? yer,
    Expression<String>? notMetni,
    Expression<String>? hataTuru,
    Expression<String>? etiket,
    Expression<int>? zorluk,
    Expression<bool>? fotoVar,
    Expression<int>? tekrarAsama,
    Expression<String>? tekrarTarihi,
    Expression<DateTime>? olusturuldu,
    Expression<String>? klasorId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guncellendi != null) 'guncellendi': guncellendi,
      if (silindi != null) 'silindi': silindi,
      if (kirli != null) 'kirli': kirli,
      if (defter != null) 'defter': defter,
      if (ders != null) 'ders': ders,
      if (konu != null) 'konu': konu,
      if (mufredat != null) 'mufredat': mufredat,
      if (kaynakId != null) 'kaynak_id': kaynakId,
      if (yer != null) 'yer': yer,
      if (notMetni != null) 'not_metni': notMetni,
      if (hataTuru != null) 'hata_turu': hataTuru,
      if (etiket != null) 'etiket': etiket,
      if (zorluk != null) 'zorluk': zorluk,
      if (fotoVar != null) 'foto_var': fotoVar,
      if (tekrarAsama != null) 'tekrar_asama': tekrarAsama,
      if (tekrarTarihi != null) 'tekrar_tarihi': tekrarTarihi,
      if (olusturuldu != null) 'olusturuldu': olusturuldu,
      if (klasorId != null) 'klasor_id': klasorId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DefterKayitlariCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? guncellendi,
    Value<bool>? silindi,
    Value<bool>? kirli,
    Value<String>? defter,
    Value<String?>? ders,
    Value<String?>? konu,
    Value<String?>? mufredat,
    Value<String?>? kaynakId,
    Value<String?>? yer,
    Value<String?>? notMetni,
    Value<String?>? hataTuru,
    Value<String?>? etiket,
    Value<int?>? zorluk,
    Value<bool>? fotoVar,
    Value<int>? tekrarAsama,
    Value<String?>? tekrarTarihi,
    Value<DateTime>? olusturuldu,
    Value<String?>? klasorId,
    Value<int>? rowid,
  }) {
    return DefterKayitlariCompanion(
      id: id ?? this.id,
      guncellendi: guncellendi ?? this.guncellendi,
      silindi: silindi ?? this.silindi,
      kirli: kirli ?? this.kirli,
      defter: defter ?? this.defter,
      ders: ders ?? this.ders,
      konu: konu ?? this.konu,
      mufredat: mufredat ?? this.mufredat,
      kaynakId: kaynakId ?? this.kaynakId,
      yer: yer ?? this.yer,
      notMetni: notMetni ?? this.notMetni,
      hataTuru: hataTuru ?? this.hataTuru,
      etiket: etiket ?? this.etiket,
      zorluk: zorluk ?? this.zorluk,
      fotoVar: fotoVar ?? this.fotoVar,
      tekrarAsama: tekrarAsama ?? this.tekrarAsama,
      tekrarTarihi: tekrarTarihi ?? this.tekrarTarihi,
      olusturuldu: olusturuldu ?? this.olusturuldu,
      klasorId: klasorId ?? this.klasorId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (guncellendi.present) {
      map['guncellendi'] = Variable<DateTime>(guncellendi.value);
    }
    if (silindi.present) {
      map['silindi'] = Variable<bool>(silindi.value);
    }
    if (kirli.present) {
      map['kirli'] = Variable<bool>(kirli.value);
    }
    if (defter.present) {
      map['defter'] = Variable<String>(defter.value);
    }
    if (ders.present) {
      map['ders'] = Variable<String>(ders.value);
    }
    if (konu.present) {
      map['konu'] = Variable<String>(konu.value);
    }
    if (mufredat.present) {
      map['mufredat'] = Variable<String>(mufredat.value);
    }
    if (kaynakId.present) {
      map['kaynak_id'] = Variable<String>(kaynakId.value);
    }
    if (yer.present) {
      map['yer'] = Variable<String>(yer.value);
    }
    if (notMetni.present) {
      map['not_metni'] = Variable<String>(notMetni.value);
    }
    if (hataTuru.present) {
      map['hata_turu'] = Variable<String>(hataTuru.value);
    }
    if (etiket.present) {
      map['etiket'] = Variable<String>(etiket.value);
    }
    if (zorluk.present) {
      map['zorluk'] = Variable<int>(zorluk.value);
    }
    if (fotoVar.present) {
      map['foto_var'] = Variable<bool>(fotoVar.value);
    }
    if (tekrarAsama.present) {
      map['tekrar_asama'] = Variable<int>(tekrarAsama.value);
    }
    if (tekrarTarihi.present) {
      map['tekrar_tarihi'] = Variable<String>(tekrarTarihi.value);
    }
    if (olusturuldu.present) {
      map['olusturuldu'] = Variable<DateTime>(olusturuldu.value);
    }
    if (klasorId.present) {
      map['klasor_id'] = Variable<String>(klasorId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DefterKayitlariCompanion(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('defter: $defter, ')
          ..write('ders: $ders, ')
          ..write('konu: $konu, ')
          ..write('mufredat: $mufredat, ')
          ..write('kaynakId: $kaynakId, ')
          ..write('yer: $yer, ')
          ..write('notMetni: $notMetni, ')
          ..write('hataTuru: $hataTuru, ')
          ..write('etiket: $etiket, ')
          ..write('zorluk: $zorluk, ')
          ..write('fotoVar: $fotoVar, ')
          ..write('tekrarAsama: $tekrarAsama, ')
          ..write('tekrarTarihi: $tekrarTarihi, ')
          ..write('olusturuldu: $olusturuldu, ')
          ..write('klasorId: $klasorId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KlasorlerTable extends Klasorler
    with TableInfo<$KlasorlerTable, Klasor> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KlasorlerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guncellendiMeta = const VerificationMeta(
    'guncellendi',
  );
  @override
  late final GeneratedColumn<DateTime> guncellendi = GeneratedColumn<DateTime>(
    'guncellendi',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _silindiMeta = const VerificationMeta(
    'silindi',
  );
  @override
  late final GeneratedColumn<bool> silindi = GeneratedColumn<bool>(
    'silindi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("silindi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _kirliMeta = const VerificationMeta('kirli');
  @override
  late final GeneratedColumn<bool> kirli = GeneratedColumn<bool>(
    'kirli',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("kirli" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _defterMeta = const VerificationMeta('defter');
  @override
  late final GeneratedColumn<String> defter = GeneratedColumn<String>(
    'defter',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ustIdMeta = const VerificationMeta('ustId');
  @override
  late final GeneratedColumn<String> ustId = GeneratedColumn<String>(
    'ust_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _adMeta = const VerificationMeta('ad');
  @override
  late final GeneratedColumn<String> ad = GeneratedColumn<String>(
    'ad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _olusturulduMeta = const VerificationMeta(
    'olusturuldu',
  );
  @override
  late final GeneratedColumn<DateTime> olusturuldu = GeneratedColumn<DateTime>(
    'olusturuldu',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guncellendi,
    silindi,
    kirli,
    defter,
    ustId,
    ad,
    olusturuldu,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'klasorler';
  @override
  VerificationContext validateIntegrity(
    Insertable<Klasor> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('guncellendi')) {
      context.handle(
        _guncellendiMeta,
        guncellendi.isAcceptableOrUnknown(
          data['guncellendi']!,
          _guncellendiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_guncellendiMeta);
    }
    if (data.containsKey('silindi')) {
      context.handle(
        _silindiMeta,
        silindi.isAcceptableOrUnknown(data['silindi']!, _silindiMeta),
      );
    }
    if (data.containsKey('kirli')) {
      context.handle(
        _kirliMeta,
        kirli.isAcceptableOrUnknown(data['kirli']!, _kirliMeta),
      );
    }
    if (data.containsKey('defter')) {
      context.handle(
        _defterMeta,
        defter.isAcceptableOrUnknown(data['defter']!, _defterMeta),
      );
    } else if (isInserting) {
      context.missing(_defterMeta);
    }
    if (data.containsKey('ust_id')) {
      context.handle(
        _ustIdMeta,
        ustId.isAcceptableOrUnknown(data['ust_id']!, _ustIdMeta),
      );
    }
    if (data.containsKey('ad')) {
      context.handle(_adMeta, ad.isAcceptableOrUnknown(data['ad']!, _adMeta));
    } else if (isInserting) {
      context.missing(_adMeta);
    }
    if (data.containsKey('olusturuldu')) {
      context.handle(
        _olusturulduMeta,
        olusturuldu.isAcceptableOrUnknown(
          data['olusturuldu']!,
          _olusturulduMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_olusturulduMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Klasor map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Klasor(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      guncellendi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}guncellendi'],
      )!,
      silindi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}silindi'],
      )!,
      kirli: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}kirli'],
      )!,
      defter: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}defter'],
      )!,
      ustId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ust_id'],
      ),
      ad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ad'],
      )!,
      olusturuldu: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}olusturuldu'],
      )!,
    );
  }

  @override
  $KlasorlerTable createAlias(String alias) {
    return $KlasorlerTable(attachedDatabase, alias);
  }
}

class Klasor extends DataClass implements Insertable<Klasor> {
  final String id;
  final DateTime guncellendi;
  final bool silindi;
  final bool kirli;

  /// Hangi defterde: yanlislar / iyi_sorular / notlar / onemli
  final String defter;

  /// Üst klasör (boşsa defterin ana sayfasında).
  final String? ustId;
  final String ad;
  final DateTime olusturuldu;
  const Klasor({
    required this.id,
    required this.guncellendi,
    required this.silindi,
    required this.kirli,
    required this.defter,
    this.ustId,
    required this.ad,
    required this.olusturuldu,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['guncellendi'] = Variable<DateTime>(guncellendi);
    map['silindi'] = Variable<bool>(silindi);
    map['kirli'] = Variable<bool>(kirli);
    map['defter'] = Variable<String>(defter);
    if (!nullToAbsent || ustId != null) {
      map['ust_id'] = Variable<String>(ustId);
    }
    map['ad'] = Variable<String>(ad);
    map['olusturuldu'] = Variable<DateTime>(olusturuldu);
    return map;
  }

  KlasorlerCompanion toCompanion(bool nullToAbsent) {
    return KlasorlerCompanion(
      id: Value(id),
      guncellendi: Value(guncellendi),
      silindi: Value(silindi),
      kirli: Value(kirli),
      defter: Value(defter),
      ustId: ustId == null && nullToAbsent
          ? const Value.absent()
          : Value(ustId),
      ad: Value(ad),
      olusturuldu: Value(olusturuldu),
    );
  }

  factory Klasor.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Klasor(
      id: serializer.fromJson<String>(json['id']),
      guncellendi: serializer.fromJson<DateTime>(json['guncellendi']),
      silindi: serializer.fromJson<bool>(json['silindi']),
      kirli: serializer.fromJson<bool>(json['kirli']),
      defter: serializer.fromJson<String>(json['defter']),
      ustId: serializer.fromJson<String?>(json['ustId']),
      ad: serializer.fromJson<String>(json['ad']),
      olusturuldu: serializer.fromJson<DateTime>(json['olusturuldu']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'guncellendi': serializer.toJson<DateTime>(guncellendi),
      'silindi': serializer.toJson<bool>(silindi),
      'kirli': serializer.toJson<bool>(kirli),
      'defter': serializer.toJson<String>(defter),
      'ustId': serializer.toJson<String?>(ustId),
      'ad': serializer.toJson<String>(ad),
      'olusturuldu': serializer.toJson<DateTime>(olusturuldu),
    };
  }

  Klasor copyWith({
    String? id,
    DateTime? guncellendi,
    bool? silindi,
    bool? kirli,
    String? defter,
    Value<String?> ustId = const Value.absent(),
    String? ad,
    DateTime? olusturuldu,
  }) => Klasor(
    id: id ?? this.id,
    guncellendi: guncellendi ?? this.guncellendi,
    silindi: silindi ?? this.silindi,
    kirli: kirli ?? this.kirli,
    defter: defter ?? this.defter,
    ustId: ustId.present ? ustId.value : this.ustId,
    ad: ad ?? this.ad,
    olusturuldu: olusturuldu ?? this.olusturuldu,
  );
  Klasor copyWithCompanion(KlasorlerCompanion data) {
    return Klasor(
      id: data.id.present ? data.id.value : this.id,
      guncellendi: data.guncellendi.present
          ? data.guncellendi.value
          : this.guncellendi,
      silindi: data.silindi.present ? data.silindi.value : this.silindi,
      kirli: data.kirli.present ? data.kirli.value : this.kirli,
      defter: data.defter.present ? data.defter.value : this.defter,
      ustId: data.ustId.present ? data.ustId.value : this.ustId,
      ad: data.ad.present ? data.ad.value : this.ad,
      olusturuldu: data.olusturuldu.present
          ? data.olusturuldu.value
          : this.olusturuldu,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Klasor(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('defter: $defter, ')
          ..write('ustId: $ustId, ')
          ..write('ad: $ad, ')
          ..write('olusturuldu: $olusturuldu')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    guncellendi,
    silindi,
    kirli,
    defter,
    ustId,
    ad,
    olusturuldu,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Klasor &&
          other.id == this.id &&
          other.guncellendi == this.guncellendi &&
          other.silindi == this.silindi &&
          other.kirli == this.kirli &&
          other.defter == this.defter &&
          other.ustId == this.ustId &&
          other.ad == this.ad &&
          other.olusturuldu == this.olusturuldu);
}

class KlasorlerCompanion extends UpdateCompanion<Klasor> {
  final Value<String> id;
  final Value<DateTime> guncellendi;
  final Value<bool> silindi;
  final Value<bool> kirli;
  final Value<String> defter;
  final Value<String?> ustId;
  final Value<String> ad;
  final Value<DateTime> olusturuldu;
  final Value<int> rowid;
  const KlasorlerCompanion({
    this.id = const Value.absent(),
    this.guncellendi = const Value.absent(),
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    this.defter = const Value.absent(),
    this.ustId = const Value.absent(),
    this.ad = const Value.absent(),
    this.olusturuldu = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KlasorlerCompanion.insert({
    required String id,
    required DateTime guncellendi,
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    required String defter,
    this.ustId = const Value.absent(),
    required String ad,
    required DateTime olusturuldu,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       guncellendi = Value(guncellendi),
       defter = Value(defter),
       ad = Value(ad),
       olusturuldu = Value(olusturuldu);
  static Insertable<Klasor> custom({
    Expression<String>? id,
    Expression<DateTime>? guncellendi,
    Expression<bool>? silindi,
    Expression<bool>? kirli,
    Expression<String>? defter,
    Expression<String>? ustId,
    Expression<String>? ad,
    Expression<DateTime>? olusturuldu,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guncellendi != null) 'guncellendi': guncellendi,
      if (silindi != null) 'silindi': silindi,
      if (kirli != null) 'kirli': kirli,
      if (defter != null) 'defter': defter,
      if (ustId != null) 'ust_id': ustId,
      if (ad != null) 'ad': ad,
      if (olusturuldu != null) 'olusturuldu': olusturuldu,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KlasorlerCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? guncellendi,
    Value<bool>? silindi,
    Value<bool>? kirli,
    Value<String>? defter,
    Value<String?>? ustId,
    Value<String>? ad,
    Value<DateTime>? olusturuldu,
    Value<int>? rowid,
  }) {
    return KlasorlerCompanion(
      id: id ?? this.id,
      guncellendi: guncellendi ?? this.guncellendi,
      silindi: silindi ?? this.silindi,
      kirli: kirli ?? this.kirli,
      defter: defter ?? this.defter,
      ustId: ustId ?? this.ustId,
      ad: ad ?? this.ad,
      olusturuldu: olusturuldu ?? this.olusturuldu,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (guncellendi.present) {
      map['guncellendi'] = Variable<DateTime>(guncellendi.value);
    }
    if (silindi.present) {
      map['silindi'] = Variable<bool>(silindi.value);
    }
    if (kirli.present) {
      map['kirli'] = Variable<bool>(kirli.value);
    }
    if (defter.present) {
      map['defter'] = Variable<String>(defter.value);
    }
    if (ustId.present) {
      map['ust_id'] = Variable<String>(ustId.value);
    }
    if (ad.present) {
      map['ad'] = Variable<String>(ad.value);
    }
    if (olusturuldu.present) {
      map['olusturuldu'] = Variable<DateTime>(olusturuldu.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KlasorlerCompanion(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('defter: $defter, ')
          ..write('ustId: $ustId, ')
          ..write('ad: $ad, ')
          ..write('olusturuldu: $olusturuldu, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FotograflarTable extends Fotograflar
    with TableInfo<$FotograflarTable, Fotograf> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FotograflarTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guncellendiMeta = const VerificationMeta(
    'guncellendi',
  );
  @override
  late final GeneratedColumn<DateTime> guncellendi = GeneratedColumn<DateTime>(
    'guncellendi',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _silindiMeta = const VerificationMeta(
    'silindi',
  );
  @override
  late final GeneratedColumn<bool> silindi = GeneratedColumn<bool>(
    'silindi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("silindi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _kirliMeta = const VerificationMeta('kirli');
  @override
  late final GeneratedColumn<bool> kirli = GeneratedColumn<bool>(
    'kirli',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("kirli" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _veriMeta = const VerificationMeta('veri');
  @override
  late final GeneratedColumn<Uint8List> veri = GeneratedColumn<Uint8List>(
    'veri',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, guncellendi, silindi, kirli, veri];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fotograflar';
  @override
  VerificationContext validateIntegrity(
    Insertable<Fotograf> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('guncellendi')) {
      context.handle(
        _guncellendiMeta,
        guncellendi.isAcceptableOrUnknown(
          data['guncellendi']!,
          _guncellendiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_guncellendiMeta);
    }
    if (data.containsKey('silindi')) {
      context.handle(
        _silindiMeta,
        silindi.isAcceptableOrUnknown(data['silindi']!, _silindiMeta),
      );
    }
    if (data.containsKey('kirli')) {
      context.handle(
        _kirliMeta,
        kirli.isAcceptableOrUnknown(data['kirli']!, _kirliMeta),
      );
    }
    if (data.containsKey('veri')) {
      context.handle(
        _veriMeta,
        veri.isAcceptableOrUnknown(data['veri']!, _veriMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Fotograf map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Fotograf(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      guncellendi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}guncellendi'],
      )!,
      silindi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}silindi'],
      )!,
      kirli: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}kirli'],
      )!,
      veri: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}veri'],
      ),
    );
  }

  @override
  $FotograflarTable createAlias(String alias) {
    return $FotograflarTable(attachedDatabase, alias);
  }
}

class Fotograf extends DataClass implements Insertable<Fotograf> {
  final String id;
  final DateTime guncellendi;
  final bool silindi;
  final bool kirli;
  final Uint8List? veri;
  const Fotograf({
    required this.id,
    required this.guncellendi,
    required this.silindi,
    required this.kirli,
    this.veri,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['guncellendi'] = Variable<DateTime>(guncellendi);
    map['silindi'] = Variable<bool>(silindi);
    map['kirli'] = Variable<bool>(kirli);
    if (!nullToAbsent || veri != null) {
      map['veri'] = Variable<Uint8List>(veri);
    }
    return map;
  }

  FotograflarCompanion toCompanion(bool nullToAbsent) {
    return FotograflarCompanion(
      id: Value(id),
      guncellendi: Value(guncellendi),
      silindi: Value(silindi),
      kirli: Value(kirli),
      veri: veri == null && nullToAbsent ? const Value.absent() : Value(veri),
    );
  }

  factory Fotograf.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Fotograf(
      id: serializer.fromJson<String>(json['id']),
      guncellendi: serializer.fromJson<DateTime>(json['guncellendi']),
      silindi: serializer.fromJson<bool>(json['silindi']),
      kirli: serializer.fromJson<bool>(json['kirli']),
      veri: serializer.fromJson<Uint8List?>(json['veri']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'guncellendi': serializer.toJson<DateTime>(guncellendi),
      'silindi': serializer.toJson<bool>(silindi),
      'kirli': serializer.toJson<bool>(kirli),
      'veri': serializer.toJson<Uint8List?>(veri),
    };
  }

  Fotograf copyWith({
    String? id,
    DateTime? guncellendi,
    bool? silindi,
    bool? kirli,
    Value<Uint8List?> veri = const Value.absent(),
  }) => Fotograf(
    id: id ?? this.id,
    guncellendi: guncellendi ?? this.guncellendi,
    silindi: silindi ?? this.silindi,
    kirli: kirli ?? this.kirli,
    veri: veri.present ? veri.value : this.veri,
  );
  Fotograf copyWithCompanion(FotograflarCompanion data) {
    return Fotograf(
      id: data.id.present ? data.id.value : this.id,
      guncellendi: data.guncellendi.present
          ? data.guncellendi.value
          : this.guncellendi,
      silindi: data.silindi.present ? data.silindi.value : this.silindi,
      kirli: data.kirli.present ? data.kirli.value : this.kirli,
      veri: data.veri.present ? data.veri.value : this.veri,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Fotograf(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('veri: $veri')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    guncellendi,
    silindi,
    kirli,
    $driftBlobEquality.hash(veri),
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Fotograf &&
          other.id == this.id &&
          other.guncellendi == this.guncellendi &&
          other.silindi == this.silindi &&
          other.kirli == this.kirli &&
          $driftBlobEquality.equals(other.veri, this.veri));
}

class FotograflarCompanion extends UpdateCompanion<Fotograf> {
  final Value<String> id;
  final Value<DateTime> guncellendi;
  final Value<bool> silindi;
  final Value<bool> kirli;
  final Value<Uint8List?> veri;
  final Value<int> rowid;
  const FotograflarCompanion({
    this.id = const Value.absent(),
    this.guncellendi = const Value.absent(),
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    this.veri = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FotograflarCompanion.insert({
    required String id,
    required DateTime guncellendi,
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    this.veri = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       guncellendi = Value(guncellendi);
  static Insertable<Fotograf> custom({
    Expression<String>? id,
    Expression<DateTime>? guncellendi,
    Expression<bool>? silindi,
    Expression<bool>? kirli,
    Expression<Uint8List>? veri,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guncellendi != null) 'guncellendi': guncellendi,
      if (silindi != null) 'silindi': silindi,
      if (kirli != null) 'kirli': kirli,
      if (veri != null) 'veri': veri,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FotograflarCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? guncellendi,
    Value<bool>? silindi,
    Value<bool>? kirli,
    Value<Uint8List?>? veri,
    Value<int>? rowid,
  }) {
    return FotograflarCompanion(
      id: id ?? this.id,
      guncellendi: guncellendi ?? this.guncellendi,
      silindi: silindi ?? this.silindi,
      kirli: kirli ?? this.kirli,
      veri: veri ?? this.veri,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (guncellendi.present) {
      map['guncellendi'] = Variable<DateTime>(guncellendi.value);
    }
    if (silindi.present) {
      map['silindi'] = Variable<bool>(silindi.value);
    }
    if (kirli.present) {
      map['kirli'] = Variable<bool>(kirli.value);
    }
    if (veri.present) {
      map['veri'] = Variable<Uint8List>(veri.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FotograflarCompanion(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('veri: $veri, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KaynaklarTable extends Kaynaklar
    with TableInfo<$KaynaklarTable, Kaynak> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KaynaklarTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guncellendiMeta = const VerificationMeta(
    'guncellendi',
  );
  @override
  late final GeneratedColumn<DateTime> guncellendi = GeneratedColumn<DateTime>(
    'guncellendi',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _silindiMeta = const VerificationMeta(
    'silindi',
  );
  @override
  late final GeneratedColumn<bool> silindi = GeneratedColumn<bool>(
    'silindi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("silindi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _kirliMeta = const VerificationMeta('kirli');
  @override
  late final GeneratedColumn<bool> kirli = GeneratedColumn<bool>(
    'kirli',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("kirli" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _adMeta = const VerificationMeta('ad');
  @override
  late final GeneratedColumn<String> ad = GeneratedColumn<String>(
    'ad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dersMeta = const VerificationMeta('ders');
  @override
  late final GeneratedColumn<String> ders = GeneratedColumn<String>(
    'ders',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _birimMeta = const VerificationMeta('birim');
  @override
  late final GeneratedColumn<String> birim = GeneratedColumn<String>(
    'birim',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toplamMeta = const VerificationMeta('toplam');
  @override
  late final GeneratedColumn<int> toplam = GeneratedColumn<int>(
    'toplam',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bitenMeta = const VerificationMeta('biten');
  @override
  late final GeneratedColumn<int> biten = GeneratedColumn<int>(
    'biten',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guncellendi,
    silindi,
    kirli,
    ad,
    ders,
    birim,
    toplam,
    biten,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kaynaklar';
  @override
  VerificationContext validateIntegrity(
    Insertable<Kaynak> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('guncellendi')) {
      context.handle(
        _guncellendiMeta,
        guncellendi.isAcceptableOrUnknown(
          data['guncellendi']!,
          _guncellendiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_guncellendiMeta);
    }
    if (data.containsKey('silindi')) {
      context.handle(
        _silindiMeta,
        silindi.isAcceptableOrUnknown(data['silindi']!, _silindiMeta),
      );
    }
    if (data.containsKey('kirli')) {
      context.handle(
        _kirliMeta,
        kirli.isAcceptableOrUnknown(data['kirli']!, _kirliMeta),
      );
    }
    if (data.containsKey('ad')) {
      context.handle(_adMeta, ad.isAcceptableOrUnknown(data['ad']!, _adMeta));
    } else if (isInserting) {
      context.missing(_adMeta);
    }
    if (data.containsKey('ders')) {
      context.handle(
        _dersMeta,
        ders.isAcceptableOrUnknown(data['ders']!, _dersMeta),
      );
    } else if (isInserting) {
      context.missing(_dersMeta);
    }
    if (data.containsKey('birim')) {
      context.handle(
        _birimMeta,
        birim.isAcceptableOrUnknown(data['birim']!, _birimMeta),
      );
    } else if (isInserting) {
      context.missing(_birimMeta);
    }
    if (data.containsKey('toplam')) {
      context.handle(
        _toplamMeta,
        toplam.isAcceptableOrUnknown(data['toplam']!, _toplamMeta),
      );
    }
    if (data.containsKey('biten')) {
      context.handle(
        _bitenMeta,
        biten.isAcceptableOrUnknown(data['biten']!, _bitenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Kaynak map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Kaynak(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      guncellendi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}guncellendi'],
      )!,
      silindi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}silindi'],
      )!,
      kirli: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}kirli'],
      )!,
      ad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ad'],
      )!,
      ders: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ders'],
      )!,
      birim: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}birim'],
      )!,
      toplam: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}toplam'],
      )!,
      biten: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}biten'],
      )!,
    );
  }

  @override
  $KaynaklarTable createAlias(String alias) {
    return $KaynaklarTable(attachedDatabase, alias);
  }
}

class Kaynak extends DataClass implements Insertable<Kaynak> {
  final String id;
  final DateTime guncellendi;
  final bool silindi;
  final bool kirli;
  final String ad;
  final String ders;
  final String birim;
  final int toplam;
  final int biten;
  const Kaynak({
    required this.id,
    required this.guncellendi,
    required this.silindi,
    required this.kirli,
    required this.ad,
    required this.ders,
    required this.birim,
    required this.toplam,
    required this.biten,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['guncellendi'] = Variable<DateTime>(guncellendi);
    map['silindi'] = Variable<bool>(silindi);
    map['kirli'] = Variable<bool>(kirli);
    map['ad'] = Variable<String>(ad);
    map['ders'] = Variable<String>(ders);
    map['birim'] = Variable<String>(birim);
    map['toplam'] = Variable<int>(toplam);
    map['biten'] = Variable<int>(biten);
    return map;
  }

  KaynaklarCompanion toCompanion(bool nullToAbsent) {
    return KaynaklarCompanion(
      id: Value(id),
      guncellendi: Value(guncellendi),
      silindi: Value(silindi),
      kirli: Value(kirli),
      ad: Value(ad),
      ders: Value(ders),
      birim: Value(birim),
      toplam: Value(toplam),
      biten: Value(biten),
    );
  }

  factory Kaynak.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Kaynak(
      id: serializer.fromJson<String>(json['id']),
      guncellendi: serializer.fromJson<DateTime>(json['guncellendi']),
      silindi: serializer.fromJson<bool>(json['silindi']),
      kirli: serializer.fromJson<bool>(json['kirli']),
      ad: serializer.fromJson<String>(json['ad']),
      ders: serializer.fromJson<String>(json['ders']),
      birim: serializer.fromJson<String>(json['birim']),
      toplam: serializer.fromJson<int>(json['toplam']),
      biten: serializer.fromJson<int>(json['biten']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'guncellendi': serializer.toJson<DateTime>(guncellendi),
      'silindi': serializer.toJson<bool>(silindi),
      'kirli': serializer.toJson<bool>(kirli),
      'ad': serializer.toJson<String>(ad),
      'ders': serializer.toJson<String>(ders),
      'birim': serializer.toJson<String>(birim),
      'toplam': serializer.toJson<int>(toplam),
      'biten': serializer.toJson<int>(biten),
    };
  }

  Kaynak copyWith({
    String? id,
    DateTime? guncellendi,
    bool? silindi,
    bool? kirli,
    String? ad,
    String? ders,
    String? birim,
    int? toplam,
    int? biten,
  }) => Kaynak(
    id: id ?? this.id,
    guncellendi: guncellendi ?? this.guncellendi,
    silindi: silindi ?? this.silindi,
    kirli: kirli ?? this.kirli,
    ad: ad ?? this.ad,
    ders: ders ?? this.ders,
    birim: birim ?? this.birim,
    toplam: toplam ?? this.toplam,
    biten: biten ?? this.biten,
  );
  Kaynak copyWithCompanion(KaynaklarCompanion data) {
    return Kaynak(
      id: data.id.present ? data.id.value : this.id,
      guncellendi: data.guncellendi.present
          ? data.guncellendi.value
          : this.guncellendi,
      silindi: data.silindi.present ? data.silindi.value : this.silindi,
      kirli: data.kirli.present ? data.kirli.value : this.kirli,
      ad: data.ad.present ? data.ad.value : this.ad,
      ders: data.ders.present ? data.ders.value : this.ders,
      birim: data.birim.present ? data.birim.value : this.birim,
      toplam: data.toplam.present ? data.toplam.value : this.toplam,
      biten: data.biten.present ? data.biten.value : this.biten,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Kaynak(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('ad: $ad, ')
          ..write('ders: $ders, ')
          ..write('birim: $birim, ')
          ..write('toplam: $toplam, ')
          ..write('biten: $biten')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    guncellendi,
    silindi,
    kirli,
    ad,
    ders,
    birim,
    toplam,
    biten,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Kaynak &&
          other.id == this.id &&
          other.guncellendi == this.guncellendi &&
          other.silindi == this.silindi &&
          other.kirli == this.kirli &&
          other.ad == this.ad &&
          other.ders == this.ders &&
          other.birim == this.birim &&
          other.toplam == this.toplam &&
          other.biten == this.biten);
}

class KaynaklarCompanion extends UpdateCompanion<Kaynak> {
  final Value<String> id;
  final Value<DateTime> guncellendi;
  final Value<bool> silindi;
  final Value<bool> kirli;
  final Value<String> ad;
  final Value<String> ders;
  final Value<String> birim;
  final Value<int> toplam;
  final Value<int> biten;
  final Value<int> rowid;
  const KaynaklarCompanion({
    this.id = const Value.absent(),
    this.guncellendi = const Value.absent(),
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    this.ad = const Value.absent(),
    this.ders = const Value.absent(),
    this.birim = const Value.absent(),
    this.toplam = const Value.absent(),
    this.biten = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KaynaklarCompanion.insert({
    required String id,
    required DateTime guncellendi,
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    required String ad,
    required String ders,
    required String birim,
    this.toplam = const Value.absent(),
    this.biten = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       guncellendi = Value(guncellendi),
       ad = Value(ad),
       ders = Value(ders),
       birim = Value(birim);
  static Insertable<Kaynak> custom({
    Expression<String>? id,
    Expression<DateTime>? guncellendi,
    Expression<bool>? silindi,
    Expression<bool>? kirli,
    Expression<String>? ad,
    Expression<String>? ders,
    Expression<String>? birim,
    Expression<int>? toplam,
    Expression<int>? biten,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guncellendi != null) 'guncellendi': guncellendi,
      if (silindi != null) 'silindi': silindi,
      if (kirli != null) 'kirli': kirli,
      if (ad != null) 'ad': ad,
      if (ders != null) 'ders': ders,
      if (birim != null) 'birim': birim,
      if (toplam != null) 'toplam': toplam,
      if (biten != null) 'biten': biten,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KaynaklarCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? guncellendi,
    Value<bool>? silindi,
    Value<bool>? kirli,
    Value<String>? ad,
    Value<String>? ders,
    Value<String>? birim,
    Value<int>? toplam,
    Value<int>? biten,
    Value<int>? rowid,
  }) {
    return KaynaklarCompanion(
      id: id ?? this.id,
      guncellendi: guncellendi ?? this.guncellendi,
      silindi: silindi ?? this.silindi,
      kirli: kirli ?? this.kirli,
      ad: ad ?? this.ad,
      ders: ders ?? this.ders,
      birim: birim ?? this.birim,
      toplam: toplam ?? this.toplam,
      biten: biten ?? this.biten,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (guncellendi.present) {
      map['guncellendi'] = Variable<DateTime>(guncellendi.value);
    }
    if (silindi.present) {
      map['silindi'] = Variable<bool>(silindi.value);
    }
    if (kirli.present) {
      map['kirli'] = Variable<bool>(kirli.value);
    }
    if (ad.present) {
      map['ad'] = Variable<String>(ad.value);
    }
    if (ders.present) {
      map['ders'] = Variable<String>(ders.value);
    }
    if (birim.present) {
      map['birim'] = Variable<String>(birim.value);
    }
    if (toplam.present) {
      map['toplam'] = Variable<int>(toplam.value);
    }
    if (biten.present) {
      map['biten'] = Variable<int>(biten.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KaynaklarCompanion(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('ad: $ad, ')
          ..write('ders: $ders, ')
          ..write('birim: $birim, ')
          ..write('toplam: $toplam, ')
          ..write('biten: $biten, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DenemelerTable extends Denemeler
    with TableInfo<$DenemelerTable, Deneme> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DenemelerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guncellendiMeta = const VerificationMeta(
    'guncellendi',
  );
  @override
  late final GeneratedColumn<DateTime> guncellendi = GeneratedColumn<DateTime>(
    'guncellendi',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _silindiMeta = const VerificationMeta(
    'silindi',
  );
  @override
  late final GeneratedColumn<bool> silindi = GeneratedColumn<bool>(
    'silindi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("silindi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _kirliMeta = const VerificationMeta('kirli');
  @override
  late final GeneratedColumn<bool> kirli = GeneratedColumn<bool>(
    'kirli',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("kirli" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _turMeta = const VerificationMeta('tur');
  @override
  late final GeneratedColumn<String> tur = GeneratedColumn<String>(
    'tur',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _alanMeta = const VerificationMeta('alan');
  @override
  late final GeneratedColumn<String> alan = GeneratedColumn<String>(
    'alan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gunMeta = const VerificationMeta('gun');
  @override
  late final GeneratedColumn<String> gun = GeneratedColumn<String>(
    'gun',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _adMeta = const VerificationMeta('ad');
  @override
  late final GeneratedColumn<String> ad = GeneratedColumn<String>(
    'ad',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dersMeta = const VerificationMeta('ders');
  @override
  late final GeneratedColumn<String> ders = GeneratedColumn<String>(
    'ders',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sonuclarMeta = const VerificationMeta(
    'sonuclar',
  );
  @override
  late final GeneratedColumn<String> sonuclar = GeneratedColumn<String>(
    'sonuclar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _cozumSirasiMeta = const VerificationMeta(
    'cozumSirasi',
  );
  @override
  late final GeneratedColumn<String> cozumSirasi = GeneratedColumn<String>(
    'cozum_sirasi',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _surelerMeta = const VerificationMeta(
    'sureler',
  );
  @override
  late final GeneratedColumn<String> sureler = GeneratedColumn<String>(
    'sureler',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _toplamSureDkMeta = const VerificationMeta(
    'toplamSureDk',
  );
  @override
  late final GeneratedColumn<int> toplamSureDk = GeneratedColumn<int>(
    'toplam_sure_dk',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stratejiMeta = const VerificationMeta(
    'strateji',
  );
  @override
  late final GeneratedColumn<String> strateji = GeneratedColumn<String>(
    'strateji',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notMetniMeta = const VerificationMeta(
    'notMetni',
  );
  @override
  late final GeneratedColumn<String> notMetni = GeneratedColumn<String>(
    'not_metni',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guncellendi,
    silindi,
    kirli,
    tur,
    alan,
    gun,
    ad,
    ders,
    sonuclar,
    cozumSirasi,
    sureler,
    toplamSureDk,
    strateji,
    notMetni,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'denemeler';
  @override
  VerificationContext validateIntegrity(
    Insertable<Deneme> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('guncellendi')) {
      context.handle(
        _guncellendiMeta,
        guncellendi.isAcceptableOrUnknown(
          data['guncellendi']!,
          _guncellendiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_guncellendiMeta);
    }
    if (data.containsKey('silindi')) {
      context.handle(
        _silindiMeta,
        silindi.isAcceptableOrUnknown(data['silindi']!, _silindiMeta),
      );
    }
    if (data.containsKey('kirli')) {
      context.handle(
        _kirliMeta,
        kirli.isAcceptableOrUnknown(data['kirli']!, _kirliMeta),
      );
    }
    if (data.containsKey('tur')) {
      context.handle(
        _turMeta,
        tur.isAcceptableOrUnknown(data['tur']!, _turMeta),
      );
    } else if (isInserting) {
      context.missing(_turMeta);
    }
    if (data.containsKey('alan')) {
      context.handle(
        _alanMeta,
        alan.isAcceptableOrUnknown(data['alan']!, _alanMeta),
      );
    } else if (isInserting) {
      context.missing(_alanMeta);
    }
    if (data.containsKey('gun')) {
      context.handle(
        _gunMeta,
        gun.isAcceptableOrUnknown(data['gun']!, _gunMeta),
      );
    } else if (isInserting) {
      context.missing(_gunMeta);
    }
    if (data.containsKey('ad')) {
      context.handle(_adMeta, ad.isAcceptableOrUnknown(data['ad']!, _adMeta));
    }
    if (data.containsKey('ders')) {
      context.handle(
        _dersMeta,
        ders.isAcceptableOrUnknown(data['ders']!, _dersMeta),
      );
    }
    if (data.containsKey('sonuclar')) {
      context.handle(
        _sonuclarMeta,
        sonuclar.isAcceptableOrUnknown(data['sonuclar']!, _sonuclarMeta),
      );
    }
    if (data.containsKey('cozum_sirasi')) {
      context.handle(
        _cozumSirasiMeta,
        cozumSirasi.isAcceptableOrUnknown(
          data['cozum_sirasi']!,
          _cozumSirasiMeta,
        ),
      );
    }
    if (data.containsKey('sureler')) {
      context.handle(
        _surelerMeta,
        sureler.isAcceptableOrUnknown(data['sureler']!, _surelerMeta),
      );
    }
    if (data.containsKey('toplam_sure_dk')) {
      context.handle(
        _toplamSureDkMeta,
        toplamSureDk.isAcceptableOrUnknown(
          data['toplam_sure_dk']!,
          _toplamSureDkMeta,
        ),
      );
    }
    if (data.containsKey('strateji')) {
      context.handle(
        _stratejiMeta,
        strateji.isAcceptableOrUnknown(data['strateji']!, _stratejiMeta),
      );
    }
    if (data.containsKey('not_metni')) {
      context.handle(
        _notMetniMeta,
        notMetni.isAcceptableOrUnknown(data['not_metni']!, _notMetniMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Deneme map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Deneme(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      guncellendi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}guncellendi'],
      )!,
      silindi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}silindi'],
      )!,
      kirli: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}kirli'],
      )!,
      tur: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tur'],
      )!,
      alan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alan'],
      )!,
      gun: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gun'],
      )!,
      ad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ad'],
      ),
      ders: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ders'],
      ),
      sonuclar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sonuclar'],
      )!,
      cozumSirasi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cozum_sirasi'],
      ),
      sureler: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sureler'],
      ),
      toplamSureDk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}toplam_sure_dk'],
      ),
      strateji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}strateji'],
      ),
      notMetni: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}not_metni'],
      ),
    );
  }

  @override
  $DenemelerTable createAlias(String alias) {
    return $DenemelerTable(attachedDatabase, alias);
  }
}

class Deneme extends DataClass implements Insertable<Deneme> {
  final String id;
  final DateTime guncellendi;
  final bool silindi;
  final bool kirli;
  final String tur;
  final String alan;
  final String gun;
  final String? ad;
  final String? ders;

  /// JSON liste: [{"ders":"Türkçe","d":30,"y":5,"b":5}]
  final String sonuclar;

  /// JSON liste: ["Türkçe","Matematik","Fen","Sosyal"]
  final String? cozumSirasi;

  /// JSON nesne: {"Türkçe": 40, "Matematik": 60}
  final String? sureler;
  final int? toplamSureDk;
  final String? strateji;

  /// Sürüm 7: denemeye kısa not (özel denemede: hangi sınav, hangi konular).
  final String? notMetni;
  const Deneme({
    required this.id,
    required this.guncellendi,
    required this.silindi,
    required this.kirli,
    required this.tur,
    required this.alan,
    required this.gun,
    this.ad,
    this.ders,
    required this.sonuclar,
    this.cozumSirasi,
    this.sureler,
    this.toplamSureDk,
    this.strateji,
    this.notMetni,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['guncellendi'] = Variable<DateTime>(guncellendi);
    map['silindi'] = Variable<bool>(silindi);
    map['kirli'] = Variable<bool>(kirli);
    map['tur'] = Variable<String>(tur);
    map['alan'] = Variable<String>(alan);
    map['gun'] = Variable<String>(gun);
    if (!nullToAbsent || ad != null) {
      map['ad'] = Variable<String>(ad);
    }
    if (!nullToAbsent || ders != null) {
      map['ders'] = Variable<String>(ders);
    }
    map['sonuclar'] = Variable<String>(sonuclar);
    if (!nullToAbsent || cozumSirasi != null) {
      map['cozum_sirasi'] = Variable<String>(cozumSirasi);
    }
    if (!nullToAbsent || sureler != null) {
      map['sureler'] = Variable<String>(sureler);
    }
    if (!nullToAbsent || toplamSureDk != null) {
      map['toplam_sure_dk'] = Variable<int>(toplamSureDk);
    }
    if (!nullToAbsent || strateji != null) {
      map['strateji'] = Variable<String>(strateji);
    }
    if (!nullToAbsent || notMetni != null) {
      map['not_metni'] = Variable<String>(notMetni);
    }
    return map;
  }

  DenemelerCompanion toCompanion(bool nullToAbsent) {
    return DenemelerCompanion(
      id: Value(id),
      guncellendi: Value(guncellendi),
      silindi: Value(silindi),
      kirli: Value(kirli),
      tur: Value(tur),
      alan: Value(alan),
      gun: Value(gun),
      ad: ad == null && nullToAbsent ? const Value.absent() : Value(ad),
      ders: ders == null && nullToAbsent ? const Value.absent() : Value(ders),
      sonuclar: Value(sonuclar),
      cozumSirasi: cozumSirasi == null && nullToAbsent
          ? const Value.absent()
          : Value(cozumSirasi),
      sureler: sureler == null && nullToAbsent
          ? const Value.absent()
          : Value(sureler),
      toplamSureDk: toplamSureDk == null && nullToAbsent
          ? const Value.absent()
          : Value(toplamSureDk),
      strateji: strateji == null && nullToAbsent
          ? const Value.absent()
          : Value(strateji),
      notMetni: notMetni == null && nullToAbsent
          ? const Value.absent()
          : Value(notMetni),
    );
  }

  factory Deneme.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Deneme(
      id: serializer.fromJson<String>(json['id']),
      guncellendi: serializer.fromJson<DateTime>(json['guncellendi']),
      silindi: serializer.fromJson<bool>(json['silindi']),
      kirli: serializer.fromJson<bool>(json['kirli']),
      tur: serializer.fromJson<String>(json['tur']),
      alan: serializer.fromJson<String>(json['alan']),
      gun: serializer.fromJson<String>(json['gun']),
      ad: serializer.fromJson<String?>(json['ad']),
      ders: serializer.fromJson<String?>(json['ders']),
      sonuclar: serializer.fromJson<String>(json['sonuclar']),
      cozumSirasi: serializer.fromJson<String?>(json['cozumSirasi']),
      sureler: serializer.fromJson<String?>(json['sureler']),
      toplamSureDk: serializer.fromJson<int?>(json['toplamSureDk']),
      strateji: serializer.fromJson<String?>(json['strateji']),
      notMetni: serializer.fromJson<String?>(json['notMetni']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'guncellendi': serializer.toJson<DateTime>(guncellendi),
      'silindi': serializer.toJson<bool>(silindi),
      'kirli': serializer.toJson<bool>(kirli),
      'tur': serializer.toJson<String>(tur),
      'alan': serializer.toJson<String>(alan),
      'gun': serializer.toJson<String>(gun),
      'ad': serializer.toJson<String?>(ad),
      'ders': serializer.toJson<String?>(ders),
      'sonuclar': serializer.toJson<String>(sonuclar),
      'cozumSirasi': serializer.toJson<String?>(cozumSirasi),
      'sureler': serializer.toJson<String?>(sureler),
      'toplamSureDk': serializer.toJson<int?>(toplamSureDk),
      'strateji': serializer.toJson<String?>(strateji),
      'notMetni': serializer.toJson<String?>(notMetni),
    };
  }

  Deneme copyWith({
    String? id,
    DateTime? guncellendi,
    bool? silindi,
    bool? kirli,
    String? tur,
    String? alan,
    String? gun,
    Value<String?> ad = const Value.absent(),
    Value<String?> ders = const Value.absent(),
    String? sonuclar,
    Value<String?> cozumSirasi = const Value.absent(),
    Value<String?> sureler = const Value.absent(),
    Value<int?> toplamSureDk = const Value.absent(),
    Value<String?> strateji = const Value.absent(),
    Value<String?> notMetni = const Value.absent(),
  }) => Deneme(
    id: id ?? this.id,
    guncellendi: guncellendi ?? this.guncellendi,
    silindi: silindi ?? this.silindi,
    kirli: kirli ?? this.kirli,
    tur: tur ?? this.tur,
    alan: alan ?? this.alan,
    gun: gun ?? this.gun,
    ad: ad.present ? ad.value : this.ad,
    ders: ders.present ? ders.value : this.ders,
    sonuclar: sonuclar ?? this.sonuclar,
    cozumSirasi: cozumSirasi.present ? cozumSirasi.value : this.cozumSirasi,
    sureler: sureler.present ? sureler.value : this.sureler,
    toplamSureDk: toplamSureDk.present ? toplamSureDk.value : this.toplamSureDk,
    strateji: strateji.present ? strateji.value : this.strateji,
    notMetni: notMetni.present ? notMetni.value : this.notMetni,
  );
  Deneme copyWithCompanion(DenemelerCompanion data) {
    return Deneme(
      id: data.id.present ? data.id.value : this.id,
      guncellendi: data.guncellendi.present
          ? data.guncellendi.value
          : this.guncellendi,
      silindi: data.silindi.present ? data.silindi.value : this.silindi,
      kirli: data.kirli.present ? data.kirli.value : this.kirli,
      tur: data.tur.present ? data.tur.value : this.tur,
      alan: data.alan.present ? data.alan.value : this.alan,
      gun: data.gun.present ? data.gun.value : this.gun,
      ad: data.ad.present ? data.ad.value : this.ad,
      ders: data.ders.present ? data.ders.value : this.ders,
      sonuclar: data.sonuclar.present ? data.sonuclar.value : this.sonuclar,
      cozumSirasi: data.cozumSirasi.present
          ? data.cozumSirasi.value
          : this.cozumSirasi,
      sureler: data.sureler.present ? data.sureler.value : this.sureler,
      toplamSureDk: data.toplamSureDk.present
          ? data.toplamSureDk.value
          : this.toplamSureDk,
      strateji: data.strateji.present ? data.strateji.value : this.strateji,
      notMetni: data.notMetni.present ? data.notMetni.value : this.notMetni,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Deneme(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('tur: $tur, ')
          ..write('alan: $alan, ')
          ..write('gun: $gun, ')
          ..write('ad: $ad, ')
          ..write('ders: $ders, ')
          ..write('sonuclar: $sonuclar, ')
          ..write('cozumSirasi: $cozumSirasi, ')
          ..write('sureler: $sureler, ')
          ..write('toplamSureDk: $toplamSureDk, ')
          ..write('strateji: $strateji, ')
          ..write('notMetni: $notMetni')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    guncellendi,
    silindi,
    kirli,
    tur,
    alan,
    gun,
    ad,
    ders,
    sonuclar,
    cozumSirasi,
    sureler,
    toplamSureDk,
    strateji,
    notMetni,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Deneme &&
          other.id == this.id &&
          other.guncellendi == this.guncellendi &&
          other.silindi == this.silindi &&
          other.kirli == this.kirli &&
          other.tur == this.tur &&
          other.alan == this.alan &&
          other.gun == this.gun &&
          other.ad == this.ad &&
          other.ders == this.ders &&
          other.sonuclar == this.sonuclar &&
          other.cozumSirasi == this.cozumSirasi &&
          other.sureler == this.sureler &&
          other.toplamSureDk == this.toplamSureDk &&
          other.strateji == this.strateji &&
          other.notMetni == this.notMetni);
}

class DenemelerCompanion extends UpdateCompanion<Deneme> {
  final Value<String> id;
  final Value<DateTime> guncellendi;
  final Value<bool> silindi;
  final Value<bool> kirli;
  final Value<String> tur;
  final Value<String> alan;
  final Value<String> gun;
  final Value<String?> ad;
  final Value<String?> ders;
  final Value<String> sonuclar;
  final Value<String?> cozumSirasi;
  final Value<String?> sureler;
  final Value<int?> toplamSureDk;
  final Value<String?> strateji;
  final Value<String?> notMetni;
  final Value<int> rowid;
  const DenemelerCompanion({
    this.id = const Value.absent(),
    this.guncellendi = const Value.absent(),
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    this.tur = const Value.absent(),
    this.alan = const Value.absent(),
    this.gun = const Value.absent(),
    this.ad = const Value.absent(),
    this.ders = const Value.absent(),
    this.sonuclar = const Value.absent(),
    this.cozumSirasi = const Value.absent(),
    this.sureler = const Value.absent(),
    this.toplamSureDk = const Value.absent(),
    this.strateji = const Value.absent(),
    this.notMetni = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DenemelerCompanion.insert({
    required String id,
    required DateTime guncellendi,
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    required String tur,
    required String alan,
    required String gun,
    this.ad = const Value.absent(),
    this.ders = const Value.absent(),
    this.sonuclar = const Value.absent(),
    this.cozumSirasi = const Value.absent(),
    this.sureler = const Value.absent(),
    this.toplamSureDk = const Value.absent(),
    this.strateji = const Value.absent(),
    this.notMetni = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       guncellendi = Value(guncellendi),
       tur = Value(tur),
       alan = Value(alan),
       gun = Value(gun);
  static Insertable<Deneme> custom({
    Expression<String>? id,
    Expression<DateTime>? guncellendi,
    Expression<bool>? silindi,
    Expression<bool>? kirli,
    Expression<String>? tur,
    Expression<String>? alan,
    Expression<String>? gun,
    Expression<String>? ad,
    Expression<String>? ders,
    Expression<String>? sonuclar,
    Expression<String>? cozumSirasi,
    Expression<String>? sureler,
    Expression<int>? toplamSureDk,
    Expression<String>? strateji,
    Expression<String>? notMetni,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guncellendi != null) 'guncellendi': guncellendi,
      if (silindi != null) 'silindi': silindi,
      if (kirli != null) 'kirli': kirli,
      if (tur != null) 'tur': tur,
      if (alan != null) 'alan': alan,
      if (gun != null) 'gun': gun,
      if (ad != null) 'ad': ad,
      if (ders != null) 'ders': ders,
      if (sonuclar != null) 'sonuclar': sonuclar,
      if (cozumSirasi != null) 'cozum_sirasi': cozumSirasi,
      if (sureler != null) 'sureler': sureler,
      if (toplamSureDk != null) 'toplam_sure_dk': toplamSureDk,
      if (strateji != null) 'strateji': strateji,
      if (notMetni != null) 'not_metni': notMetni,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DenemelerCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? guncellendi,
    Value<bool>? silindi,
    Value<bool>? kirli,
    Value<String>? tur,
    Value<String>? alan,
    Value<String>? gun,
    Value<String?>? ad,
    Value<String?>? ders,
    Value<String>? sonuclar,
    Value<String?>? cozumSirasi,
    Value<String?>? sureler,
    Value<int?>? toplamSureDk,
    Value<String?>? strateji,
    Value<String?>? notMetni,
    Value<int>? rowid,
  }) {
    return DenemelerCompanion(
      id: id ?? this.id,
      guncellendi: guncellendi ?? this.guncellendi,
      silindi: silindi ?? this.silindi,
      kirli: kirli ?? this.kirli,
      tur: tur ?? this.tur,
      alan: alan ?? this.alan,
      gun: gun ?? this.gun,
      ad: ad ?? this.ad,
      ders: ders ?? this.ders,
      sonuclar: sonuclar ?? this.sonuclar,
      cozumSirasi: cozumSirasi ?? this.cozumSirasi,
      sureler: sureler ?? this.sureler,
      toplamSureDk: toplamSureDk ?? this.toplamSureDk,
      strateji: strateji ?? this.strateji,
      notMetni: notMetni ?? this.notMetni,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (guncellendi.present) {
      map['guncellendi'] = Variable<DateTime>(guncellendi.value);
    }
    if (silindi.present) {
      map['silindi'] = Variable<bool>(silindi.value);
    }
    if (kirli.present) {
      map['kirli'] = Variable<bool>(kirli.value);
    }
    if (tur.present) {
      map['tur'] = Variable<String>(tur.value);
    }
    if (alan.present) {
      map['alan'] = Variable<String>(alan.value);
    }
    if (gun.present) {
      map['gun'] = Variable<String>(gun.value);
    }
    if (ad.present) {
      map['ad'] = Variable<String>(ad.value);
    }
    if (ders.present) {
      map['ders'] = Variable<String>(ders.value);
    }
    if (sonuclar.present) {
      map['sonuclar'] = Variable<String>(sonuclar.value);
    }
    if (cozumSirasi.present) {
      map['cozum_sirasi'] = Variable<String>(cozumSirasi.value);
    }
    if (sureler.present) {
      map['sureler'] = Variable<String>(sureler.value);
    }
    if (toplamSureDk.present) {
      map['toplam_sure_dk'] = Variable<int>(toplamSureDk.value);
    }
    if (strateji.present) {
      map['strateji'] = Variable<String>(strateji.value);
    }
    if (notMetni.present) {
      map['not_metni'] = Variable<String>(notMetni.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DenemelerCompanion(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('tur: $tur, ')
          ..write('alan: $alan, ')
          ..write('gun: $gun, ')
          ..write('ad: $ad, ')
          ..write('ders: $ders, ')
          ..write('sonuclar: $sonuclar, ')
          ..write('cozumSirasi: $cozumSirasi, ')
          ..write('sureler: $sureler, ')
          ..write('toplamSureDk: $toplamSureDk, ')
          ..write('strateji: $strateji, ')
          ..write('notMetni: $notMetni, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KonuDurumlariTable extends KonuDurumlari
    with TableInfo<$KonuDurumlariTable, KonuDurumu> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KonuDurumlariTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guncellendiMeta = const VerificationMeta(
    'guncellendi',
  );
  @override
  late final GeneratedColumn<DateTime> guncellendi = GeneratedColumn<DateTime>(
    'guncellendi',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _silindiMeta = const VerificationMeta(
    'silindi',
  );
  @override
  late final GeneratedColumn<bool> silindi = GeneratedColumn<bool>(
    'silindi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("silindi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _kirliMeta = const VerificationMeta('kirli');
  @override
  late final GeneratedColumn<bool> kirli = GeneratedColumn<bool>(
    'kirli',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("kirli" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _durumMeta = const VerificationMeta('durum');
  @override
  late final GeneratedColumn<int> durum = GeneratedColumn<int>(
    'durum',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guncellendi,
    silindi,
    kirli,
    durum,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'konu_durumlari';
  @override
  VerificationContext validateIntegrity(
    Insertable<KonuDurumu> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('guncellendi')) {
      context.handle(
        _guncellendiMeta,
        guncellendi.isAcceptableOrUnknown(
          data['guncellendi']!,
          _guncellendiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_guncellendiMeta);
    }
    if (data.containsKey('silindi')) {
      context.handle(
        _silindiMeta,
        silindi.isAcceptableOrUnknown(data['silindi']!, _silindiMeta),
      );
    }
    if (data.containsKey('kirli')) {
      context.handle(
        _kirliMeta,
        kirli.isAcceptableOrUnknown(data['kirli']!, _kirliMeta),
      );
    }
    if (data.containsKey('durum')) {
      context.handle(
        _durumMeta,
        durum.isAcceptableOrUnknown(data['durum']!, _durumMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KonuDurumu map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KonuDurumu(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      guncellendi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}guncellendi'],
      )!,
      silindi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}silindi'],
      )!,
      kirli: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}kirli'],
      )!,
      durum: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}durum'],
      )!,
    );
  }

  @override
  $KonuDurumlariTable createAlias(String alias) {
    return $KonuDurumlariTable(attachedDatabase, alias);
  }
}

class KonuDurumu extends DataClass implements Insertable<KonuDurumu> {
  final String id;
  final DateTime guncellendi;
  final bool silindi;
  final bool kirli;
  final int durum;
  const KonuDurumu({
    required this.id,
    required this.guncellendi,
    required this.silindi,
    required this.kirli,
    required this.durum,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['guncellendi'] = Variable<DateTime>(guncellendi);
    map['silindi'] = Variable<bool>(silindi);
    map['kirli'] = Variable<bool>(kirli);
    map['durum'] = Variable<int>(durum);
    return map;
  }

  KonuDurumlariCompanion toCompanion(bool nullToAbsent) {
    return KonuDurumlariCompanion(
      id: Value(id),
      guncellendi: Value(guncellendi),
      silindi: Value(silindi),
      kirli: Value(kirli),
      durum: Value(durum),
    );
  }

  factory KonuDurumu.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KonuDurumu(
      id: serializer.fromJson<String>(json['id']),
      guncellendi: serializer.fromJson<DateTime>(json['guncellendi']),
      silindi: serializer.fromJson<bool>(json['silindi']),
      kirli: serializer.fromJson<bool>(json['kirli']),
      durum: serializer.fromJson<int>(json['durum']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'guncellendi': serializer.toJson<DateTime>(guncellendi),
      'silindi': serializer.toJson<bool>(silindi),
      'kirli': serializer.toJson<bool>(kirli),
      'durum': serializer.toJson<int>(durum),
    };
  }

  KonuDurumu copyWith({
    String? id,
    DateTime? guncellendi,
    bool? silindi,
    bool? kirli,
    int? durum,
  }) => KonuDurumu(
    id: id ?? this.id,
    guncellendi: guncellendi ?? this.guncellendi,
    silindi: silindi ?? this.silindi,
    kirli: kirli ?? this.kirli,
    durum: durum ?? this.durum,
  );
  KonuDurumu copyWithCompanion(KonuDurumlariCompanion data) {
    return KonuDurumu(
      id: data.id.present ? data.id.value : this.id,
      guncellendi: data.guncellendi.present
          ? data.guncellendi.value
          : this.guncellendi,
      silindi: data.silindi.present ? data.silindi.value : this.silindi,
      kirli: data.kirli.present ? data.kirli.value : this.kirli,
      durum: data.durum.present ? data.durum.value : this.durum,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KonuDurumu(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('durum: $durum')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, guncellendi, silindi, kirli, durum);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KonuDurumu &&
          other.id == this.id &&
          other.guncellendi == this.guncellendi &&
          other.silindi == this.silindi &&
          other.kirli == this.kirli &&
          other.durum == this.durum);
}

class KonuDurumlariCompanion extends UpdateCompanion<KonuDurumu> {
  final Value<String> id;
  final Value<DateTime> guncellendi;
  final Value<bool> silindi;
  final Value<bool> kirli;
  final Value<int> durum;
  final Value<int> rowid;
  const KonuDurumlariCompanion({
    this.id = const Value.absent(),
    this.guncellendi = const Value.absent(),
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    this.durum = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KonuDurumlariCompanion.insert({
    required String id,
    required DateTime guncellendi,
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    this.durum = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       guncellendi = Value(guncellendi);
  static Insertable<KonuDurumu> custom({
    Expression<String>? id,
    Expression<DateTime>? guncellendi,
    Expression<bool>? silindi,
    Expression<bool>? kirli,
    Expression<int>? durum,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guncellendi != null) 'guncellendi': guncellendi,
      if (silindi != null) 'silindi': silindi,
      if (kirli != null) 'kirli': kirli,
      if (durum != null) 'durum': durum,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KonuDurumlariCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? guncellendi,
    Value<bool>? silindi,
    Value<bool>? kirli,
    Value<int>? durum,
    Value<int>? rowid,
  }) {
    return KonuDurumlariCompanion(
      id: id ?? this.id,
      guncellendi: guncellendi ?? this.guncellendi,
      silindi: silindi ?? this.silindi,
      kirli: kirli ?? this.kirli,
      durum: durum ?? this.durum,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (guncellendi.present) {
      map['guncellendi'] = Variable<DateTime>(guncellendi.value);
    }
    if (silindi.present) {
      map['silindi'] = Variable<bool>(silindi.value);
    }
    if (kirli.present) {
      map['kirli'] = Variable<bool>(kirli.value);
    }
    if (durum.present) {
      map['durum'] = Variable<int>(durum.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KonuDurumlariCompanion(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('durum: $durum, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UykuKayitlariTable extends UykuKayitlari
    with TableInfo<$UykuKayitlariTable, UykuKaydi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UykuKayitlariTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guncellendiMeta = const VerificationMeta(
    'guncellendi',
  );
  @override
  late final GeneratedColumn<DateTime> guncellendi = GeneratedColumn<DateTime>(
    'guncellendi',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _silindiMeta = const VerificationMeta(
    'silindi',
  );
  @override
  late final GeneratedColumn<bool> silindi = GeneratedColumn<bool>(
    'silindi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("silindi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _kirliMeta = const VerificationMeta('kirli');
  @override
  late final GeneratedColumn<bool> kirli = GeneratedColumn<bool>(
    'kirli',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("kirli" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _yatisMeta = const VerificationMeta('yatis');
  @override
  late final GeneratedColumn<DateTime> yatis = GeneratedColumn<DateTime>(
    'yatis',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kalkisMeta = const VerificationMeta('kalkis');
  @override
  late final GeneratedColumn<DateTime> kalkis = GeneratedColumn<DateTime>(
    'kalkis',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _geceMeta = const VerificationMeta('gece');
  @override
  late final GeneratedColumn<String> gece = GeneratedColumn<String>(
    'gece',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guncellendi,
    silindi,
    kirli,
    yatis,
    kalkis,
    gece,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'uyku_kayitlari';
  @override
  VerificationContext validateIntegrity(
    Insertable<UykuKaydi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('guncellendi')) {
      context.handle(
        _guncellendiMeta,
        guncellendi.isAcceptableOrUnknown(
          data['guncellendi']!,
          _guncellendiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_guncellendiMeta);
    }
    if (data.containsKey('silindi')) {
      context.handle(
        _silindiMeta,
        silindi.isAcceptableOrUnknown(data['silindi']!, _silindiMeta),
      );
    }
    if (data.containsKey('kirli')) {
      context.handle(
        _kirliMeta,
        kirli.isAcceptableOrUnknown(data['kirli']!, _kirliMeta),
      );
    }
    if (data.containsKey('yatis')) {
      context.handle(
        _yatisMeta,
        yatis.isAcceptableOrUnknown(data['yatis']!, _yatisMeta),
      );
    } else if (isInserting) {
      context.missing(_yatisMeta);
    }
    if (data.containsKey('kalkis')) {
      context.handle(
        _kalkisMeta,
        kalkis.isAcceptableOrUnknown(data['kalkis']!, _kalkisMeta),
      );
    }
    if (data.containsKey('gece')) {
      context.handle(
        _geceMeta,
        gece.isAcceptableOrUnknown(data['gece']!, _geceMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UykuKaydi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UykuKaydi(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      guncellendi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}guncellendi'],
      )!,
      silindi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}silindi'],
      )!,
      kirli: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}kirli'],
      )!,
      yatis: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}yatis'],
      )!,
      kalkis: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}kalkis'],
      ),
      gece: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gece'],
      ),
    );
  }

  @override
  $UykuKayitlariTable createAlias(String alias) {
    return $UykuKayitlariTable(attachedDatabase, alias);
  }
}

class UykuKaydi extends DataClass implements Insertable<UykuKaydi> {
  final String id;
  final DateTime guncellendi;
  final bool silindi;
  final bool kirli;
  final DateTime yatis;
  final DateTime? kalkis;

  /// Kalkılan sabahın günü (uyku serisi bu güne yazılır).
  final String? gece;
  const UykuKaydi({
    required this.id,
    required this.guncellendi,
    required this.silindi,
    required this.kirli,
    required this.yatis,
    this.kalkis,
    this.gece,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['guncellendi'] = Variable<DateTime>(guncellendi);
    map['silindi'] = Variable<bool>(silindi);
    map['kirli'] = Variable<bool>(kirli);
    map['yatis'] = Variable<DateTime>(yatis);
    if (!nullToAbsent || kalkis != null) {
      map['kalkis'] = Variable<DateTime>(kalkis);
    }
    if (!nullToAbsent || gece != null) {
      map['gece'] = Variable<String>(gece);
    }
    return map;
  }

  UykuKayitlariCompanion toCompanion(bool nullToAbsent) {
    return UykuKayitlariCompanion(
      id: Value(id),
      guncellendi: Value(guncellendi),
      silindi: Value(silindi),
      kirli: Value(kirli),
      yatis: Value(yatis),
      kalkis: kalkis == null && nullToAbsent
          ? const Value.absent()
          : Value(kalkis),
      gece: gece == null && nullToAbsent ? const Value.absent() : Value(gece),
    );
  }

  factory UykuKaydi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UykuKaydi(
      id: serializer.fromJson<String>(json['id']),
      guncellendi: serializer.fromJson<DateTime>(json['guncellendi']),
      silindi: serializer.fromJson<bool>(json['silindi']),
      kirli: serializer.fromJson<bool>(json['kirli']),
      yatis: serializer.fromJson<DateTime>(json['yatis']),
      kalkis: serializer.fromJson<DateTime?>(json['kalkis']),
      gece: serializer.fromJson<String?>(json['gece']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'guncellendi': serializer.toJson<DateTime>(guncellendi),
      'silindi': serializer.toJson<bool>(silindi),
      'kirli': serializer.toJson<bool>(kirli),
      'yatis': serializer.toJson<DateTime>(yatis),
      'kalkis': serializer.toJson<DateTime?>(kalkis),
      'gece': serializer.toJson<String?>(gece),
    };
  }

  UykuKaydi copyWith({
    String? id,
    DateTime? guncellendi,
    bool? silindi,
    bool? kirli,
    DateTime? yatis,
    Value<DateTime?> kalkis = const Value.absent(),
    Value<String?> gece = const Value.absent(),
  }) => UykuKaydi(
    id: id ?? this.id,
    guncellendi: guncellendi ?? this.guncellendi,
    silindi: silindi ?? this.silindi,
    kirli: kirli ?? this.kirli,
    yatis: yatis ?? this.yatis,
    kalkis: kalkis.present ? kalkis.value : this.kalkis,
    gece: gece.present ? gece.value : this.gece,
  );
  UykuKaydi copyWithCompanion(UykuKayitlariCompanion data) {
    return UykuKaydi(
      id: data.id.present ? data.id.value : this.id,
      guncellendi: data.guncellendi.present
          ? data.guncellendi.value
          : this.guncellendi,
      silindi: data.silindi.present ? data.silindi.value : this.silindi,
      kirli: data.kirli.present ? data.kirli.value : this.kirli,
      yatis: data.yatis.present ? data.yatis.value : this.yatis,
      kalkis: data.kalkis.present ? data.kalkis.value : this.kalkis,
      gece: data.gece.present ? data.gece.value : this.gece,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UykuKaydi(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('yatis: $yatis, ')
          ..write('kalkis: $kalkis, ')
          ..write('gece: $gece')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, guncellendi, silindi, kirli, yatis, kalkis, gece);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UykuKaydi &&
          other.id == this.id &&
          other.guncellendi == this.guncellendi &&
          other.silindi == this.silindi &&
          other.kirli == this.kirli &&
          other.yatis == this.yatis &&
          other.kalkis == this.kalkis &&
          other.gece == this.gece);
}

class UykuKayitlariCompanion extends UpdateCompanion<UykuKaydi> {
  final Value<String> id;
  final Value<DateTime> guncellendi;
  final Value<bool> silindi;
  final Value<bool> kirli;
  final Value<DateTime> yatis;
  final Value<DateTime?> kalkis;
  final Value<String?> gece;
  final Value<int> rowid;
  const UykuKayitlariCompanion({
    this.id = const Value.absent(),
    this.guncellendi = const Value.absent(),
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    this.yatis = const Value.absent(),
    this.kalkis = const Value.absent(),
    this.gece = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UykuKayitlariCompanion.insert({
    required String id,
    required DateTime guncellendi,
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    required DateTime yatis,
    this.kalkis = const Value.absent(),
    this.gece = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       guncellendi = Value(guncellendi),
       yatis = Value(yatis);
  static Insertable<UykuKaydi> custom({
    Expression<String>? id,
    Expression<DateTime>? guncellendi,
    Expression<bool>? silindi,
    Expression<bool>? kirli,
    Expression<DateTime>? yatis,
    Expression<DateTime>? kalkis,
    Expression<String>? gece,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guncellendi != null) 'guncellendi': guncellendi,
      if (silindi != null) 'silindi': silindi,
      if (kirli != null) 'kirli': kirli,
      if (yatis != null) 'yatis': yatis,
      if (kalkis != null) 'kalkis': kalkis,
      if (gece != null) 'gece': gece,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UykuKayitlariCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? guncellendi,
    Value<bool>? silindi,
    Value<bool>? kirli,
    Value<DateTime>? yatis,
    Value<DateTime?>? kalkis,
    Value<String?>? gece,
    Value<int>? rowid,
  }) {
    return UykuKayitlariCompanion(
      id: id ?? this.id,
      guncellendi: guncellendi ?? this.guncellendi,
      silindi: silindi ?? this.silindi,
      kirli: kirli ?? this.kirli,
      yatis: yatis ?? this.yatis,
      kalkis: kalkis ?? this.kalkis,
      gece: gece ?? this.gece,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (guncellendi.present) {
      map['guncellendi'] = Variable<DateTime>(guncellendi.value);
    }
    if (silindi.present) {
      map['silindi'] = Variable<bool>(silindi.value);
    }
    if (kirli.present) {
      map['kirli'] = Variable<bool>(kirli.value);
    }
    if (yatis.present) {
      map['yatis'] = Variable<DateTime>(yatis.value);
    }
    if (kalkis.present) {
      map['kalkis'] = Variable<DateTime>(kalkis.value);
    }
    if (gece.present) {
      map['gece'] = Variable<String>(gece.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UykuKayitlariCompanion(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('yatis: $yatis, ')
          ..write('kalkis: $kalkis, ')
          ..write('gece: $gece, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GunlukHedeflerTable extends GunlukHedefler
    with TableInfo<$GunlukHedeflerTable, GunlukHedef> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GunlukHedeflerTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guncellendiMeta = const VerificationMeta(
    'guncellendi',
  );
  @override
  late final GeneratedColumn<DateTime> guncellendi = GeneratedColumn<DateTime>(
    'guncellendi',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _silindiMeta = const VerificationMeta(
    'silindi',
  );
  @override
  late final GeneratedColumn<bool> silindi = GeneratedColumn<bool>(
    'silindi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("silindi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _kirliMeta = const VerificationMeta('kirli');
  @override
  late final GeneratedColumn<bool> kirli = GeneratedColumn<bool>(
    'kirli',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("kirli" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _gunMeta = const VerificationMeta('gun');
  @override
  late final GeneratedColumn<String> gun = GeneratedColumn<String>(
    'gun',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hedefDkMeta = const VerificationMeta(
    'hedefDk',
  );
  @override
  late final GeneratedColumn<int> hedefDk = GeneratedColumn<int>(
    'hedef_dk',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guncellendi,
    silindi,
    kirli,
    gun,
    hedefDk,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gunluk_hedefler';
  @override
  VerificationContext validateIntegrity(
    Insertable<GunlukHedef> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('guncellendi')) {
      context.handle(
        _guncellendiMeta,
        guncellendi.isAcceptableOrUnknown(
          data['guncellendi']!,
          _guncellendiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_guncellendiMeta);
    }
    if (data.containsKey('silindi')) {
      context.handle(
        _silindiMeta,
        silindi.isAcceptableOrUnknown(data['silindi']!, _silindiMeta),
      );
    }
    if (data.containsKey('kirli')) {
      context.handle(
        _kirliMeta,
        kirli.isAcceptableOrUnknown(data['kirli']!, _kirliMeta),
      );
    }
    if (data.containsKey('gun')) {
      context.handle(
        _gunMeta,
        gun.isAcceptableOrUnknown(data['gun']!, _gunMeta),
      );
    } else if (isInserting) {
      context.missing(_gunMeta);
    }
    if (data.containsKey('hedef_dk')) {
      context.handle(
        _hedefDkMeta,
        hedefDk.isAcceptableOrUnknown(data['hedef_dk']!, _hedefDkMeta),
      );
    } else if (isInserting) {
      context.missing(_hedefDkMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GunlukHedef map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GunlukHedef(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      guncellendi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}guncellendi'],
      )!,
      silindi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}silindi'],
      )!,
      kirli: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}kirli'],
      )!,
      gun: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gun'],
      )!,
      hedefDk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hedef_dk'],
      )!,
    );
  }

  @override
  $GunlukHedeflerTable createAlias(String alias) {
    return $GunlukHedeflerTable(attachedDatabase, alias);
  }
}

class GunlukHedef extends DataClass implements Insertable<GunlukHedef> {
  final String id;
  final DateTime guncellendi;
  final bool silindi;
  final bool kirli;
  final String gun;
  final int hedefDk;
  const GunlukHedef({
    required this.id,
    required this.guncellendi,
    required this.silindi,
    required this.kirli,
    required this.gun,
    required this.hedefDk,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['guncellendi'] = Variable<DateTime>(guncellendi);
    map['silindi'] = Variable<bool>(silindi);
    map['kirli'] = Variable<bool>(kirli);
    map['gun'] = Variable<String>(gun);
    map['hedef_dk'] = Variable<int>(hedefDk);
    return map;
  }

  GunlukHedeflerCompanion toCompanion(bool nullToAbsent) {
    return GunlukHedeflerCompanion(
      id: Value(id),
      guncellendi: Value(guncellendi),
      silindi: Value(silindi),
      kirli: Value(kirli),
      gun: Value(gun),
      hedefDk: Value(hedefDk),
    );
  }

  factory GunlukHedef.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GunlukHedef(
      id: serializer.fromJson<String>(json['id']),
      guncellendi: serializer.fromJson<DateTime>(json['guncellendi']),
      silindi: serializer.fromJson<bool>(json['silindi']),
      kirli: serializer.fromJson<bool>(json['kirli']),
      gun: serializer.fromJson<String>(json['gun']),
      hedefDk: serializer.fromJson<int>(json['hedefDk']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'guncellendi': serializer.toJson<DateTime>(guncellendi),
      'silindi': serializer.toJson<bool>(silindi),
      'kirli': serializer.toJson<bool>(kirli),
      'gun': serializer.toJson<String>(gun),
      'hedefDk': serializer.toJson<int>(hedefDk),
    };
  }

  GunlukHedef copyWith({
    String? id,
    DateTime? guncellendi,
    bool? silindi,
    bool? kirli,
    String? gun,
    int? hedefDk,
  }) => GunlukHedef(
    id: id ?? this.id,
    guncellendi: guncellendi ?? this.guncellendi,
    silindi: silindi ?? this.silindi,
    kirli: kirli ?? this.kirli,
    gun: gun ?? this.gun,
    hedefDk: hedefDk ?? this.hedefDk,
  );
  GunlukHedef copyWithCompanion(GunlukHedeflerCompanion data) {
    return GunlukHedef(
      id: data.id.present ? data.id.value : this.id,
      guncellendi: data.guncellendi.present
          ? data.guncellendi.value
          : this.guncellendi,
      silindi: data.silindi.present ? data.silindi.value : this.silindi,
      kirli: data.kirli.present ? data.kirli.value : this.kirli,
      gun: data.gun.present ? data.gun.value : this.gun,
      hedefDk: data.hedefDk.present ? data.hedefDk.value : this.hedefDk,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GunlukHedef(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('gun: $gun, ')
          ..write('hedefDk: $hedefDk')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, guncellendi, silindi, kirli, gun, hedefDk);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GunlukHedef &&
          other.id == this.id &&
          other.guncellendi == this.guncellendi &&
          other.silindi == this.silindi &&
          other.kirli == this.kirli &&
          other.gun == this.gun &&
          other.hedefDk == this.hedefDk);
}

class GunlukHedeflerCompanion extends UpdateCompanion<GunlukHedef> {
  final Value<String> id;
  final Value<DateTime> guncellendi;
  final Value<bool> silindi;
  final Value<bool> kirli;
  final Value<String> gun;
  final Value<int> hedefDk;
  final Value<int> rowid;
  const GunlukHedeflerCompanion({
    this.id = const Value.absent(),
    this.guncellendi = const Value.absent(),
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    this.gun = const Value.absent(),
    this.hedefDk = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GunlukHedeflerCompanion.insert({
    required String id,
    required DateTime guncellendi,
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    required String gun,
    required int hedefDk,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       guncellendi = Value(guncellendi),
       gun = Value(gun),
       hedefDk = Value(hedefDk);
  static Insertable<GunlukHedef> custom({
    Expression<String>? id,
    Expression<DateTime>? guncellendi,
    Expression<bool>? silindi,
    Expression<bool>? kirli,
    Expression<String>? gun,
    Expression<int>? hedefDk,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guncellendi != null) 'guncellendi': guncellendi,
      if (silindi != null) 'silindi': silindi,
      if (kirli != null) 'kirli': kirli,
      if (gun != null) 'gun': gun,
      if (hedefDk != null) 'hedef_dk': hedefDk,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GunlukHedeflerCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? guncellendi,
    Value<bool>? silindi,
    Value<bool>? kirli,
    Value<String>? gun,
    Value<int>? hedefDk,
    Value<int>? rowid,
  }) {
    return GunlukHedeflerCompanion(
      id: id ?? this.id,
      guncellendi: guncellendi ?? this.guncellendi,
      silindi: silindi ?? this.silindi,
      kirli: kirli ?? this.kirli,
      gun: gun ?? this.gun,
      hedefDk: hedefDk ?? this.hedefDk,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (guncellendi.present) {
      map['guncellendi'] = Variable<DateTime>(guncellendi.value);
    }
    if (silindi.present) {
      map['silindi'] = Variable<bool>(silindi.value);
    }
    if (kirli.present) {
      map['kirli'] = Variable<bool>(kirli.value);
    }
    if (gun.present) {
      map['gun'] = Variable<String>(gun.value);
    }
    if (hedefDk.present) {
      map['hedef_dk'] = Variable<int>(hedefDk.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GunlukHedeflerCompanion(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('gun: $gun, ')
          ..write('hedefDk: $hedefDk, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KonuTekrarlariTable extends KonuTekrarlari
    with TableInfo<$KonuTekrarlariTable, KonuTekrari> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KonuTekrarlariTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guncellendiMeta = const VerificationMeta(
    'guncellendi',
  );
  @override
  late final GeneratedColumn<DateTime> guncellendi = GeneratedColumn<DateTime>(
    'guncellendi',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _silindiMeta = const VerificationMeta(
    'silindi',
  );
  @override
  late final GeneratedColumn<bool> silindi = GeneratedColumn<bool>(
    'silindi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("silindi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _kirliMeta = const VerificationMeta('kirli');
  @override
  late final GeneratedColumn<bool> kirli = GeneratedColumn<bool>(
    'kirli',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("kirli" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _alanMeta = const VerificationMeta('alan');
  @override
  late final GeneratedColumn<String> alan = GeneratedColumn<String>(
    'alan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dersMeta = const VerificationMeta('ders');
  @override
  late final GeneratedColumn<String> ders = GeneratedColumn<String>(
    'ders',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _konuMeta = const VerificationMeta('konu');
  @override
  late final GeneratedColumn<String> konu = GeneratedColumn<String>(
    'konu',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _calismaGunuMeta = const VerificationMeta(
    'calismaGunu',
  );
  @override
  late final GeneratedColumn<String> calismaGunu = GeneratedColumn<String>(
    'calisma_gunu',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _planMeta = const VerificationMeta('plan');
  @override
  late final GeneratedColumn<String> plan = GeneratedColumn<String>(
    'plan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sureDkMeta = const VerificationMeta('sureDk');
  @override
  late final GeneratedColumn<int> sureDk = GeneratedColumn<int>(
    'sure_dk',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(30),
  );
  static const VerificationMeta _saatDkMeta = const VerificationMeta('saatDk');
  @override
  late final GeneratedColumn<int> saatDk = GeneratedColumn<int>(
    'saat_dk',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hatirlaticiMeta = const VerificationMeta(
    'hatirlatici',
  );
  @override
  late final GeneratedColumn<bool> hatirlatici = GeneratedColumn<bool>(
    'hatirlatici',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hatirlatici" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    guncellendi,
    silindi,
    kirli,
    alan,
    ders,
    konu,
    calismaGunu,
    plan,
    sureDk,
    saatDk,
    hatirlatici,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'konu_tekrarlari';
  @override
  VerificationContext validateIntegrity(
    Insertable<KonuTekrari> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('guncellendi')) {
      context.handle(
        _guncellendiMeta,
        guncellendi.isAcceptableOrUnknown(
          data['guncellendi']!,
          _guncellendiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_guncellendiMeta);
    }
    if (data.containsKey('silindi')) {
      context.handle(
        _silindiMeta,
        silindi.isAcceptableOrUnknown(data['silindi']!, _silindiMeta),
      );
    }
    if (data.containsKey('kirli')) {
      context.handle(
        _kirliMeta,
        kirli.isAcceptableOrUnknown(data['kirli']!, _kirliMeta),
      );
    }
    if (data.containsKey('alan')) {
      context.handle(
        _alanMeta,
        alan.isAcceptableOrUnknown(data['alan']!, _alanMeta),
      );
    } else if (isInserting) {
      context.missing(_alanMeta);
    }
    if (data.containsKey('ders')) {
      context.handle(
        _dersMeta,
        ders.isAcceptableOrUnknown(data['ders']!, _dersMeta),
      );
    } else if (isInserting) {
      context.missing(_dersMeta);
    }
    if (data.containsKey('konu')) {
      context.handle(
        _konuMeta,
        konu.isAcceptableOrUnknown(data['konu']!, _konuMeta),
      );
    } else if (isInserting) {
      context.missing(_konuMeta);
    }
    if (data.containsKey('calisma_gunu')) {
      context.handle(
        _calismaGunuMeta,
        calismaGunu.isAcceptableOrUnknown(
          data['calisma_gunu']!,
          _calismaGunuMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_calismaGunuMeta);
    }
    if (data.containsKey('plan')) {
      context.handle(
        _planMeta,
        plan.isAcceptableOrUnknown(data['plan']!, _planMeta),
      );
    } else if (isInserting) {
      context.missing(_planMeta);
    }
    if (data.containsKey('sure_dk')) {
      context.handle(
        _sureDkMeta,
        sureDk.isAcceptableOrUnknown(data['sure_dk']!, _sureDkMeta),
      );
    }
    if (data.containsKey('saat_dk')) {
      context.handle(
        _saatDkMeta,
        saatDk.isAcceptableOrUnknown(data['saat_dk']!, _saatDkMeta),
      );
    }
    if (data.containsKey('hatirlatici')) {
      context.handle(
        _hatirlaticiMeta,
        hatirlatici.isAcceptableOrUnknown(
          data['hatirlatici']!,
          _hatirlaticiMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KonuTekrari map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KonuTekrari(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      guncellendi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}guncellendi'],
      )!,
      silindi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}silindi'],
      )!,
      kirli: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}kirli'],
      )!,
      alan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alan'],
      )!,
      ders: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ders'],
      )!,
      konu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}konu'],
      )!,
      calismaGunu: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}calisma_gunu'],
      )!,
      plan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan'],
      )!,
      sureDk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sure_dk'],
      )!,
      saatDk: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saat_dk'],
      ),
      hatirlatici: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hatirlatici'],
      )!,
    );
  }

  @override
  $KonuTekrarlariTable createAlias(String alias) {
    return $KonuTekrarlariTable(attachedDatabase, alias);
  }
}

class KonuTekrari extends DataClass implements Insertable<KonuTekrari> {
  final String id;
  final DateTime guncellendi;
  final bool silindi;
  final bool kirli;
  final String alan;
  final String ders;
  final String konu;

  /// Konunun çalışıldığı gün; tekrar günleri buradan sayılır.
  final String calismaGunu;

  /// Adımlar (JSON): [{"g": gün, "i": "yapılacak iş"}, ...]
  final String plan;
  final int sureDk;
  final int? saatDk;
  final bool hatirlatici;
  const KonuTekrari({
    required this.id,
    required this.guncellendi,
    required this.silindi,
    required this.kirli,
    required this.alan,
    required this.ders,
    required this.konu,
    required this.calismaGunu,
    required this.plan,
    required this.sureDk,
    this.saatDk,
    required this.hatirlatici,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['guncellendi'] = Variable<DateTime>(guncellendi);
    map['silindi'] = Variable<bool>(silindi);
    map['kirli'] = Variable<bool>(kirli);
    map['alan'] = Variable<String>(alan);
    map['ders'] = Variable<String>(ders);
    map['konu'] = Variable<String>(konu);
    map['calisma_gunu'] = Variable<String>(calismaGunu);
    map['plan'] = Variable<String>(plan);
    map['sure_dk'] = Variable<int>(sureDk);
    if (!nullToAbsent || saatDk != null) {
      map['saat_dk'] = Variable<int>(saatDk);
    }
    map['hatirlatici'] = Variable<bool>(hatirlatici);
    return map;
  }

  KonuTekrarlariCompanion toCompanion(bool nullToAbsent) {
    return KonuTekrarlariCompanion(
      id: Value(id),
      guncellendi: Value(guncellendi),
      silindi: Value(silindi),
      kirli: Value(kirli),
      alan: Value(alan),
      ders: Value(ders),
      konu: Value(konu),
      calismaGunu: Value(calismaGunu),
      plan: Value(plan),
      sureDk: Value(sureDk),
      saatDk: saatDk == null && nullToAbsent
          ? const Value.absent()
          : Value(saatDk),
      hatirlatici: Value(hatirlatici),
    );
  }

  factory KonuTekrari.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KonuTekrari(
      id: serializer.fromJson<String>(json['id']),
      guncellendi: serializer.fromJson<DateTime>(json['guncellendi']),
      silindi: serializer.fromJson<bool>(json['silindi']),
      kirli: serializer.fromJson<bool>(json['kirli']),
      alan: serializer.fromJson<String>(json['alan']),
      ders: serializer.fromJson<String>(json['ders']),
      konu: serializer.fromJson<String>(json['konu']),
      calismaGunu: serializer.fromJson<String>(json['calismaGunu']),
      plan: serializer.fromJson<String>(json['plan']),
      sureDk: serializer.fromJson<int>(json['sureDk']),
      saatDk: serializer.fromJson<int?>(json['saatDk']),
      hatirlatici: serializer.fromJson<bool>(json['hatirlatici']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'guncellendi': serializer.toJson<DateTime>(guncellendi),
      'silindi': serializer.toJson<bool>(silindi),
      'kirli': serializer.toJson<bool>(kirli),
      'alan': serializer.toJson<String>(alan),
      'ders': serializer.toJson<String>(ders),
      'konu': serializer.toJson<String>(konu),
      'calismaGunu': serializer.toJson<String>(calismaGunu),
      'plan': serializer.toJson<String>(plan),
      'sureDk': serializer.toJson<int>(sureDk),
      'saatDk': serializer.toJson<int?>(saatDk),
      'hatirlatici': serializer.toJson<bool>(hatirlatici),
    };
  }

  KonuTekrari copyWith({
    String? id,
    DateTime? guncellendi,
    bool? silindi,
    bool? kirli,
    String? alan,
    String? ders,
    String? konu,
    String? calismaGunu,
    String? plan,
    int? sureDk,
    Value<int?> saatDk = const Value.absent(),
    bool? hatirlatici,
  }) => KonuTekrari(
    id: id ?? this.id,
    guncellendi: guncellendi ?? this.guncellendi,
    silindi: silindi ?? this.silindi,
    kirli: kirli ?? this.kirli,
    alan: alan ?? this.alan,
    ders: ders ?? this.ders,
    konu: konu ?? this.konu,
    calismaGunu: calismaGunu ?? this.calismaGunu,
    plan: plan ?? this.plan,
    sureDk: sureDk ?? this.sureDk,
    saatDk: saatDk.present ? saatDk.value : this.saatDk,
    hatirlatici: hatirlatici ?? this.hatirlatici,
  );
  KonuTekrari copyWithCompanion(KonuTekrarlariCompanion data) {
    return KonuTekrari(
      id: data.id.present ? data.id.value : this.id,
      guncellendi: data.guncellendi.present
          ? data.guncellendi.value
          : this.guncellendi,
      silindi: data.silindi.present ? data.silindi.value : this.silindi,
      kirli: data.kirli.present ? data.kirli.value : this.kirli,
      alan: data.alan.present ? data.alan.value : this.alan,
      ders: data.ders.present ? data.ders.value : this.ders,
      konu: data.konu.present ? data.konu.value : this.konu,
      calismaGunu: data.calismaGunu.present
          ? data.calismaGunu.value
          : this.calismaGunu,
      plan: data.plan.present ? data.plan.value : this.plan,
      sureDk: data.sureDk.present ? data.sureDk.value : this.sureDk,
      saatDk: data.saatDk.present ? data.saatDk.value : this.saatDk,
      hatirlatici: data.hatirlatici.present
          ? data.hatirlatici.value
          : this.hatirlatici,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KonuTekrari(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('alan: $alan, ')
          ..write('ders: $ders, ')
          ..write('konu: $konu, ')
          ..write('calismaGunu: $calismaGunu, ')
          ..write('plan: $plan, ')
          ..write('sureDk: $sureDk, ')
          ..write('saatDk: $saatDk, ')
          ..write('hatirlatici: $hatirlatici')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    guncellendi,
    silindi,
    kirli,
    alan,
    ders,
    konu,
    calismaGunu,
    plan,
    sureDk,
    saatDk,
    hatirlatici,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KonuTekrari &&
          other.id == this.id &&
          other.guncellendi == this.guncellendi &&
          other.silindi == this.silindi &&
          other.kirli == this.kirli &&
          other.alan == this.alan &&
          other.ders == this.ders &&
          other.konu == this.konu &&
          other.calismaGunu == this.calismaGunu &&
          other.plan == this.plan &&
          other.sureDk == this.sureDk &&
          other.saatDk == this.saatDk &&
          other.hatirlatici == this.hatirlatici);
}

class KonuTekrarlariCompanion extends UpdateCompanion<KonuTekrari> {
  final Value<String> id;
  final Value<DateTime> guncellendi;
  final Value<bool> silindi;
  final Value<bool> kirli;
  final Value<String> alan;
  final Value<String> ders;
  final Value<String> konu;
  final Value<String> calismaGunu;
  final Value<String> plan;
  final Value<int> sureDk;
  final Value<int?> saatDk;
  final Value<bool> hatirlatici;
  final Value<int> rowid;
  const KonuTekrarlariCompanion({
    this.id = const Value.absent(),
    this.guncellendi = const Value.absent(),
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    this.alan = const Value.absent(),
    this.ders = const Value.absent(),
    this.konu = const Value.absent(),
    this.calismaGunu = const Value.absent(),
    this.plan = const Value.absent(),
    this.sureDk = const Value.absent(),
    this.saatDk = const Value.absent(),
    this.hatirlatici = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  KonuTekrarlariCompanion.insert({
    required String id,
    required DateTime guncellendi,
    this.silindi = const Value.absent(),
    this.kirli = const Value.absent(),
    required String alan,
    required String ders,
    required String konu,
    required String calismaGunu,
    required String plan,
    this.sureDk = const Value.absent(),
    this.saatDk = const Value.absent(),
    this.hatirlatici = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       guncellendi = Value(guncellendi),
       alan = Value(alan),
       ders = Value(ders),
       konu = Value(konu),
       calismaGunu = Value(calismaGunu),
       plan = Value(plan);
  static Insertable<KonuTekrari> custom({
    Expression<String>? id,
    Expression<DateTime>? guncellendi,
    Expression<bool>? silindi,
    Expression<bool>? kirli,
    Expression<String>? alan,
    Expression<String>? ders,
    Expression<String>? konu,
    Expression<String>? calismaGunu,
    Expression<String>? plan,
    Expression<int>? sureDk,
    Expression<int>? saatDk,
    Expression<bool>? hatirlatici,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (guncellendi != null) 'guncellendi': guncellendi,
      if (silindi != null) 'silindi': silindi,
      if (kirli != null) 'kirli': kirli,
      if (alan != null) 'alan': alan,
      if (ders != null) 'ders': ders,
      if (konu != null) 'konu': konu,
      if (calismaGunu != null) 'calisma_gunu': calismaGunu,
      if (plan != null) 'plan': plan,
      if (sureDk != null) 'sure_dk': sureDk,
      if (saatDk != null) 'saat_dk': saatDk,
      if (hatirlatici != null) 'hatirlatici': hatirlatici,
      if (rowid != null) 'rowid': rowid,
    });
  }

  KonuTekrarlariCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? guncellendi,
    Value<bool>? silindi,
    Value<bool>? kirli,
    Value<String>? alan,
    Value<String>? ders,
    Value<String>? konu,
    Value<String>? calismaGunu,
    Value<String>? plan,
    Value<int>? sureDk,
    Value<int?>? saatDk,
    Value<bool>? hatirlatici,
    Value<int>? rowid,
  }) {
    return KonuTekrarlariCompanion(
      id: id ?? this.id,
      guncellendi: guncellendi ?? this.guncellendi,
      silindi: silindi ?? this.silindi,
      kirli: kirli ?? this.kirli,
      alan: alan ?? this.alan,
      ders: ders ?? this.ders,
      konu: konu ?? this.konu,
      calismaGunu: calismaGunu ?? this.calismaGunu,
      plan: plan ?? this.plan,
      sureDk: sureDk ?? this.sureDk,
      saatDk: saatDk ?? this.saatDk,
      hatirlatici: hatirlatici ?? this.hatirlatici,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (guncellendi.present) {
      map['guncellendi'] = Variable<DateTime>(guncellendi.value);
    }
    if (silindi.present) {
      map['silindi'] = Variable<bool>(silindi.value);
    }
    if (kirli.present) {
      map['kirli'] = Variable<bool>(kirli.value);
    }
    if (alan.present) {
      map['alan'] = Variable<String>(alan.value);
    }
    if (ders.present) {
      map['ders'] = Variable<String>(ders.value);
    }
    if (konu.present) {
      map['konu'] = Variable<String>(konu.value);
    }
    if (calismaGunu.present) {
      map['calisma_gunu'] = Variable<String>(calismaGunu.value);
    }
    if (plan.present) {
      map['plan'] = Variable<String>(plan.value);
    }
    if (sureDk.present) {
      map['sure_dk'] = Variable<int>(sureDk.value);
    }
    if (saatDk.present) {
      map['saat_dk'] = Variable<int>(saatDk.value);
    }
    if (hatirlatici.present) {
      map['hatirlatici'] = Variable<bool>(hatirlatici.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KonuTekrarlariCompanion(')
          ..write('id: $id, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('silindi: $silindi, ')
          ..write('kirli: $kirli, ')
          ..write('alan: $alan, ')
          ..write('ders: $ders, ')
          ..write('konu: $konu, ')
          ..write('calismaGunu: $calismaGunu, ')
          ..write('plan: $plan, ')
          ..write('sureDk: $sureDk, ')
          ..write('saatDk: $saatDk, ')
          ..write('hatirlatici: $hatirlatici, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AyarlarTable extends Ayarlar with TableInfo<$AyarlarTable, Ayar> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AyarlarTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _anahtarMeta = const VerificationMeta(
    'anahtar',
  );
  @override
  late final GeneratedColumn<String> anahtar = GeneratedColumn<String>(
    'anahtar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _degerMeta = const VerificationMeta('deger');
  @override
  late final GeneratedColumn<String> deger = GeneratedColumn<String>(
    'deger',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _guncellendiMeta = const VerificationMeta(
    'guncellendi',
  );
  @override
  late final GeneratedColumn<DateTime> guncellendi = GeneratedColumn<DateTime>(
    'guncellendi',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kirliMeta = const VerificationMeta('kirli');
  @override
  late final GeneratedColumn<bool> kirli = GeneratedColumn<bool>(
    'kirli',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("kirli" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [anahtar, deger, guncellendi, kirli];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ayarlar';
  @override
  VerificationContext validateIntegrity(
    Insertable<Ayar> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('anahtar')) {
      context.handle(
        _anahtarMeta,
        anahtar.isAcceptableOrUnknown(data['anahtar']!, _anahtarMeta),
      );
    } else if (isInserting) {
      context.missing(_anahtarMeta);
    }
    if (data.containsKey('deger')) {
      context.handle(
        _degerMeta,
        deger.isAcceptableOrUnknown(data['deger']!, _degerMeta),
      );
    } else if (isInserting) {
      context.missing(_degerMeta);
    }
    if (data.containsKey('guncellendi')) {
      context.handle(
        _guncellendiMeta,
        guncellendi.isAcceptableOrUnknown(
          data['guncellendi']!,
          _guncellendiMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_guncellendiMeta);
    }
    if (data.containsKey('kirli')) {
      context.handle(
        _kirliMeta,
        kirli.isAcceptableOrUnknown(data['kirli']!, _kirliMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {anahtar};
  @override
  Ayar map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ayar(
      anahtar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anahtar'],
      )!,
      deger: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deger'],
      )!,
      guncellendi: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}guncellendi'],
      )!,
      kirli: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}kirli'],
      )!,
    );
  }

  @override
  $AyarlarTable createAlias(String alias) {
    return $AyarlarTable(attachedDatabase, alias);
  }
}

class Ayar extends DataClass implements Insertable<Ayar> {
  final String anahtar;
  final String deger;
  final DateTime guncellendi;
  final bool kirli;
  const Ayar({
    required this.anahtar,
    required this.deger,
    required this.guncellendi,
    required this.kirli,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['anahtar'] = Variable<String>(anahtar);
    map['deger'] = Variable<String>(deger);
    map['guncellendi'] = Variable<DateTime>(guncellendi);
    map['kirli'] = Variable<bool>(kirli);
    return map;
  }

  AyarlarCompanion toCompanion(bool nullToAbsent) {
    return AyarlarCompanion(
      anahtar: Value(anahtar),
      deger: Value(deger),
      guncellendi: Value(guncellendi),
      kirli: Value(kirli),
    );
  }

  factory Ayar.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ayar(
      anahtar: serializer.fromJson<String>(json['anahtar']),
      deger: serializer.fromJson<String>(json['deger']),
      guncellendi: serializer.fromJson<DateTime>(json['guncellendi']),
      kirli: serializer.fromJson<bool>(json['kirli']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'anahtar': serializer.toJson<String>(anahtar),
      'deger': serializer.toJson<String>(deger),
      'guncellendi': serializer.toJson<DateTime>(guncellendi),
      'kirli': serializer.toJson<bool>(kirli),
    };
  }

  Ayar copyWith({
    String? anahtar,
    String? deger,
    DateTime? guncellendi,
    bool? kirli,
  }) => Ayar(
    anahtar: anahtar ?? this.anahtar,
    deger: deger ?? this.deger,
    guncellendi: guncellendi ?? this.guncellendi,
    kirli: kirli ?? this.kirli,
  );
  Ayar copyWithCompanion(AyarlarCompanion data) {
    return Ayar(
      anahtar: data.anahtar.present ? data.anahtar.value : this.anahtar,
      deger: data.deger.present ? data.deger.value : this.deger,
      guncellendi: data.guncellendi.present
          ? data.guncellendi.value
          : this.guncellendi,
      kirli: data.kirli.present ? data.kirli.value : this.kirli,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ayar(')
          ..write('anahtar: $anahtar, ')
          ..write('deger: $deger, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('kirli: $kirli')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(anahtar, deger, guncellendi, kirli);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ayar &&
          other.anahtar == this.anahtar &&
          other.deger == this.deger &&
          other.guncellendi == this.guncellendi &&
          other.kirli == this.kirli);
}

class AyarlarCompanion extends UpdateCompanion<Ayar> {
  final Value<String> anahtar;
  final Value<String> deger;
  final Value<DateTime> guncellendi;
  final Value<bool> kirli;
  final Value<int> rowid;
  const AyarlarCompanion({
    this.anahtar = const Value.absent(),
    this.deger = const Value.absent(),
    this.guncellendi = const Value.absent(),
    this.kirli = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AyarlarCompanion.insert({
    required String anahtar,
    required String deger,
    required DateTime guncellendi,
    this.kirli = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : anahtar = Value(anahtar),
       deger = Value(deger),
       guncellendi = Value(guncellendi);
  static Insertable<Ayar> custom({
    Expression<String>? anahtar,
    Expression<String>? deger,
    Expression<DateTime>? guncellendi,
    Expression<bool>? kirli,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (anahtar != null) 'anahtar': anahtar,
      if (deger != null) 'deger': deger,
      if (guncellendi != null) 'guncellendi': guncellendi,
      if (kirli != null) 'kirli': kirli,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AyarlarCompanion copyWith({
    Value<String>? anahtar,
    Value<String>? deger,
    Value<DateTime>? guncellendi,
    Value<bool>? kirli,
    Value<int>? rowid,
  }) {
    return AyarlarCompanion(
      anahtar: anahtar ?? this.anahtar,
      deger: deger ?? this.deger,
      guncellendi: guncellendi ?? this.guncellendi,
      kirli: kirli ?? this.kirli,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (anahtar.present) {
      map['anahtar'] = Variable<String>(anahtar.value);
    }
    if (deger.present) {
      map['deger'] = Variable<String>(deger.value);
    }
    if (guncellendi.present) {
      map['guncellendi'] = Variable<DateTime>(guncellendi.value);
    }
    if (kirli.present) {
      map['kirli'] = Variable<bool>(kirli.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AyarlarCompanion(')
          ..write('anahtar: $anahtar, ')
          ..write('deger: $deger, ')
          ..write('guncellendi: $guncellendi, ')
          ..write('kirli: $kirli, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$Veritabani extends GeneratedDatabase {
  _$Veritabani(QueryExecutor e) : super(e);
  $VeritabaniManager get managers => $VeritabaniManager(this);
  late final $SoruKayitlariTable soruKayitlari = $SoruKayitlariTable(this);
  late final $OdakSeanslariTable odakSeanslari = $OdakSeanslariTable(this);
  late final $GorevlerTable gorevler = $GorevlerTable(this);
  late final $SablonlarTable sablonlar = $SablonlarTable(this);
  late final $AylikHedeflerTable aylikHedefler = $AylikHedeflerTable(this);
  late final $DefterKayitlariTable defterKayitlari = $DefterKayitlariTable(
    this,
  );
  late final $KlasorlerTable klasorler = $KlasorlerTable(this);
  late final $FotograflarTable fotograflar = $FotograflarTable(this);
  late final $KaynaklarTable kaynaklar = $KaynaklarTable(this);
  late final $DenemelerTable denemeler = $DenemelerTable(this);
  late final $KonuDurumlariTable konuDurumlari = $KonuDurumlariTable(this);
  late final $UykuKayitlariTable uykuKayitlari = $UykuKayitlariTable(this);
  late final $GunlukHedeflerTable gunlukHedefler = $GunlukHedeflerTable(this);
  late final $KonuTekrarlariTable konuTekrarlari = $KonuTekrarlariTable(this);
  late final $AyarlarTable ayarlar = $AyarlarTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    soruKayitlari,
    odakSeanslari,
    gorevler,
    sablonlar,
    aylikHedefler,
    defterKayitlari,
    klasorler,
    fotograflar,
    kaynaklar,
    denemeler,
    konuDurumlari,
    uykuKayitlari,
    gunlukHedefler,
    konuTekrarlari,
    ayarlar,
  ];
}

typedef $$SoruKayitlariTableCreateCompanionBuilder =
    SoruKayitlariCompanion Function({
      required String id,
      required DateTime guncellendi,
      Value<bool> silindi,
      Value<bool> kirli,
      required DateTime tarih,
      required String gun,
      required String alan,
      required String ders,
      Value<String?> konu,
      Value<String?> kaynakId,
      Value<String?> mufredat,
      Value<int> sureDk,
      Value<int> dogru,
      Value<int> yanlis,
      Value<int> bos,
      Value<int> bilgiEksigi,
      Value<int> islemHatasi,
      Value<int> dikkat,
      Value<int> sureYetmedi,
      Value<int> rowid,
    });
typedef $$SoruKayitlariTableUpdateCompanionBuilder =
    SoruKayitlariCompanion Function({
      Value<String> id,
      Value<DateTime> guncellendi,
      Value<bool> silindi,
      Value<bool> kirli,
      Value<DateTime> tarih,
      Value<String> gun,
      Value<String> alan,
      Value<String> ders,
      Value<String?> konu,
      Value<String?> kaynakId,
      Value<String?> mufredat,
      Value<int> sureDk,
      Value<int> dogru,
      Value<int> yanlis,
      Value<int> bos,
      Value<int> bilgiEksigi,
      Value<int> islemHatasi,
      Value<int> dikkat,
      Value<int> sureYetmedi,
      Value<int> rowid,
    });

class $$SoruKayitlariTableFilterComposer
    extends Composer<_$Veritabani, $SoruKayitlariTable> {
  $$SoruKayitlariTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get tarih => $composableBuilder(
    column: $table.tarih,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gun => $composableBuilder(
    column: $table.gun,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alan => $composableBuilder(
    column: $table.alan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ders => $composableBuilder(
    column: $table.ders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get konu => $composableBuilder(
    column: $table.konu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kaynakId => $composableBuilder(
    column: $table.kaynakId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mufredat => $composableBuilder(
    column: $table.mufredat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sureDk => $composableBuilder(
    column: $table.sureDk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dogru => $composableBuilder(
    column: $table.dogru,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get yanlis => $composableBuilder(
    column: $table.yanlis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bos => $composableBuilder(
    column: $table.bos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bilgiEksigi => $composableBuilder(
    column: $table.bilgiEksigi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get islemHatasi => $composableBuilder(
    column: $table.islemHatasi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dikkat => $composableBuilder(
    column: $table.dikkat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sureYetmedi => $composableBuilder(
    column: $table.sureYetmedi,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SoruKayitlariTableOrderingComposer
    extends Composer<_$Veritabani, $SoruKayitlariTable> {
  $$SoruKayitlariTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get tarih => $composableBuilder(
    column: $table.tarih,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gun => $composableBuilder(
    column: $table.gun,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alan => $composableBuilder(
    column: $table.alan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ders => $composableBuilder(
    column: $table.ders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get konu => $composableBuilder(
    column: $table.konu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kaynakId => $composableBuilder(
    column: $table.kaynakId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mufredat => $composableBuilder(
    column: $table.mufredat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sureDk => $composableBuilder(
    column: $table.sureDk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dogru => $composableBuilder(
    column: $table.dogru,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get yanlis => $composableBuilder(
    column: $table.yanlis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bos => $composableBuilder(
    column: $table.bos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bilgiEksigi => $composableBuilder(
    column: $table.bilgiEksigi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get islemHatasi => $composableBuilder(
    column: $table.islemHatasi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dikkat => $composableBuilder(
    column: $table.dikkat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sureYetmedi => $composableBuilder(
    column: $table.sureYetmedi,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SoruKayitlariTableAnnotationComposer
    extends Composer<_$Veritabani, $SoruKayitlariTable> {
  $$SoruKayitlariTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get silindi =>
      $composableBuilder(column: $table.silindi, builder: (column) => column);

  GeneratedColumn<bool> get kirli =>
      $composableBuilder(column: $table.kirli, builder: (column) => column);

  GeneratedColumn<DateTime> get tarih =>
      $composableBuilder(column: $table.tarih, builder: (column) => column);

  GeneratedColumn<String> get gun =>
      $composableBuilder(column: $table.gun, builder: (column) => column);

  GeneratedColumn<String> get alan =>
      $composableBuilder(column: $table.alan, builder: (column) => column);

  GeneratedColumn<String> get ders =>
      $composableBuilder(column: $table.ders, builder: (column) => column);

  GeneratedColumn<String> get konu =>
      $composableBuilder(column: $table.konu, builder: (column) => column);

  GeneratedColumn<String> get kaynakId =>
      $composableBuilder(column: $table.kaynakId, builder: (column) => column);

  GeneratedColumn<String> get mufredat =>
      $composableBuilder(column: $table.mufredat, builder: (column) => column);

  GeneratedColumn<int> get sureDk =>
      $composableBuilder(column: $table.sureDk, builder: (column) => column);

  GeneratedColumn<int> get dogru =>
      $composableBuilder(column: $table.dogru, builder: (column) => column);

  GeneratedColumn<int> get yanlis =>
      $composableBuilder(column: $table.yanlis, builder: (column) => column);

  GeneratedColumn<int> get bos =>
      $composableBuilder(column: $table.bos, builder: (column) => column);

  GeneratedColumn<int> get bilgiEksigi => $composableBuilder(
    column: $table.bilgiEksigi,
    builder: (column) => column,
  );

  GeneratedColumn<int> get islemHatasi => $composableBuilder(
    column: $table.islemHatasi,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dikkat =>
      $composableBuilder(column: $table.dikkat, builder: (column) => column);

  GeneratedColumn<int> get sureYetmedi => $composableBuilder(
    column: $table.sureYetmedi,
    builder: (column) => column,
  );
}

class $$SoruKayitlariTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $SoruKayitlariTable,
          SoruKaydi,
          $$SoruKayitlariTableFilterComposer,
          $$SoruKayitlariTableOrderingComposer,
          $$SoruKayitlariTableAnnotationComposer,
          $$SoruKayitlariTableCreateCompanionBuilder,
          $$SoruKayitlariTableUpdateCompanionBuilder,
          (
            SoruKaydi,
            BaseReferences<_$Veritabani, $SoruKayitlariTable, SoruKaydi>,
          ),
          SoruKaydi,
          PrefetchHooks Function()
        > {
  $$SoruKayitlariTableTableManager(_$Veritabani db, $SoruKayitlariTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SoruKayitlariTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SoruKayitlariTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SoruKayitlariTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> guncellendi = const Value.absent(),
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                Value<DateTime> tarih = const Value.absent(),
                Value<String> gun = const Value.absent(),
                Value<String> alan = const Value.absent(),
                Value<String> ders = const Value.absent(),
                Value<String?> konu = const Value.absent(),
                Value<String?> kaynakId = const Value.absent(),
                Value<String?> mufredat = const Value.absent(),
                Value<int> sureDk = const Value.absent(),
                Value<int> dogru = const Value.absent(),
                Value<int> yanlis = const Value.absent(),
                Value<int> bos = const Value.absent(),
                Value<int> bilgiEksigi = const Value.absent(),
                Value<int> islemHatasi = const Value.absent(),
                Value<int> dikkat = const Value.absent(),
                Value<int> sureYetmedi = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SoruKayitlariCompanion(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                tarih: tarih,
                gun: gun,
                alan: alan,
                ders: ders,
                konu: konu,
                kaynakId: kaynakId,
                mufredat: mufredat,
                sureDk: sureDk,
                dogru: dogru,
                yanlis: yanlis,
                bos: bos,
                bilgiEksigi: bilgiEksigi,
                islemHatasi: islemHatasi,
                dikkat: dikkat,
                sureYetmedi: sureYetmedi,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime guncellendi,
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                required DateTime tarih,
                required String gun,
                required String alan,
                required String ders,
                Value<String?> konu = const Value.absent(),
                Value<String?> kaynakId = const Value.absent(),
                Value<String?> mufredat = const Value.absent(),
                Value<int> sureDk = const Value.absent(),
                Value<int> dogru = const Value.absent(),
                Value<int> yanlis = const Value.absent(),
                Value<int> bos = const Value.absent(),
                Value<int> bilgiEksigi = const Value.absent(),
                Value<int> islemHatasi = const Value.absent(),
                Value<int> dikkat = const Value.absent(),
                Value<int> sureYetmedi = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SoruKayitlariCompanion.insert(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                tarih: tarih,
                gun: gun,
                alan: alan,
                ders: ders,
                konu: konu,
                kaynakId: kaynakId,
                mufredat: mufredat,
                sureDk: sureDk,
                dogru: dogru,
                yanlis: yanlis,
                bos: bos,
                bilgiEksigi: bilgiEksigi,
                islemHatasi: islemHatasi,
                dikkat: dikkat,
                sureYetmedi: sureYetmedi,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SoruKayitlariTable, SoruKaydi>(table),
                  BaseReferences<_$Veritabani, $SoruKayitlariTable, SoruKaydi>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SoruKayitlariTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $SoruKayitlariTable,
      SoruKaydi,
      $$SoruKayitlariTableFilterComposer,
      $$SoruKayitlariTableOrderingComposer,
      $$SoruKayitlariTableAnnotationComposer,
      $$SoruKayitlariTableCreateCompanionBuilder,
      $$SoruKayitlariTableUpdateCompanionBuilder,
      (SoruKaydi, BaseReferences<_$Veritabani, $SoruKayitlariTable, SoruKaydi>),
      SoruKaydi,
      PrefetchHooks Function()
    >;
typedef $$OdakSeanslariTableCreateCompanionBuilder =
    OdakSeanslariCompanion Function({
      required String id,
      required DateTime guncellendi,
      Value<bool> silindi,
      Value<bool> kirli,
      required DateTime baslangic,
      required DateTime bitis,
      required int olculenSn,
      Value<bool> elle,
      Value<String?> ders,
      required String gun,
      Value<int> cikisSayisi,
      Value<int> rowid,
    });
typedef $$OdakSeanslariTableUpdateCompanionBuilder =
    OdakSeanslariCompanion Function({
      Value<String> id,
      Value<DateTime> guncellendi,
      Value<bool> silindi,
      Value<bool> kirli,
      Value<DateTime> baslangic,
      Value<DateTime> bitis,
      Value<int> olculenSn,
      Value<bool> elle,
      Value<String?> ders,
      Value<String> gun,
      Value<int> cikisSayisi,
      Value<int> rowid,
    });

class $$OdakSeanslariTableFilterComposer
    extends Composer<_$Veritabani, $OdakSeanslariTable> {
  $$OdakSeanslariTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get baslangic => $composableBuilder(
    column: $table.baslangic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get bitis => $composableBuilder(
    column: $table.bitis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get olculenSn => $composableBuilder(
    column: $table.olculenSn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get elle => $composableBuilder(
    column: $table.elle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ders => $composableBuilder(
    column: $table.ders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gun => $composableBuilder(
    column: $table.gun,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cikisSayisi => $composableBuilder(
    column: $table.cikisSayisi,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OdakSeanslariTableOrderingComposer
    extends Composer<_$Veritabani, $OdakSeanslariTable> {
  $$OdakSeanslariTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get baslangic => $composableBuilder(
    column: $table.baslangic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get bitis => $composableBuilder(
    column: $table.bitis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get olculenSn => $composableBuilder(
    column: $table.olculenSn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get elle => $composableBuilder(
    column: $table.elle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ders => $composableBuilder(
    column: $table.ders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gun => $composableBuilder(
    column: $table.gun,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cikisSayisi => $composableBuilder(
    column: $table.cikisSayisi,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OdakSeanslariTableAnnotationComposer
    extends Composer<_$Veritabani, $OdakSeanslariTable> {
  $$OdakSeanslariTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get silindi =>
      $composableBuilder(column: $table.silindi, builder: (column) => column);

  GeneratedColumn<bool> get kirli =>
      $composableBuilder(column: $table.kirli, builder: (column) => column);

  GeneratedColumn<DateTime> get baslangic =>
      $composableBuilder(column: $table.baslangic, builder: (column) => column);

  GeneratedColumn<DateTime> get bitis =>
      $composableBuilder(column: $table.bitis, builder: (column) => column);

  GeneratedColumn<int> get olculenSn =>
      $composableBuilder(column: $table.olculenSn, builder: (column) => column);

  GeneratedColumn<bool> get elle =>
      $composableBuilder(column: $table.elle, builder: (column) => column);

  GeneratedColumn<String> get ders =>
      $composableBuilder(column: $table.ders, builder: (column) => column);

  GeneratedColumn<String> get gun =>
      $composableBuilder(column: $table.gun, builder: (column) => column);

  GeneratedColumn<int> get cikisSayisi => $composableBuilder(
    column: $table.cikisSayisi,
    builder: (column) => column,
  );
}

class $$OdakSeanslariTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $OdakSeanslariTable,
          OdakSeansi,
          $$OdakSeanslariTableFilterComposer,
          $$OdakSeanslariTableOrderingComposer,
          $$OdakSeanslariTableAnnotationComposer,
          $$OdakSeanslariTableCreateCompanionBuilder,
          $$OdakSeanslariTableUpdateCompanionBuilder,
          (
            OdakSeansi,
            BaseReferences<_$Veritabani, $OdakSeanslariTable, OdakSeansi>,
          ),
          OdakSeansi,
          PrefetchHooks Function()
        > {
  $$OdakSeanslariTableTableManager(_$Veritabani db, $OdakSeanslariTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OdakSeanslariTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OdakSeanslariTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OdakSeanslariTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> guncellendi = const Value.absent(),
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                Value<DateTime> baslangic = const Value.absent(),
                Value<DateTime> bitis = const Value.absent(),
                Value<int> olculenSn = const Value.absent(),
                Value<bool> elle = const Value.absent(),
                Value<String?> ders = const Value.absent(),
                Value<String> gun = const Value.absent(),
                Value<int> cikisSayisi = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OdakSeanslariCompanion(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                baslangic: baslangic,
                bitis: bitis,
                olculenSn: olculenSn,
                elle: elle,
                ders: ders,
                gun: gun,
                cikisSayisi: cikisSayisi,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime guncellendi,
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                required DateTime baslangic,
                required DateTime bitis,
                required int olculenSn,
                Value<bool> elle = const Value.absent(),
                Value<String?> ders = const Value.absent(),
                required String gun,
                Value<int> cikisSayisi = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OdakSeanslariCompanion.insert(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                baslangic: baslangic,
                bitis: bitis,
                olculenSn: olculenSn,
                elle: elle,
                ders: ders,
                gun: gun,
                cikisSayisi: cikisSayisi,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OdakSeanslariTable, OdakSeansi>(table),
                  BaseReferences<_$Veritabani, $OdakSeanslariTable, OdakSeansi>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OdakSeanslariTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $OdakSeanslariTable,
      OdakSeansi,
      $$OdakSeanslariTableFilterComposer,
      $$OdakSeanslariTableOrderingComposer,
      $$OdakSeanslariTableAnnotationComposer,
      $$OdakSeanslariTableCreateCompanionBuilder,
      $$OdakSeanslariTableUpdateCompanionBuilder,
      (
        OdakSeansi,
        BaseReferences<_$Veritabani, $OdakSeanslariTable, OdakSeansi>,
      ),
      OdakSeansi,
      PrefetchHooks Function()
    >;
typedef $$GorevlerTableCreateCompanionBuilder = GorevlerCompanion Function({
  required String id,
  required DateTime guncellendi,
  Value<bool> silindi,
  Value<bool> kirli,
  required String baslik,
  Value<String?> ders,
  required String tarih,
  Value<int?> saatDk,
  Value<int?> sureDk,
  Value<bool> hatirlatici,
  Value<bool> alarm,
  Value<bool> yapildi,
  Value<String?> ilkTarih,
  Value<String?> sablonId,
  Value<int?> renk,
  Value<String?> notMetni,
  Value<int?> hatirlatmaDk,
  Value<String?> tekrar,
  Value<String?> tekrarBitis,
  Value<String?> seriId,
  Value<bool> etkinlik,
  Value<String?> konuTekrarId,
  Value<int?> tekrarAdimi,
  Value<int> rowid,
});
typedef $$GorevlerTableUpdateCompanionBuilder = GorevlerCompanion Function({
  Value<String> id,
  Value<DateTime> guncellendi,
  Value<bool> silindi,
  Value<bool> kirli,
  Value<String> baslik,
  Value<String?> ders,
  Value<String> tarih,
  Value<int?> saatDk,
  Value<int?> sureDk,
  Value<bool> hatirlatici,
  Value<bool> alarm,
  Value<bool> yapildi,
  Value<String?> ilkTarih,
  Value<String?> sablonId,
  Value<int?> renk,
  Value<String?> notMetni,
  Value<int?> hatirlatmaDk,
  Value<String?> tekrar,
  Value<String?> tekrarBitis,
  Value<String?> seriId,
  Value<bool> etkinlik,
  Value<String?> konuTekrarId,
  Value<int?> tekrarAdimi,
  Value<int> rowid,
});

class $$GorevlerTableFilterComposer
    extends Composer<_$Veritabani, $GorevlerTable> {
  $$GorevlerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baslik => $composableBuilder(
    column: $table.baslik,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ders => $composableBuilder(
    column: $table.ders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tarih => $composableBuilder(
    column: $table.tarih,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saatDk => $composableBuilder(
    column: $table.saatDk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sureDk => $composableBuilder(
    column: $table.sureDk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hatirlatici => $composableBuilder(
    column: $table.hatirlatici,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get alarm => $composableBuilder(
    column: $table.alarm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get yapildi => $composableBuilder(
    column: $table.yapildi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ilkTarih => $composableBuilder(
    column: $table.ilkTarih,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sablonId => $composableBuilder(
    column: $table.sablonId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get renk => $composableBuilder(
    column: $table.renk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notMetni => $composableBuilder(
    column: $table.notMetni,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hatirlatmaDk => $composableBuilder(
    column: $table.hatirlatmaDk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tekrar => $composableBuilder(
    column: $table.tekrar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tekrarBitis => $composableBuilder(
    column: $table.tekrarBitis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get seriId => $composableBuilder(
    column: $table.seriId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get etkinlik => $composableBuilder(
    column: $table.etkinlik,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get konuTekrarId => $composableBuilder(
    column: $table.konuTekrarId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tekrarAdimi => $composableBuilder(
    column: $table.tekrarAdimi,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GorevlerTableOrderingComposer
    extends Composer<_$Veritabani, $GorevlerTable> {
  $$GorevlerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baslik => $composableBuilder(
    column: $table.baslik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ders => $composableBuilder(
    column: $table.ders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tarih => $composableBuilder(
    column: $table.tarih,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saatDk => $composableBuilder(
    column: $table.saatDk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sureDk => $composableBuilder(
    column: $table.sureDk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hatirlatici => $composableBuilder(
    column: $table.hatirlatici,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get alarm => $composableBuilder(
    column: $table.alarm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get yapildi => $composableBuilder(
    column: $table.yapildi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ilkTarih => $composableBuilder(
    column: $table.ilkTarih,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sablonId => $composableBuilder(
    column: $table.sablonId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get renk => $composableBuilder(
    column: $table.renk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notMetni => $composableBuilder(
    column: $table.notMetni,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hatirlatmaDk => $composableBuilder(
    column: $table.hatirlatmaDk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tekrar => $composableBuilder(
    column: $table.tekrar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tekrarBitis => $composableBuilder(
    column: $table.tekrarBitis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get seriId => $composableBuilder(
    column: $table.seriId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get etkinlik => $composableBuilder(
    column: $table.etkinlik,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get konuTekrarId => $composableBuilder(
    column: $table.konuTekrarId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tekrarAdimi => $composableBuilder(
    column: $table.tekrarAdimi,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GorevlerTableAnnotationComposer
    extends Composer<_$Veritabani, $GorevlerTable> {
  $$GorevlerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get silindi =>
      $composableBuilder(column: $table.silindi, builder: (column) => column);

  GeneratedColumn<bool> get kirli =>
      $composableBuilder(column: $table.kirli, builder: (column) => column);

  GeneratedColumn<String> get baslik =>
      $composableBuilder(column: $table.baslik, builder: (column) => column);

  GeneratedColumn<String> get ders =>
      $composableBuilder(column: $table.ders, builder: (column) => column);

  GeneratedColumn<String> get tarih =>
      $composableBuilder(column: $table.tarih, builder: (column) => column);

  GeneratedColumn<int> get saatDk =>
      $composableBuilder(column: $table.saatDk, builder: (column) => column);

  GeneratedColumn<int> get sureDk =>
      $composableBuilder(column: $table.sureDk, builder: (column) => column);

  GeneratedColumn<bool> get hatirlatici => $composableBuilder(
    column: $table.hatirlatici,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get alarm =>
      $composableBuilder(column: $table.alarm, builder: (column) => column);

  GeneratedColumn<bool> get yapildi =>
      $composableBuilder(column: $table.yapildi, builder: (column) => column);

  GeneratedColumn<String> get ilkTarih =>
      $composableBuilder(column: $table.ilkTarih, builder: (column) => column);

  GeneratedColumn<String> get sablonId =>
      $composableBuilder(column: $table.sablonId, builder: (column) => column);

  GeneratedColumn<int> get renk =>
      $composableBuilder(column: $table.renk, builder: (column) => column);

  GeneratedColumn<String> get notMetni =>
      $composableBuilder(column: $table.notMetni, builder: (column) => column);

  GeneratedColumn<int> get hatirlatmaDk => $composableBuilder(
    column: $table.hatirlatmaDk,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tekrar =>
      $composableBuilder(column: $table.tekrar, builder: (column) => column);

  GeneratedColumn<String> get tekrarBitis => $composableBuilder(
    column: $table.tekrarBitis,
    builder: (column) => column,
  );

  GeneratedColumn<String> get seriId =>
      $composableBuilder(column: $table.seriId, builder: (column) => column);

  GeneratedColumn<bool> get etkinlik =>
      $composableBuilder(column: $table.etkinlik, builder: (column) => column);

  GeneratedColumn<String> get konuTekrarId => $composableBuilder(
    column: $table.konuTekrarId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tekrarAdimi => $composableBuilder(
    column: $table.tekrarAdimi,
    builder: (column) => column,
  );
}

class $$GorevlerTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $GorevlerTable,
          Gorev,
          $$GorevlerTableFilterComposer,
          $$GorevlerTableOrderingComposer,
          $$GorevlerTableAnnotationComposer,
          $$GorevlerTableCreateCompanionBuilder,
          $$GorevlerTableUpdateCompanionBuilder,
          (Gorev, BaseReferences<_$Veritabani, $GorevlerTable, Gorev>),
          Gorev,
          PrefetchHooks Function()
        > {
  $$GorevlerTableTableManager(_$Veritabani db, $GorevlerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GorevlerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GorevlerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GorevlerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> guncellendi = const Value.absent(),
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                Value<String> baslik = const Value.absent(),
                Value<String?> ders = const Value.absent(),
                Value<String> tarih = const Value.absent(),
                Value<int?> saatDk = const Value.absent(),
                Value<int?> sureDk = const Value.absent(),
                Value<bool> hatirlatici = const Value.absent(),
                Value<bool> alarm = const Value.absent(),
                Value<bool> yapildi = const Value.absent(),
                Value<String?> ilkTarih = const Value.absent(),
                Value<String?> sablonId = const Value.absent(),
                Value<int?> renk = const Value.absent(),
                Value<String?> notMetni = const Value.absent(),
                Value<int?> hatirlatmaDk = const Value.absent(),
                Value<String?> tekrar = const Value.absent(),
                Value<String?> tekrarBitis = const Value.absent(),
                Value<String?> seriId = const Value.absent(),
                Value<bool> etkinlik = const Value.absent(),
                Value<String?> konuTekrarId = const Value.absent(),
                Value<int?> tekrarAdimi = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GorevlerCompanion(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                baslik: baslik,
                ders: ders,
                tarih: tarih,
                saatDk: saatDk,
                sureDk: sureDk,
                hatirlatici: hatirlatici,
                alarm: alarm,
                yapildi: yapildi,
                ilkTarih: ilkTarih,
                sablonId: sablonId,
                renk: renk,
                notMetni: notMetni,
                hatirlatmaDk: hatirlatmaDk,
                tekrar: tekrar,
                tekrarBitis: tekrarBitis,
                seriId: seriId,
                etkinlik: etkinlik,
                konuTekrarId: konuTekrarId,
                tekrarAdimi: tekrarAdimi,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime guncellendi,
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                required String baslik,
                Value<String?> ders = const Value.absent(),
                required String tarih,
                Value<int?> saatDk = const Value.absent(),
                Value<int?> sureDk = const Value.absent(),
                Value<bool> hatirlatici = const Value.absent(),
                Value<bool> alarm = const Value.absent(),
                Value<bool> yapildi = const Value.absent(),
                Value<String?> ilkTarih = const Value.absent(),
                Value<String?> sablonId = const Value.absent(),
                Value<int?> renk = const Value.absent(),
                Value<String?> notMetni = const Value.absent(),
                Value<int?> hatirlatmaDk = const Value.absent(),
                Value<String?> tekrar = const Value.absent(),
                Value<String?> tekrarBitis = const Value.absent(),
                Value<String?> seriId = const Value.absent(),
                Value<bool> etkinlik = const Value.absent(),
                Value<String?> konuTekrarId = const Value.absent(),
                Value<int?> tekrarAdimi = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GorevlerCompanion.insert(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                baslik: baslik,
                ders: ders,
                tarih: tarih,
                saatDk: saatDk,
                sureDk: sureDk,
                hatirlatici: hatirlatici,
                alarm: alarm,
                yapildi: yapildi,
                ilkTarih: ilkTarih,
                sablonId: sablonId,
                renk: renk,
                notMetni: notMetni,
                hatirlatmaDk: hatirlatmaDk,
                tekrar: tekrar,
                tekrarBitis: tekrarBitis,
                seriId: seriId,
                etkinlik: etkinlik,
                konuTekrarId: konuTekrarId,
                tekrarAdimi: tekrarAdimi,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GorevlerTable, Gorev>(table),
                  BaseReferences<_$Veritabani, $GorevlerTable, Gorev>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GorevlerTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $GorevlerTable,
      Gorev,
      $$GorevlerTableFilterComposer,
      $$GorevlerTableOrderingComposer,
      $$GorevlerTableAnnotationComposer,
      $$GorevlerTableCreateCompanionBuilder,
      $$GorevlerTableUpdateCompanionBuilder,
      (Gorev, BaseReferences<_$Veritabani, $GorevlerTable, Gorev>),
      Gorev,
      PrefetchHooks Function()
    >;
typedef $$SablonlarTableCreateCompanionBuilder = SablonlarCompanion Function({
  required String id,
  required DateTime guncellendi,
  Value<bool> silindi,
  Value<bool> kirli,
  required String ad,
  required String tur,
  Value<String> gunler,
  Value<String> gorevler,
  Value<int> rowid,
});
typedef $$SablonlarTableUpdateCompanionBuilder = SablonlarCompanion Function({
  Value<String> id,
  Value<DateTime> guncellendi,
  Value<bool> silindi,
  Value<bool> kirli,
  Value<String> ad,
  Value<String> tur,
  Value<String> gunler,
  Value<String> gorevler,
  Value<int> rowid,
});

class $$SablonlarTableFilterComposer
    extends Composer<_$Veritabani, $SablonlarTable> {
  $$SablonlarTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tur => $composableBuilder(
    column: $table.tur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gunler => $composableBuilder(
    column: $table.gunler,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gorevler => $composableBuilder(
    column: $table.gorevler,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SablonlarTableOrderingComposer
    extends Composer<_$Veritabani, $SablonlarTable> {
  $$SablonlarTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tur => $composableBuilder(
    column: $table.tur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gunler => $composableBuilder(
    column: $table.gunler,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gorevler => $composableBuilder(
    column: $table.gorevler,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SablonlarTableAnnotationComposer
    extends Composer<_$Veritabani, $SablonlarTable> {
  $$SablonlarTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get silindi =>
      $composableBuilder(column: $table.silindi, builder: (column) => column);

  GeneratedColumn<bool> get kirli =>
      $composableBuilder(column: $table.kirli, builder: (column) => column);

  GeneratedColumn<String> get ad =>
      $composableBuilder(column: $table.ad, builder: (column) => column);

  GeneratedColumn<String> get tur =>
      $composableBuilder(column: $table.tur, builder: (column) => column);

  GeneratedColumn<String> get gunler =>
      $composableBuilder(column: $table.gunler, builder: (column) => column);

  GeneratedColumn<String> get gorevler =>
      $composableBuilder(column: $table.gorevler, builder: (column) => column);
}

class $$SablonlarTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $SablonlarTable,
          Sablon,
          $$SablonlarTableFilterComposer,
          $$SablonlarTableOrderingComposer,
          $$SablonlarTableAnnotationComposer,
          $$SablonlarTableCreateCompanionBuilder,
          $$SablonlarTableUpdateCompanionBuilder,
          (Sablon, BaseReferences<_$Veritabani, $SablonlarTable, Sablon>),
          Sablon,
          PrefetchHooks Function()
        > {
  $$SablonlarTableTableManager(_$Veritabani db, $SablonlarTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SablonlarTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SablonlarTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SablonlarTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> guncellendi = const Value.absent(),
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                Value<String> ad = const Value.absent(),
                Value<String> tur = const Value.absent(),
                Value<String> gunler = const Value.absent(),
                Value<String> gorevler = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SablonlarCompanion(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                ad: ad,
                tur: tur,
                gunler: gunler,
                gorevler: gorevler,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime guncellendi,
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                required String ad,
                required String tur,
                Value<String> gunler = const Value.absent(),
                Value<String> gorevler = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SablonlarCompanion.insert(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                ad: ad,
                tur: tur,
                gunler: gunler,
                gorevler: gorevler,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SablonlarTable, Sablon>(table),
                  BaseReferences<_$Veritabani, $SablonlarTable, Sablon>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SablonlarTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $SablonlarTable,
      Sablon,
      $$SablonlarTableFilterComposer,
      $$SablonlarTableOrderingComposer,
      $$SablonlarTableAnnotationComposer,
      $$SablonlarTableCreateCompanionBuilder,
      $$SablonlarTableUpdateCompanionBuilder,
      (Sablon, BaseReferences<_$Veritabani, $SablonlarTable, Sablon>),
      Sablon,
      PrefetchHooks Function()
    >;
typedef $$AylikHedeflerTableCreateCompanionBuilder =
    AylikHedeflerCompanion Function({
      required String id,
      required DateTime guncellendi,
      Value<bool> silindi,
      Value<bool> kirli,
      required String ay,
      Value<int> odakSaat,
      Value<int> soruSayisi,
      Value<int> rowid,
    });
typedef $$AylikHedeflerTableUpdateCompanionBuilder =
    AylikHedeflerCompanion Function({
      Value<String> id,
      Value<DateTime> guncellendi,
      Value<bool> silindi,
      Value<bool> kirli,
      Value<String> ay,
      Value<int> odakSaat,
      Value<int> soruSayisi,
      Value<int> rowid,
    });

class $$AylikHedeflerTableFilterComposer
    extends Composer<_$Veritabani, $AylikHedeflerTable> {
  $$AylikHedeflerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ay => $composableBuilder(
    column: $table.ay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get odakSaat => $composableBuilder(
    column: $table.odakSaat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get soruSayisi => $composableBuilder(
    column: $table.soruSayisi,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AylikHedeflerTableOrderingComposer
    extends Composer<_$Veritabani, $AylikHedeflerTable> {
  $$AylikHedeflerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ay => $composableBuilder(
    column: $table.ay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get odakSaat => $composableBuilder(
    column: $table.odakSaat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get soruSayisi => $composableBuilder(
    column: $table.soruSayisi,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AylikHedeflerTableAnnotationComposer
    extends Composer<_$Veritabani, $AylikHedeflerTable> {
  $$AylikHedeflerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get silindi =>
      $composableBuilder(column: $table.silindi, builder: (column) => column);

  GeneratedColumn<bool> get kirli =>
      $composableBuilder(column: $table.kirli, builder: (column) => column);

  GeneratedColumn<String> get ay =>
      $composableBuilder(column: $table.ay, builder: (column) => column);

  GeneratedColumn<int> get odakSaat =>
      $composableBuilder(column: $table.odakSaat, builder: (column) => column);

  GeneratedColumn<int> get soruSayisi => $composableBuilder(
    column: $table.soruSayisi,
    builder: (column) => column,
  );
}

class $$AylikHedeflerTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $AylikHedeflerTable,
          AylikHedef,
          $$AylikHedeflerTableFilterComposer,
          $$AylikHedeflerTableOrderingComposer,
          $$AylikHedeflerTableAnnotationComposer,
          $$AylikHedeflerTableCreateCompanionBuilder,
          $$AylikHedeflerTableUpdateCompanionBuilder,
          (
            AylikHedef,
            BaseReferences<_$Veritabani, $AylikHedeflerTable, AylikHedef>,
          ),
          AylikHedef,
          PrefetchHooks Function()
        > {
  $$AylikHedeflerTableTableManager(_$Veritabani db, $AylikHedeflerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AylikHedeflerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AylikHedeflerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AylikHedeflerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> guncellendi = const Value.absent(),
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                Value<String> ay = const Value.absent(),
                Value<int> odakSaat = const Value.absent(),
                Value<int> soruSayisi = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AylikHedeflerCompanion(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                ay: ay,
                odakSaat: odakSaat,
                soruSayisi: soruSayisi,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime guncellendi,
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                required String ay,
                Value<int> odakSaat = const Value.absent(),
                Value<int> soruSayisi = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AylikHedeflerCompanion.insert(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                ay: ay,
                odakSaat: odakSaat,
                soruSayisi: soruSayisi,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AylikHedeflerTable, AylikHedef>(table),
                  BaseReferences<_$Veritabani, $AylikHedeflerTable, AylikHedef>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AylikHedeflerTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $AylikHedeflerTable,
      AylikHedef,
      $$AylikHedeflerTableFilterComposer,
      $$AylikHedeflerTableOrderingComposer,
      $$AylikHedeflerTableAnnotationComposer,
      $$AylikHedeflerTableCreateCompanionBuilder,
      $$AylikHedeflerTableUpdateCompanionBuilder,
      (
        AylikHedef,
        BaseReferences<_$Veritabani, $AylikHedeflerTable, AylikHedef>,
      ),
      AylikHedef,
      PrefetchHooks Function()
    >;
typedef $$DefterKayitlariTableCreateCompanionBuilder =
    DefterKayitlariCompanion Function({
      required String id,
      required DateTime guncellendi,
      Value<bool> silindi,
      Value<bool> kirli,
      required String defter,
      Value<String?> ders,
      Value<String?> konu,
      Value<String?> mufredat,
      Value<String?> kaynakId,
      Value<String?> yer,
      Value<String?> notMetni,
      Value<String?> hataTuru,
      Value<String?> etiket,
      Value<int?> zorluk,
      Value<bool> fotoVar,
      Value<int> tekrarAsama,
      Value<String?> tekrarTarihi,
      required DateTime olusturuldu,
      Value<String?> klasorId,
      Value<int> rowid,
    });
typedef $$DefterKayitlariTableUpdateCompanionBuilder =
    DefterKayitlariCompanion Function({
      Value<String> id,
      Value<DateTime> guncellendi,
      Value<bool> silindi,
      Value<bool> kirli,
      Value<String> defter,
      Value<String?> ders,
      Value<String?> konu,
      Value<String?> mufredat,
      Value<String?> kaynakId,
      Value<String?> yer,
      Value<String?> notMetni,
      Value<String?> hataTuru,
      Value<String?> etiket,
      Value<int?> zorluk,
      Value<bool> fotoVar,
      Value<int> tekrarAsama,
      Value<String?> tekrarTarihi,
      Value<DateTime> olusturuldu,
      Value<String?> klasorId,
      Value<int> rowid,
    });

class $$DefterKayitlariTableFilterComposer
    extends Composer<_$Veritabani, $DefterKayitlariTable> {
  $$DefterKayitlariTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defter => $composableBuilder(
    column: $table.defter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ders => $composableBuilder(
    column: $table.ders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get konu => $composableBuilder(
    column: $table.konu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mufredat => $composableBuilder(
    column: $table.mufredat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kaynakId => $composableBuilder(
    column: $table.kaynakId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get yer => $composableBuilder(
    column: $table.yer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notMetni => $composableBuilder(
    column: $table.notMetni,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hataTuru => $composableBuilder(
    column: $table.hataTuru,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get etiket => $composableBuilder(
    column: $table.etiket,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get zorluk => $composableBuilder(
    column: $table.zorluk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fotoVar => $composableBuilder(
    column: $table.fotoVar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tekrarAsama => $composableBuilder(
    column: $table.tekrarAsama,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tekrarTarihi => $composableBuilder(
    column: $table.tekrarTarihi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get olusturuldu => $composableBuilder(
    column: $table.olusturuldu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get klasorId => $composableBuilder(
    column: $table.klasorId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DefterKayitlariTableOrderingComposer
    extends Composer<_$Veritabani, $DefterKayitlariTable> {
  $$DefterKayitlariTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defter => $composableBuilder(
    column: $table.defter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ders => $composableBuilder(
    column: $table.ders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get konu => $composableBuilder(
    column: $table.konu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mufredat => $composableBuilder(
    column: $table.mufredat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kaynakId => $composableBuilder(
    column: $table.kaynakId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get yer => $composableBuilder(
    column: $table.yer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notMetni => $composableBuilder(
    column: $table.notMetni,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hataTuru => $composableBuilder(
    column: $table.hataTuru,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get etiket => $composableBuilder(
    column: $table.etiket,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get zorluk => $composableBuilder(
    column: $table.zorluk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fotoVar => $composableBuilder(
    column: $table.fotoVar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tekrarAsama => $composableBuilder(
    column: $table.tekrarAsama,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tekrarTarihi => $composableBuilder(
    column: $table.tekrarTarihi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get olusturuldu => $composableBuilder(
    column: $table.olusturuldu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get klasorId => $composableBuilder(
    column: $table.klasorId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DefterKayitlariTableAnnotationComposer
    extends Composer<_$Veritabani, $DefterKayitlariTable> {
  $$DefterKayitlariTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get silindi =>
      $composableBuilder(column: $table.silindi, builder: (column) => column);

  GeneratedColumn<bool> get kirli =>
      $composableBuilder(column: $table.kirli, builder: (column) => column);

  GeneratedColumn<String> get defter =>
      $composableBuilder(column: $table.defter, builder: (column) => column);

  GeneratedColumn<String> get ders =>
      $composableBuilder(column: $table.ders, builder: (column) => column);

  GeneratedColumn<String> get konu =>
      $composableBuilder(column: $table.konu, builder: (column) => column);

  GeneratedColumn<String> get mufredat =>
      $composableBuilder(column: $table.mufredat, builder: (column) => column);

  GeneratedColumn<String> get kaynakId =>
      $composableBuilder(column: $table.kaynakId, builder: (column) => column);

  GeneratedColumn<String> get yer =>
      $composableBuilder(column: $table.yer, builder: (column) => column);

  GeneratedColumn<String> get notMetni =>
      $composableBuilder(column: $table.notMetni, builder: (column) => column);

  GeneratedColumn<String> get hataTuru =>
      $composableBuilder(column: $table.hataTuru, builder: (column) => column);

  GeneratedColumn<String> get etiket =>
      $composableBuilder(column: $table.etiket, builder: (column) => column);

  GeneratedColumn<int> get zorluk =>
      $composableBuilder(column: $table.zorluk, builder: (column) => column);

  GeneratedColumn<bool> get fotoVar =>
      $composableBuilder(column: $table.fotoVar, builder: (column) => column);

  GeneratedColumn<int> get tekrarAsama => $composableBuilder(
    column: $table.tekrarAsama,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tekrarTarihi => $composableBuilder(
    column: $table.tekrarTarihi,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get olusturuldu => $composableBuilder(
    column: $table.olusturuldu,
    builder: (column) => column,
  );

  GeneratedColumn<String> get klasorId =>
      $composableBuilder(column: $table.klasorId, builder: (column) => column);
}

class $$DefterKayitlariTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $DefterKayitlariTable,
          DefterKaydi,
          $$DefterKayitlariTableFilterComposer,
          $$DefterKayitlariTableOrderingComposer,
          $$DefterKayitlariTableAnnotationComposer,
          $$DefterKayitlariTableCreateCompanionBuilder,
          $$DefterKayitlariTableUpdateCompanionBuilder,
          (
            DefterKaydi,
            BaseReferences<_$Veritabani, $DefterKayitlariTable, DefterKaydi>,
          ),
          DefterKaydi,
          PrefetchHooks Function()
        > {
  $$DefterKayitlariTableTableManager(
    _$Veritabani db,
    $DefterKayitlariTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DefterKayitlariTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DefterKayitlariTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DefterKayitlariTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> guncellendi = const Value.absent(),
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                Value<String> defter = const Value.absent(),
                Value<String?> ders = const Value.absent(),
                Value<String?> konu = const Value.absent(),
                Value<String?> mufredat = const Value.absent(),
                Value<String?> kaynakId = const Value.absent(),
                Value<String?> yer = const Value.absent(),
                Value<String?> notMetni = const Value.absent(),
                Value<String?> hataTuru = const Value.absent(),
                Value<String?> etiket = const Value.absent(),
                Value<int?> zorluk = const Value.absent(),
                Value<bool> fotoVar = const Value.absent(),
                Value<int> tekrarAsama = const Value.absent(),
                Value<String?> tekrarTarihi = const Value.absent(),
                Value<DateTime> olusturuldu = const Value.absent(),
                Value<String?> klasorId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DefterKayitlariCompanion(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                defter: defter,
                ders: ders,
                konu: konu,
                mufredat: mufredat,
                kaynakId: kaynakId,
                yer: yer,
                notMetni: notMetni,
                hataTuru: hataTuru,
                etiket: etiket,
                zorluk: zorluk,
                fotoVar: fotoVar,
                tekrarAsama: tekrarAsama,
                tekrarTarihi: tekrarTarihi,
                olusturuldu: olusturuldu,
                klasorId: klasorId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime guncellendi,
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                required String defter,
                Value<String?> ders = const Value.absent(),
                Value<String?> konu = const Value.absent(),
                Value<String?> mufredat = const Value.absent(),
                Value<String?> kaynakId = const Value.absent(),
                Value<String?> yer = const Value.absent(),
                Value<String?> notMetni = const Value.absent(),
                Value<String?> hataTuru = const Value.absent(),
                Value<String?> etiket = const Value.absent(),
                Value<int?> zorluk = const Value.absent(),
                Value<bool> fotoVar = const Value.absent(),
                Value<int> tekrarAsama = const Value.absent(),
                Value<String?> tekrarTarihi = const Value.absent(),
                required DateTime olusturuldu,
                Value<String?> klasorId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DefterKayitlariCompanion.insert(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                defter: defter,
                ders: ders,
                konu: konu,
                mufredat: mufredat,
                kaynakId: kaynakId,
                yer: yer,
                notMetni: notMetni,
                hataTuru: hataTuru,
                etiket: etiket,
                zorluk: zorluk,
                fotoVar: fotoVar,
                tekrarAsama: tekrarAsama,
                tekrarTarihi: tekrarTarihi,
                olusturuldu: olusturuldu,
                klasorId: klasorId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DefterKayitlariTable, DefterKaydi>(table),
                  BaseReferences<
                    _$Veritabani,
                    $DefterKayitlariTable,
                    DefterKaydi
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DefterKayitlariTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $DefterKayitlariTable,
      DefterKaydi,
      $$DefterKayitlariTableFilterComposer,
      $$DefterKayitlariTableOrderingComposer,
      $$DefterKayitlariTableAnnotationComposer,
      $$DefterKayitlariTableCreateCompanionBuilder,
      $$DefterKayitlariTableUpdateCompanionBuilder,
      (
        DefterKaydi,
        BaseReferences<_$Veritabani, $DefterKayitlariTable, DefterKaydi>,
      ),
      DefterKaydi,
      PrefetchHooks Function()
    >;
typedef $$KlasorlerTableCreateCompanionBuilder = KlasorlerCompanion Function({
  required String id,
  required DateTime guncellendi,
  Value<bool> silindi,
  Value<bool> kirli,
  required String defter,
  Value<String?> ustId,
  required String ad,
  required DateTime olusturuldu,
  Value<int> rowid,
});
typedef $$KlasorlerTableUpdateCompanionBuilder = KlasorlerCompanion Function({
  Value<String> id,
  Value<DateTime> guncellendi,
  Value<bool> silindi,
  Value<bool> kirli,
  Value<String> defter,
  Value<String?> ustId,
  Value<String> ad,
  Value<DateTime> olusturuldu,
  Value<int> rowid,
});

class $$KlasorlerTableFilterComposer
    extends Composer<_$Veritabani, $KlasorlerTable> {
  $$KlasorlerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defter => $composableBuilder(
    column: $table.defter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ustId => $composableBuilder(
    column: $table.ustId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get olusturuldu => $composableBuilder(
    column: $table.olusturuldu,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KlasorlerTableOrderingComposer
    extends Composer<_$Veritabani, $KlasorlerTable> {
  $$KlasorlerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defter => $composableBuilder(
    column: $table.defter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ustId => $composableBuilder(
    column: $table.ustId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get olusturuldu => $composableBuilder(
    column: $table.olusturuldu,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KlasorlerTableAnnotationComposer
    extends Composer<_$Veritabani, $KlasorlerTable> {
  $$KlasorlerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get silindi =>
      $composableBuilder(column: $table.silindi, builder: (column) => column);

  GeneratedColumn<bool> get kirli =>
      $composableBuilder(column: $table.kirli, builder: (column) => column);

  GeneratedColumn<String> get defter =>
      $composableBuilder(column: $table.defter, builder: (column) => column);

  GeneratedColumn<String> get ustId =>
      $composableBuilder(column: $table.ustId, builder: (column) => column);

  GeneratedColumn<String> get ad =>
      $composableBuilder(column: $table.ad, builder: (column) => column);

  GeneratedColumn<DateTime> get olusturuldu => $composableBuilder(
    column: $table.olusturuldu,
    builder: (column) => column,
  );
}

class $$KlasorlerTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $KlasorlerTable,
          Klasor,
          $$KlasorlerTableFilterComposer,
          $$KlasorlerTableOrderingComposer,
          $$KlasorlerTableAnnotationComposer,
          $$KlasorlerTableCreateCompanionBuilder,
          $$KlasorlerTableUpdateCompanionBuilder,
          (Klasor, BaseReferences<_$Veritabani, $KlasorlerTable, Klasor>),
          Klasor,
          PrefetchHooks Function()
        > {
  $$KlasorlerTableTableManager(_$Veritabani db, $KlasorlerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KlasorlerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KlasorlerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KlasorlerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> guncellendi = const Value.absent(),
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                Value<String> defter = const Value.absent(),
                Value<String?> ustId = const Value.absent(),
                Value<String> ad = const Value.absent(),
                Value<DateTime> olusturuldu = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KlasorlerCompanion(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                defter: defter,
                ustId: ustId,
                ad: ad,
                olusturuldu: olusturuldu,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime guncellendi,
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                required String defter,
                Value<String?> ustId = const Value.absent(),
                required String ad,
                required DateTime olusturuldu,
                Value<int> rowid = const Value.absent(),
              }) => KlasorlerCompanion.insert(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                defter: defter,
                ustId: ustId,
                ad: ad,
                olusturuldu: olusturuldu,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KlasorlerTable, Klasor>(table),
                  BaseReferences<_$Veritabani, $KlasorlerTable, Klasor>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KlasorlerTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $KlasorlerTable,
      Klasor,
      $$KlasorlerTableFilterComposer,
      $$KlasorlerTableOrderingComposer,
      $$KlasorlerTableAnnotationComposer,
      $$KlasorlerTableCreateCompanionBuilder,
      $$KlasorlerTableUpdateCompanionBuilder,
      (Klasor, BaseReferences<_$Veritabani, $KlasorlerTable, Klasor>),
      Klasor,
      PrefetchHooks Function()
    >;
typedef $$FotograflarTableCreateCompanionBuilder =
    FotograflarCompanion Function({
      required String id,
      required DateTime guncellendi,
      Value<bool> silindi,
      Value<bool> kirli,
      Value<Uint8List?> veri,
      Value<int> rowid,
    });
typedef $$FotograflarTableUpdateCompanionBuilder =
    FotograflarCompanion Function({
      Value<String> id,
      Value<DateTime> guncellendi,
      Value<bool> silindi,
      Value<bool> kirli,
      Value<Uint8List?> veri,
      Value<int> rowid,
    });

class $$FotograflarTableFilterComposer
    extends Composer<_$Veritabani, $FotograflarTable> {
  $$FotograflarTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get veri => $composableBuilder(
    column: $table.veri,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FotograflarTableOrderingComposer
    extends Composer<_$Veritabani, $FotograflarTable> {
  $$FotograflarTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get veri => $composableBuilder(
    column: $table.veri,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FotograflarTableAnnotationComposer
    extends Composer<_$Veritabani, $FotograflarTable> {
  $$FotograflarTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get silindi =>
      $composableBuilder(column: $table.silindi, builder: (column) => column);

  GeneratedColumn<bool> get kirli =>
      $composableBuilder(column: $table.kirli, builder: (column) => column);

  GeneratedColumn<Uint8List> get veri =>
      $composableBuilder(column: $table.veri, builder: (column) => column);
}

class $$FotograflarTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $FotograflarTable,
          Fotograf,
          $$FotograflarTableFilterComposer,
          $$FotograflarTableOrderingComposer,
          $$FotograflarTableAnnotationComposer,
          $$FotograflarTableCreateCompanionBuilder,
          $$FotograflarTableUpdateCompanionBuilder,
          (Fotograf, BaseReferences<_$Veritabani, $FotograflarTable, Fotograf>),
          Fotograf,
          PrefetchHooks Function()
        > {
  $$FotograflarTableTableManager(_$Veritabani db, $FotograflarTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FotograflarTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FotograflarTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FotograflarTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> guncellendi = const Value.absent(),
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                Value<Uint8List?> veri = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FotograflarCompanion(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                veri: veri,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime guncellendi,
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                Value<Uint8List?> veri = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FotograflarCompanion.insert(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                veri: veri,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FotograflarTable, Fotograf>(table),
                  BaseReferences<_$Veritabani, $FotograflarTable, Fotograf>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FotograflarTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $FotograflarTable,
      Fotograf,
      $$FotograflarTableFilterComposer,
      $$FotograflarTableOrderingComposer,
      $$FotograflarTableAnnotationComposer,
      $$FotograflarTableCreateCompanionBuilder,
      $$FotograflarTableUpdateCompanionBuilder,
      (Fotograf, BaseReferences<_$Veritabani, $FotograflarTable, Fotograf>),
      Fotograf,
      PrefetchHooks Function()
    >;
typedef $$KaynaklarTableCreateCompanionBuilder = KaynaklarCompanion Function({
  required String id,
  required DateTime guncellendi,
  Value<bool> silindi,
  Value<bool> kirli,
  required String ad,
  required String ders,
  required String birim,
  Value<int> toplam,
  Value<int> biten,
  Value<int> rowid,
});
typedef $$KaynaklarTableUpdateCompanionBuilder = KaynaklarCompanion Function({
  Value<String> id,
  Value<DateTime> guncellendi,
  Value<bool> silindi,
  Value<bool> kirli,
  Value<String> ad,
  Value<String> ders,
  Value<String> birim,
  Value<int> toplam,
  Value<int> biten,
  Value<int> rowid,
});

class $$KaynaklarTableFilterComposer
    extends Composer<_$Veritabani, $KaynaklarTable> {
  $$KaynaklarTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ders => $composableBuilder(
    column: $table.ders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get birim => $composableBuilder(
    column: $table.birim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get toplam => $composableBuilder(
    column: $table.toplam,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get biten => $composableBuilder(
    column: $table.biten,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KaynaklarTableOrderingComposer
    extends Composer<_$Veritabani, $KaynaklarTable> {
  $$KaynaklarTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ders => $composableBuilder(
    column: $table.ders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get birim => $composableBuilder(
    column: $table.birim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get toplam => $composableBuilder(
    column: $table.toplam,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get biten => $composableBuilder(
    column: $table.biten,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KaynaklarTableAnnotationComposer
    extends Composer<_$Veritabani, $KaynaklarTable> {
  $$KaynaklarTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get silindi =>
      $composableBuilder(column: $table.silindi, builder: (column) => column);

  GeneratedColumn<bool> get kirli =>
      $composableBuilder(column: $table.kirli, builder: (column) => column);

  GeneratedColumn<String> get ad =>
      $composableBuilder(column: $table.ad, builder: (column) => column);

  GeneratedColumn<String> get ders =>
      $composableBuilder(column: $table.ders, builder: (column) => column);

  GeneratedColumn<String> get birim =>
      $composableBuilder(column: $table.birim, builder: (column) => column);

  GeneratedColumn<int> get toplam =>
      $composableBuilder(column: $table.toplam, builder: (column) => column);

  GeneratedColumn<int> get biten =>
      $composableBuilder(column: $table.biten, builder: (column) => column);
}

class $$KaynaklarTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $KaynaklarTable,
          Kaynak,
          $$KaynaklarTableFilterComposer,
          $$KaynaklarTableOrderingComposer,
          $$KaynaklarTableAnnotationComposer,
          $$KaynaklarTableCreateCompanionBuilder,
          $$KaynaklarTableUpdateCompanionBuilder,
          (Kaynak, BaseReferences<_$Veritabani, $KaynaklarTable, Kaynak>),
          Kaynak,
          PrefetchHooks Function()
        > {
  $$KaynaklarTableTableManager(_$Veritabani db, $KaynaklarTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KaynaklarTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KaynaklarTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KaynaklarTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> guncellendi = const Value.absent(),
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                Value<String> ad = const Value.absent(),
                Value<String> ders = const Value.absent(),
                Value<String> birim = const Value.absent(),
                Value<int> toplam = const Value.absent(),
                Value<int> biten = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KaynaklarCompanion(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                ad: ad,
                ders: ders,
                birim: birim,
                toplam: toplam,
                biten: biten,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime guncellendi,
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                required String ad,
                required String ders,
                required String birim,
                Value<int> toplam = const Value.absent(),
                Value<int> biten = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KaynaklarCompanion.insert(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                ad: ad,
                ders: ders,
                birim: birim,
                toplam: toplam,
                biten: biten,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KaynaklarTable, Kaynak>(table),
                  BaseReferences<_$Veritabani, $KaynaklarTable, Kaynak>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KaynaklarTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $KaynaklarTable,
      Kaynak,
      $$KaynaklarTableFilterComposer,
      $$KaynaklarTableOrderingComposer,
      $$KaynaklarTableAnnotationComposer,
      $$KaynaklarTableCreateCompanionBuilder,
      $$KaynaklarTableUpdateCompanionBuilder,
      (Kaynak, BaseReferences<_$Veritabani, $KaynaklarTable, Kaynak>),
      Kaynak,
      PrefetchHooks Function()
    >;
typedef $$DenemelerTableCreateCompanionBuilder = DenemelerCompanion Function({
  required String id,
  required DateTime guncellendi,
  Value<bool> silindi,
  Value<bool> kirli,
  required String tur,
  required String alan,
  required String gun,
  Value<String?> ad,
  Value<String?> ders,
  Value<String> sonuclar,
  Value<String?> cozumSirasi,
  Value<String?> sureler,
  Value<int?> toplamSureDk,
  Value<String?> strateji,
  Value<String?> notMetni,
  Value<int> rowid,
});
typedef $$DenemelerTableUpdateCompanionBuilder = DenemelerCompanion Function({
  Value<String> id,
  Value<DateTime> guncellendi,
  Value<bool> silindi,
  Value<bool> kirli,
  Value<String> tur,
  Value<String> alan,
  Value<String> gun,
  Value<String?> ad,
  Value<String?> ders,
  Value<String> sonuclar,
  Value<String?> cozumSirasi,
  Value<String?> sureler,
  Value<int?> toplamSureDk,
  Value<String?> strateji,
  Value<String?> notMetni,
  Value<int> rowid,
});

class $$DenemelerTableFilterComposer
    extends Composer<_$Veritabani, $DenemelerTable> {
  $$DenemelerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tur => $composableBuilder(
    column: $table.tur,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alan => $composableBuilder(
    column: $table.alan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gun => $composableBuilder(
    column: $table.gun,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ders => $composableBuilder(
    column: $table.ders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sonuclar => $composableBuilder(
    column: $table.sonuclar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cozumSirasi => $composableBuilder(
    column: $table.cozumSirasi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sureler => $composableBuilder(
    column: $table.sureler,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get toplamSureDk => $composableBuilder(
    column: $table.toplamSureDk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get strateji => $composableBuilder(
    column: $table.strateji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notMetni => $composableBuilder(
    column: $table.notMetni,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DenemelerTableOrderingComposer
    extends Composer<_$Veritabani, $DenemelerTable> {
  $$DenemelerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tur => $composableBuilder(
    column: $table.tur,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alan => $composableBuilder(
    column: $table.alan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gun => $composableBuilder(
    column: $table.gun,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ad => $composableBuilder(
    column: $table.ad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ders => $composableBuilder(
    column: $table.ders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sonuclar => $composableBuilder(
    column: $table.sonuclar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cozumSirasi => $composableBuilder(
    column: $table.cozumSirasi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sureler => $composableBuilder(
    column: $table.sureler,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get toplamSureDk => $composableBuilder(
    column: $table.toplamSureDk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get strateji => $composableBuilder(
    column: $table.strateji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notMetni => $composableBuilder(
    column: $table.notMetni,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DenemelerTableAnnotationComposer
    extends Composer<_$Veritabani, $DenemelerTable> {
  $$DenemelerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get silindi =>
      $composableBuilder(column: $table.silindi, builder: (column) => column);

  GeneratedColumn<bool> get kirli =>
      $composableBuilder(column: $table.kirli, builder: (column) => column);

  GeneratedColumn<String> get tur =>
      $composableBuilder(column: $table.tur, builder: (column) => column);

  GeneratedColumn<String> get alan =>
      $composableBuilder(column: $table.alan, builder: (column) => column);

  GeneratedColumn<String> get gun =>
      $composableBuilder(column: $table.gun, builder: (column) => column);

  GeneratedColumn<String> get ad =>
      $composableBuilder(column: $table.ad, builder: (column) => column);

  GeneratedColumn<String> get ders =>
      $composableBuilder(column: $table.ders, builder: (column) => column);

  GeneratedColumn<String> get sonuclar =>
      $composableBuilder(column: $table.sonuclar, builder: (column) => column);

  GeneratedColumn<String> get cozumSirasi => $composableBuilder(
    column: $table.cozumSirasi,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sureler =>
      $composableBuilder(column: $table.sureler, builder: (column) => column);

  GeneratedColumn<int> get toplamSureDk => $composableBuilder(
    column: $table.toplamSureDk,
    builder: (column) => column,
  );

  GeneratedColumn<String> get strateji =>
      $composableBuilder(column: $table.strateji, builder: (column) => column);

  GeneratedColumn<String> get notMetni =>
      $composableBuilder(column: $table.notMetni, builder: (column) => column);
}

class $$DenemelerTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $DenemelerTable,
          Deneme,
          $$DenemelerTableFilterComposer,
          $$DenemelerTableOrderingComposer,
          $$DenemelerTableAnnotationComposer,
          $$DenemelerTableCreateCompanionBuilder,
          $$DenemelerTableUpdateCompanionBuilder,
          (Deneme, BaseReferences<_$Veritabani, $DenemelerTable, Deneme>),
          Deneme,
          PrefetchHooks Function()
        > {
  $$DenemelerTableTableManager(_$Veritabani db, $DenemelerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DenemelerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DenemelerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DenemelerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> guncellendi = const Value.absent(),
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                Value<String> tur = const Value.absent(),
                Value<String> alan = const Value.absent(),
                Value<String> gun = const Value.absent(),
                Value<String?> ad = const Value.absent(),
                Value<String?> ders = const Value.absent(),
                Value<String> sonuclar = const Value.absent(),
                Value<String?> cozumSirasi = const Value.absent(),
                Value<String?> sureler = const Value.absent(),
                Value<int?> toplamSureDk = const Value.absent(),
                Value<String?> strateji = const Value.absent(),
                Value<String?> notMetni = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DenemelerCompanion(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                tur: tur,
                alan: alan,
                gun: gun,
                ad: ad,
                ders: ders,
                sonuclar: sonuclar,
                cozumSirasi: cozumSirasi,
                sureler: sureler,
                toplamSureDk: toplamSureDk,
                strateji: strateji,
                notMetni: notMetni,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime guncellendi,
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                required String tur,
                required String alan,
                required String gun,
                Value<String?> ad = const Value.absent(),
                Value<String?> ders = const Value.absent(),
                Value<String> sonuclar = const Value.absent(),
                Value<String?> cozumSirasi = const Value.absent(),
                Value<String?> sureler = const Value.absent(),
                Value<int?> toplamSureDk = const Value.absent(),
                Value<String?> strateji = const Value.absent(),
                Value<String?> notMetni = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DenemelerCompanion.insert(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                tur: tur,
                alan: alan,
                gun: gun,
                ad: ad,
                ders: ders,
                sonuclar: sonuclar,
                cozumSirasi: cozumSirasi,
                sureler: sureler,
                toplamSureDk: toplamSureDk,
                strateji: strateji,
                notMetni: notMetni,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DenemelerTable, Deneme>(table),
                  BaseReferences<_$Veritabani, $DenemelerTable, Deneme>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DenemelerTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $DenemelerTable,
      Deneme,
      $$DenemelerTableFilterComposer,
      $$DenemelerTableOrderingComposer,
      $$DenemelerTableAnnotationComposer,
      $$DenemelerTableCreateCompanionBuilder,
      $$DenemelerTableUpdateCompanionBuilder,
      (Deneme, BaseReferences<_$Veritabani, $DenemelerTable, Deneme>),
      Deneme,
      PrefetchHooks Function()
    >;
typedef $$KonuDurumlariTableCreateCompanionBuilder =
    KonuDurumlariCompanion Function({
      required String id,
      required DateTime guncellendi,
      Value<bool> silindi,
      Value<bool> kirli,
      Value<int> durum,
      Value<int> rowid,
    });
typedef $$KonuDurumlariTableUpdateCompanionBuilder =
    KonuDurumlariCompanion Function({
      Value<String> id,
      Value<DateTime> guncellendi,
      Value<bool> silindi,
      Value<bool> kirli,
      Value<int> durum,
      Value<int> rowid,
    });

class $$KonuDurumlariTableFilterComposer
    extends Composer<_$Veritabani, $KonuDurumlariTable> {
  $$KonuDurumlariTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durum => $composableBuilder(
    column: $table.durum,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KonuDurumlariTableOrderingComposer
    extends Composer<_$Veritabani, $KonuDurumlariTable> {
  $$KonuDurumlariTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durum => $composableBuilder(
    column: $table.durum,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KonuDurumlariTableAnnotationComposer
    extends Composer<_$Veritabani, $KonuDurumlariTable> {
  $$KonuDurumlariTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get silindi =>
      $composableBuilder(column: $table.silindi, builder: (column) => column);

  GeneratedColumn<bool> get kirli =>
      $composableBuilder(column: $table.kirli, builder: (column) => column);

  GeneratedColumn<int> get durum =>
      $composableBuilder(column: $table.durum, builder: (column) => column);
}

class $$KonuDurumlariTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $KonuDurumlariTable,
          KonuDurumu,
          $$KonuDurumlariTableFilterComposer,
          $$KonuDurumlariTableOrderingComposer,
          $$KonuDurumlariTableAnnotationComposer,
          $$KonuDurumlariTableCreateCompanionBuilder,
          $$KonuDurumlariTableUpdateCompanionBuilder,
          (
            KonuDurumu,
            BaseReferences<_$Veritabani, $KonuDurumlariTable, KonuDurumu>,
          ),
          KonuDurumu,
          PrefetchHooks Function()
        > {
  $$KonuDurumlariTableTableManager(_$Veritabani db, $KonuDurumlariTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KonuDurumlariTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KonuDurumlariTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KonuDurumlariTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> guncellendi = const Value.absent(),
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                Value<int> durum = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KonuDurumlariCompanion(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                durum: durum,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime guncellendi,
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                Value<int> durum = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KonuDurumlariCompanion.insert(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                durum: durum,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KonuDurumlariTable, KonuDurumu>(table),
                  BaseReferences<_$Veritabani, $KonuDurumlariTable, KonuDurumu>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KonuDurumlariTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $KonuDurumlariTable,
      KonuDurumu,
      $$KonuDurumlariTableFilterComposer,
      $$KonuDurumlariTableOrderingComposer,
      $$KonuDurumlariTableAnnotationComposer,
      $$KonuDurumlariTableCreateCompanionBuilder,
      $$KonuDurumlariTableUpdateCompanionBuilder,
      (
        KonuDurumu,
        BaseReferences<_$Veritabani, $KonuDurumlariTable, KonuDurumu>,
      ),
      KonuDurumu,
      PrefetchHooks Function()
    >;
typedef $$UykuKayitlariTableCreateCompanionBuilder =
    UykuKayitlariCompanion Function({
      required String id,
      required DateTime guncellendi,
      Value<bool> silindi,
      Value<bool> kirli,
      required DateTime yatis,
      Value<DateTime?> kalkis,
      Value<String?> gece,
      Value<int> rowid,
    });
typedef $$UykuKayitlariTableUpdateCompanionBuilder =
    UykuKayitlariCompanion Function({
      Value<String> id,
      Value<DateTime> guncellendi,
      Value<bool> silindi,
      Value<bool> kirli,
      Value<DateTime> yatis,
      Value<DateTime?> kalkis,
      Value<String?> gece,
      Value<int> rowid,
    });

class $$UykuKayitlariTableFilterComposer
    extends Composer<_$Veritabani, $UykuKayitlariTable> {
  $$UykuKayitlariTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get yatis => $composableBuilder(
    column: $table.yatis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get kalkis => $composableBuilder(
    column: $table.kalkis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gece => $composableBuilder(
    column: $table.gece,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UykuKayitlariTableOrderingComposer
    extends Composer<_$Veritabani, $UykuKayitlariTable> {
  $$UykuKayitlariTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get yatis => $composableBuilder(
    column: $table.yatis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get kalkis => $composableBuilder(
    column: $table.kalkis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gece => $composableBuilder(
    column: $table.gece,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UykuKayitlariTableAnnotationComposer
    extends Composer<_$Veritabani, $UykuKayitlariTable> {
  $$UykuKayitlariTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get silindi =>
      $composableBuilder(column: $table.silindi, builder: (column) => column);

  GeneratedColumn<bool> get kirli =>
      $composableBuilder(column: $table.kirli, builder: (column) => column);

  GeneratedColumn<DateTime> get yatis =>
      $composableBuilder(column: $table.yatis, builder: (column) => column);

  GeneratedColumn<DateTime> get kalkis =>
      $composableBuilder(column: $table.kalkis, builder: (column) => column);

  GeneratedColumn<String> get gece =>
      $composableBuilder(column: $table.gece, builder: (column) => column);
}

class $$UykuKayitlariTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $UykuKayitlariTable,
          UykuKaydi,
          $$UykuKayitlariTableFilterComposer,
          $$UykuKayitlariTableOrderingComposer,
          $$UykuKayitlariTableAnnotationComposer,
          $$UykuKayitlariTableCreateCompanionBuilder,
          $$UykuKayitlariTableUpdateCompanionBuilder,
          (
            UykuKaydi,
            BaseReferences<_$Veritabani, $UykuKayitlariTable, UykuKaydi>,
          ),
          UykuKaydi,
          PrefetchHooks Function()
        > {
  $$UykuKayitlariTableTableManager(_$Veritabani db, $UykuKayitlariTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UykuKayitlariTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UykuKayitlariTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UykuKayitlariTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> guncellendi = const Value.absent(),
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                Value<DateTime> yatis = const Value.absent(),
                Value<DateTime?> kalkis = const Value.absent(),
                Value<String?> gece = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UykuKayitlariCompanion(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                yatis: yatis,
                kalkis: kalkis,
                gece: gece,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime guncellendi,
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                required DateTime yatis,
                Value<DateTime?> kalkis = const Value.absent(),
                Value<String?> gece = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UykuKayitlariCompanion.insert(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                yatis: yatis,
                kalkis: kalkis,
                gece: gece,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UykuKayitlariTable, UykuKaydi>(table),
                  BaseReferences<_$Veritabani, $UykuKayitlariTable, UykuKaydi>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UykuKayitlariTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $UykuKayitlariTable,
      UykuKaydi,
      $$UykuKayitlariTableFilterComposer,
      $$UykuKayitlariTableOrderingComposer,
      $$UykuKayitlariTableAnnotationComposer,
      $$UykuKayitlariTableCreateCompanionBuilder,
      $$UykuKayitlariTableUpdateCompanionBuilder,
      (UykuKaydi, BaseReferences<_$Veritabani, $UykuKayitlariTable, UykuKaydi>),
      UykuKaydi,
      PrefetchHooks Function()
    >;
typedef $$GunlukHedeflerTableCreateCompanionBuilder =
    GunlukHedeflerCompanion Function({
      required String id,
      required DateTime guncellendi,
      Value<bool> silindi,
      Value<bool> kirli,
      required String gun,
      required int hedefDk,
      Value<int> rowid,
    });
typedef $$GunlukHedeflerTableUpdateCompanionBuilder =
    GunlukHedeflerCompanion Function({
      Value<String> id,
      Value<DateTime> guncellendi,
      Value<bool> silindi,
      Value<bool> kirli,
      Value<String> gun,
      Value<int> hedefDk,
      Value<int> rowid,
    });

class $$GunlukHedeflerTableFilterComposer
    extends Composer<_$Veritabani, $GunlukHedeflerTable> {
  $$GunlukHedeflerTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gun => $composableBuilder(
    column: $table.gun,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hedefDk => $composableBuilder(
    column: $table.hedefDk,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GunlukHedeflerTableOrderingComposer
    extends Composer<_$Veritabani, $GunlukHedeflerTable> {
  $$GunlukHedeflerTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gun => $composableBuilder(
    column: $table.gun,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hedefDk => $composableBuilder(
    column: $table.hedefDk,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GunlukHedeflerTableAnnotationComposer
    extends Composer<_$Veritabani, $GunlukHedeflerTable> {
  $$GunlukHedeflerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get silindi =>
      $composableBuilder(column: $table.silindi, builder: (column) => column);

  GeneratedColumn<bool> get kirli =>
      $composableBuilder(column: $table.kirli, builder: (column) => column);

  GeneratedColumn<String> get gun =>
      $composableBuilder(column: $table.gun, builder: (column) => column);

  GeneratedColumn<int> get hedefDk =>
      $composableBuilder(column: $table.hedefDk, builder: (column) => column);
}

class $$GunlukHedeflerTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $GunlukHedeflerTable,
          GunlukHedef,
          $$GunlukHedeflerTableFilterComposer,
          $$GunlukHedeflerTableOrderingComposer,
          $$GunlukHedeflerTableAnnotationComposer,
          $$GunlukHedeflerTableCreateCompanionBuilder,
          $$GunlukHedeflerTableUpdateCompanionBuilder,
          (
            GunlukHedef,
            BaseReferences<_$Veritabani, $GunlukHedeflerTable, GunlukHedef>,
          ),
          GunlukHedef,
          PrefetchHooks Function()
        > {
  $$GunlukHedeflerTableTableManager(_$Veritabani db, $GunlukHedeflerTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GunlukHedeflerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GunlukHedeflerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GunlukHedeflerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> guncellendi = const Value.absent(),
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                Value<String> gun = const Value.absent(),
                Value<int> hedefDk = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GunlukHedeflerCompanion(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                gun: gun,
                hedefDk: hedefDk,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime guncellendi,
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                required String gun,
                required int hedefDk,
                Value<int> rowid = const Value.absent(),
              }) => GunlukHedeflerCompanion.insert(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                gun: gun,
                hedefDk: hedefDk,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GunlukHedeflerTable, GunlukHedef>(table),
                  BaseReferences<
                    _$Veritabani,
                    $GunlukHedeflerTable,
                    GunlukHedef
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GunlukHedeflerTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $GunlukHedeflerTable,
      GunlukHedef,
      $$GunlukHedeflerTableFilterComposer,
      $$GunlukHedeflerTableOrderingComposer,
      $$GunlukHedeflerTableAnnotationComposer,
      $$GunlukHedeflerTableCreateCompanionBuilder,
      $$GunlukHedeflerTableUpdateCompanionBuilder,
      (
        GunlukHedef,
        BaseReferences<_$Veritabani, $GunlukHedeflerTable, GunlukHedef>,
      ),
      GunlukHedef,
      PrefetchHooks Function()
    >;
typedef $$KonuTekrarlariTableCreateCompanionBuilder =
    KonuTekrarlariCompanion Function({
      required String id,
      required DateTime guncellendi,
      Value<bool> silindi,
      Value<bool> kirli,
      required String alan,
      required String ders,
      required String konu,
      required String calismaGunu,
      required String plan,
      Value<int> sureDk,
      Value<int?> saatDk,
      Value<bool> hatirlatici,
      Value<int> rowid,
    });
typedef $$KonuTekrarlariTableUpdateCompanionBuilder =
    KonuTekrarlariCompanion Function({
      Value<String> id,
      Value<DateTime> guncellendi,
      Value<bool> silindi,
      Value<bool> kirli,
      Value<String> alan,
      Value<String> ders,
      Value<String> konu,
      Value<String> calismaGunu,
      Value<String> plan,
      Value<int> sureDk,
      Value<int?> saatDk,
      Value<bool> hatirlatici,
      Value<int> rowid,
    });

class $$KonuTekrarlariTableFilterComposer
    extends Composer<_$Veritabani, $KonuTekrarlariTable> {
  $$KonuTekrarlariTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alan => $composableBuilder(
    column: $table.alan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ders => $composableBuilder(
    column: $table.ders,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get konu => $composableBuilder(
    column: $table.konu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get calismaGunu => $composableBuilder(
    column: $table.calismaGunu,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plan => $composableBuilder(
    column: $table.plan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sureDk => $composableBuilder(
    column: $table.sureDk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saatDk => $composableBuilder(
    column: $table.saatDk,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hatirlatici => $composableBuilder(
    column: $table.hatirlatici,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KonuTekrarlariTableOrderingComposer
    extends Composer<_$Veritabani, $KonuTekrarlariTable> {
  $$KonuTekrarlariTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get silindi => $composableBuilder(
    column: $table.silindi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alan => $composableBuilder(
    column: $table.alan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ders => $composableBuilder(
    column: $table.ders,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get konu => $composableBuilder(
    column: $table.konu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get calismaGunu => $composableBuilder(
    column: $table.calismaGunu,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plan => $composableBuilder(
    column: $table.plan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sureDk => $composableBuilder(
    column: $table.sureDk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saatDk => $composableBuilder(
    column: $table.saatDk,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hatirlatici => $composableBuilder(
    column: $table.hatirlatici,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KonuTekrarlariTableAnnotationComposer
    extends Composer<_$Veritabani, $KonuTekrarlariTable> {
  $$KonuTekrarlariTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get silindi =>
      $composableBuilder(column: $table.silindi, builder: (column) => column);

  GeneratedColumn<bool> get kirli =>
      $composableBuilder(column: $table.kirli, builder: (column) => column);

  GeneratedColumn<String> get alan =>
      $composableBuilder(column: $table.alan, builder: (column) => column);

  GeneratedColumn<String> get ders =>
      $composableBuilder(column: $table.ders, builder: (column) => column);

  GeneratedColumn<String> get konu =>
      $composableBuilder(column: $table.konu, builder: (column) => column);

  GeneratedColumn<String> get calismaGunu => $composableBuilder(
    column: $table.calismaGunu,
    builder: (column) => column,
  );

  GeneratedColumn<String> get plan =>
      $composableBuilder(column: $table.plan, builder: (column) => column);

  GeneratedColumn<int> get sureDk =>
      $composableBuilder(column: $table.sureDk, builder: (column) => column);

  GeneratedColumn<int> get saatDk =>
      $composableBuilder(column: $table.saatDk, builder: (column) => column);

  GeneratedColumn<bool> get hatirlatici => $composableBuilder(
    column: $table.hatirlatici,
    builder: (column) => column,
  );
}

class $$KonuTekrarlariTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $KonuTekrarlariTable,
          KonuTekrari,
          $$KonuTekrarlariTableFilterComposer,
          $$KonuTekrarlariTableOrderingComposer,
          $$KonuTekrarlariTableAnnotationComposer,
          $$KonuTekrarlariTableCreateCompanionBuilder,
          $$KonuTekrarlariTableUpdateCompanionBuilder,
          (
            KonuTekrari,
            BaseReferences<_$Veritabani, $KonuTekrarlariTable, KonuTekrari>,
          ),
          KonuTekrari,
          PrefetchHooks Function()
        > {
  $$KonuTekrarlariTableTableManager(_$Veritabani db, $KonuTekrarlariTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KonuTekrarlariTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KonuTekrarlariTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KonuTekrarlariTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> guncellendi = const Value.absent(),
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                Value<String> alan = const Value.absent(),
                Value<String> ders = const Value.absent(),
                Value<String> konu = const Value.absent(),
                Value<String> calismaGunu = const Value.absent(),
                Value<String> plan = const Value.absent(),
                Value<int> sureDk = const Value.absent(),
                Value<int?> saatDk = const Value.absent(),
                Value<bool> hatirlatici = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KonuTekrarlariCompanion(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                alan: alan,
                ders: ders,
                konu: konu,
                calismaGunu: calismaGunu,
                plan: plan,
                sureDk: sureDk,
                saatDk: saatDk,
                hatirlatici: hatirlatici,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime guncellendi,
                Value<bool> silindi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                required String alan,
                required String ders,
                required String konu,
                required String calismaGunu,
                required String plan,
                Value<int> sureDk = const Value.absent(),
                Value<int?> saatDk = const Value.absent(),
                Value<bool> hatirlatici = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => KonuTekrarlariCompanion.insert(
                id: id,
                guncellendi: guncellendi,
                silindi: silindi,
                kirli: kirli,
                alan: alan,
                ders: ders,
                konu: konu,
                calismaGunu: calismaGunu,
                plan: plan,
                sureDk: sureDk,
                saatDk: saatDk,
                hatirlatici: hatirlatici,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KonuTekrarlariTable, KonuTekrari>(table),
                  BaseReferences<
                    _$Veritabani,
                    $KonuTekrarlariTable,
                    KonuTekrari
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KonuTekrarlariTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $KonuTekrarlariTable,
      KonuTekrari,
      $$KonuTekrarlariTableFilterComposer,
      $$KonuTekrarlariTableOrderingComposer,
      $$KonuTekrarlariTableAnnotationComposer,
      $$KonuTekrarlariTableCreateCompanionBuilder,
      $$KonuTekrarlariTableUpdateCompanionBuilder,
      (
        KonuTekrari,
        BaseReferences<_$Veritabani, $KonuTekrarlariTable, KonuTekrari>,
      ),
      KonuTekrari,
      PrefetchHooks Function()
    >;
typedef $$AyarlarTableCreateCompanionBuilder = AyarlarCompanion Function({
  required String anahtar,
  required String deger,
  required DateTime guncellendi,
  Value<bool> kirli,
  Value<int> rowid,
});
typedef $$AyarlarTableUpdateCompanionBuilder = AyarlarCompanion Function({
  Value<String> anahtar,
  Value<String> deger,
  Value<DateTime> guncellendi,
  Value<bool> kirli,
  Value<int> rowid,
});

class $$AyarlarTableFilterComposer
    extends Composer<_$Veritabani, $AyarlarTable> {
  $$AyarlarTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get anahtar => $composableBuilder(
    column: $table.anahtar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deger => $composableBuilder(
    column: $table.deger,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AyarlarTableOrderingComposer
    extends Composer<_$Veritabani, $AyarlarTable> {
  $$AyarlarTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get anahtar => $composableBuilder(
    column: $table.anahtar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deger => $composableBuilder(
    column: $table.deger,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get kirli => $composableBuilder(
    column: $table.kirli,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AyarlarTableAnnotationComposer
    extends Composer<_$Veritabani, $AyarlarTable> {
  $$AyarlarTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get anahtar =>
      $composableBuilder(column: $table.anahtar, builder: (column) => column);

  GeneratedColumn<String> get deger =>
      $composableBuilder(column: $table.deger, builder: (column) => column);

  GeneratedColumn<DateTime> get guncellendi => $composableBuilder(
    column: $table.guncellendi,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get kirli =>
      $composableBuilder(column: $table.kirli, builder: (column) => column);
}

class $$AyarlarTableTableManager
    extends
        RootTableManager<
          _$Veritabani,
          $AyarlarTable,
          Ayar,
          $$AyarlarTableFilterComposer,
          $$AyarlarTableOrderingComposer,
          $$AyarlarTableAnnotationComposer,
          $$AyarlarTableCreateCompanionBuilder,
          $$AyarlarTableUpdateCompanionBuilder,
          (Ayar, BaseReferences<_$Veritabani, $AyarlarTable, Ayar>),
          Ayar,
          PrefetchHooks Function()
        > {
  $$AyarlarTableTableManager(_$Veritabani db, $AyarlarTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AyarlarTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AyarlarTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AyarlarTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> anahtar = const Value.absent(),
                Value<String> deger = const Value.absent(),
                Value<DateTime> guncellendi = const Value.absent(),
                Value<bool> kirli = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AyarlarCompanion(
                anahtar: anahtar,
                deger: deger,
                guncellendi: guncellendi,
                kirli: kirli,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String anahtar,
                required String deger,
                required DateTime guncellendi,
                Value<bool> kirli = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AyarlarCompanion.insert(
                anahtar: anahtar,
                deger: deger,
                guncellendi: guncellendi,
                kirli: kirli,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AyarlarTable, Ayar>(table),
                  BaseReferences<_$Veritabani, $AyarlarTable, Ayar>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AyarlarTableProcessedTableManager =
    ProcessedTableManager<
      _$Veritabani,
      $AyarlarTable,
      Ayar,
      $$AyarlarTableFilterComposer,
      $$AyarlarTableOrderingComposer,
      $$AyarlarTableAnnotationComposer,
      $$AyarlarTableCreateCompanionBuilder,
      $$AyarlarTableUpdateCompanionBuilder,
      (Ayar, BaseReferences<_$Veritabani, $AyarlarTable, Ayar>),
      Ayar,
      PrefetchHooks Function()
    >;

class $VeritabaniManager {
  final _$Veritabani _db;
  $VeritabaniManager(this._db);
  $$SoruKayitlariTableTableManager get soruKayitlari =>
      $$SoruKayitlariTableTableManager(_db, _db.soruKayitlari);
  $$OdakSeanslariTableTableManager get odakSeanslari =>
      $$OdakSeanslariTableTableManager(_db, _db.odakSeanslari);
  $$GorevlerTableTableManager get gorevler =>
      $$GorevlerTableTableManager(_db, _db.gorevler);
  $$SablonlarTableTableManager get sablonlar =>
      $$SablonlarTableTableManager(_db, _db.sablonlar);
  $$AylikHedeflerTableTableManager get aylikHedefler =>
      $$AylikHedeflerTableTableManager(_db, _db.aylikHedefler);
  $$DefterKayitlariTableTableManager get defterKayitlari =>
      $$DefterKayitlariTableTableManager(_db, _db.defterKayitlari);
  $$KlasorlerTableTableManager get klasorler =>
      $$KlasorlerTableTableManager(_db, _db.klasorler);
  $$FotograflarTableTableManager get fotograflar =>
      $$FotograflarTableTableManager(_db, _db.fotograflar);
  $$KaynaklarTableTableManager get kaynaklar =>
      $$KaynaklarTableTableManager(_db, _db.kaynaklar);
  $$DenemelerTableTableManager get denemeler =>
      $$DenemelerTableTableManager(_db, _db.denemeler);
  $$KonuDurumlariTableTableManager get konuDurumlari =>
      $$KonuDurumlariTableTableManager(_db, _db.konuDurumlari);
  $$UykuKayitlariTableTableManager get uykuKayitlari =>
      $$UykuKayitlariTableTableManager(_db, _db.uykuKayitlari);
  $$GunlukHedeflerTableTableManager get gunlukHedefler =>
      $$GunlukHedeflerTableTableManager(_db, _db.gunlukHedefler);
  $$KonuTekrarlariTableTableManager get konuTekrarlari =>
      $$KonuTekrarlariTableTableManager(_db, _db.konuTekrarlari);
  $$AyarlarTableTableManager get ayarlar =>
      $$AyarlarTableTableManager(_db, _db.ayarlar);
}
