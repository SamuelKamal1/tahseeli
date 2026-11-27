import '../entities/client.dart';

abstract interface class ClientRepository {
  Future<List<Client>> getAll();

  /// Stores a new client and returns it with its id.
  Future<Client> add({required String name, String? whatsapp});
}
