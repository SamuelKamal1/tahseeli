import 'package:equatable/equatable.dart';

/// A person or company the freelancer invoices.
class Client extends Equatable {
  const Client({required this.id, required this.name, this.whatsapp});

  final int id;
  final String name;
  final String? whatsapp;

  @override
  List<Object?> get props => [id, name, whatsapp];
}
