import '../entities/client.dart';

abstract interface class ClientRepository {
  Future<List<Client>> getAll();

  /// One client, or null when it is no longer stored.
  Future<Client?> getById(int id);

  /// Stores a new client and returns it with its id.
  Future<Client> add({required String name, String? whatsapp});
}
