/// Processing state of a laboratory result.
enum LabResultStatus { pending, completed, flagged }

/// A laboratory analysis report for one water source.
class LabResult {
  const LabResult({
    required this.id,
    required this.reportNo,
    required this.sourceId,
    required this.date,
    required this.labName,
    required this.indicators,
    required this.status,
  });

  final String id;

  /// Human-readable laboratory report number.
  final String reportNo;

  /// Id of the analyzed water source (`ws-001` style).
  final String sourceId;

  final DateTime date;
  final String labName;

  /// Free-text summary of the measured indicators.
  final String indicators;

  final LabResultStatus status;

  LabResult copyWith({
    String? reportNo,
    String? sourceId,
    DateTime? date,
    String? labName,
    String? indicators,
    LabResultStatus? status,
  }) {
    return LabResult(
      id: id,
      reportNo: reportNo ?? this.reportNo,
      sourceId: sourceId ?? this.sourceId,
      date: date ?? this.date,
      labName: labName ?? this.labName,
      indicators: indicators ?? this.indicators,
      status: status ?? this.status,
    );
  }
}
