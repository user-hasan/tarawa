/// Urgency of an alert.
enum AlertSeverity { low, medium, high, critical }

/// Handling state of an alert.
enum AlertStatus { open, inProgress, resolved }

/// An operational alert raised against a water source.
class Alert {
  const Alert({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.type,
    required this.date,
    required this.sourceId,
    required this.status,
  });

  final String id;
  final String title;
  final String description;
  final AlertSeverity severity;

  /// Alert kind, e.g. turbidity, salinity, low level.
  final String type;

  final DateTime date;

  /// Id of the source this alert concerns (`ws-001` style).
  final String sourceId;

  final AlertStatus status;

  Alert copyWith({
    String? title,
    String? description,
    AlertSeverity? severity,
    String? type,
    DateTime? date,
    String? sourceId,
    AlertStatus? status,
  }) {
    return Alert(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      severity: severity ?? this.severity,
      type: type ?? this.type,
      date: date ?? this.date,
      sourceId: sourceId ?? this.sourceId,
      status: status ?? this.status,
    );
  }
}
