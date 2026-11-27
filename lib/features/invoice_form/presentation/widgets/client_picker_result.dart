import '../../domain/entities/client.dart';

/// What the user chose in the client picker sheet.
sealed class ClientPickerResult {
  const ClientPickerResult();
}

final class ClientPicked extends ClientPickerResult {
  const ClientPicked(this.client);

  final Client client;
}

final class AddNewClientRequested extends ClientPickerResult {
  const AddNewClientRequested();
}
