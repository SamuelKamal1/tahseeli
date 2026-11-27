/// A person or company the freelancer invoices.
class Client {
  const Client({required this.id, required this.name, this.whatsapp});

  final String id;
  final String name;
  final String? whatsapp;
}
