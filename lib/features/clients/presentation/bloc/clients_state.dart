import 'package:equatable/equatable.dart';

import '../../../../core/utils/search_text.dart';
import '../../domain/entities/client_summary.dart';
import 'clients_feedback.dart';

enum ClientsStatus { loading, ready, failed }

class ClientsState extends Equatable {
  const ClientsState({
    this.status = ClientsStatus.loading,
    this.clients = const [],
    this.query = '',
    this.feedback,
  });

  final ClientsStatus status;

  /// Every client, before the search.
  final List<ClientSummary> clients;
  final String query;
  final ClientsFeedback? feedback;

  /// A query made only of marks or spaces counts as no search at all.
  bool get isSearching => searchFold(query).isNotEmpty;

  /// The rows the list shows, after the search.
  List<ClientSummary> get visibleClients => isSearching
      ? clients.where((client) => client.matchesQuery(query)).toList()
      : clients;

  /// What the header counts: every client, not just the matching ones.
  int get clientCount => clients.length;

  /// Only pounds count in the header total, like the Home cards.
  int get outstandingEgpMinor =>
      clients.fold(0, (sum, client) => sum + client.outstandingEgpMinor);

  ClientsState copyWith({
    ClientsStatus? status,
    List<ClientSummary>? clients,
    String? query,
    ClientsFeedback? feedback,
  }) {
    return ClientsState(
      status: status ?? this.status,
      clients: clients ?? this.clients,
      query: query ?? this.query,
      feedback: feedback ?? this.feedback,
    );
  }

  @override
  List<Object?> get props => [status, clients, query, feedback];
}
