import '../../domain/entities/client.dart';

abstract final class ClientMapper {
  static Client fromMap(Map<String, Object?> row) => Client(
    id: row['id'] as int,
    name: row['name'] as String,
    whatsapp: row['whatsapp'] as String?,
  );
}
