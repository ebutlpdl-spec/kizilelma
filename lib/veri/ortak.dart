import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Yeni kayıt kimliği.
String yeniId() => _uuid.v4();

/// Kayıt zamanı (UTC).
DateTime simdi() => DateTime.now().toUtc();
