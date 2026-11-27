import '../entities/client.dart';
import '../repositories/client_repository.dart';
import '../validation/whatsapp_validator.dart';

class AddClient {
  const AddClient(this._repository);

  final ClientRepository _repository;

  /// Throws [ArgumentError] when the name is empty or the WhatsApp number is invalid.
  Future<Client> call({required String name, String? whatsapp}) {
    final cleanName = name.trim();
    if (cleanName.isEmpty) throw ArgumentError('Client name is required');
    final cleanWhatsapp = WhatsappValidator.normalize(whatsapp);
    if (cleanWhatsapp != null && !WhatsappValidator.isValid(cleanWhatsapp)) {
      throw ArgumentError('Invalid WhatsApp number');
    }
    return _repository.add(name: cleanName, whatsapp: cleanWhatsapp);
  }
}
