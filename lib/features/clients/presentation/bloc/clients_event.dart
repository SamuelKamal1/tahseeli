/// What the clients tab reacts to.
sealed class ClientsEvent {
  const ClientsEvent();
}

/// First load, or a retry after a failed one.
class ClientsStarted extends ClientsEvent {
  const ClientsStarted();
}

/// The tab is visible again: invoices may have been added or paid since the
/// last load, so the dues are read again without blanking the list.
class ClientsReloadRequested extends ClientsEvent {
  const ClientsReloadRequested();
}

/// The user typed in the search box.
class ClientsQueryChanged extends ClientsEvent {
  const ClientsQueryChanged(this.query);

  final String query;
}

/// The user confirmed a new client in the add sheet.
class ClientsAddSubmitted extends ClientsEvent {
  const ClientsAddSubmitted(this.name);

  final String name;
}
