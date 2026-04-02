enum ReportRange {
  today,
  last7Days,
  last30Days,
  allTime,
  custom,
}

class ReportQueryModel {
  final String pharmacyId;
  final ReportRange range;
  final DateTime? customStartDate;
  final DateTime? customEndDate;

  const ReportQueryModel({
    required this.pharmacyId,
    required this.range,
    this.customStartDate,
    this.customEndDate,
  });

  DateTime? get startDate {
    final now = DateTime.now();

    switch (range) {
      case ReportRange.today:
        return DateTime(now.year, now.month, now.day);

      case ReportRange.last7Days:
        final d = now.subtract(const Duration(days: 6));
        return DateTime(d.year, d.month, d.day);

      case ReportRange.last30Days:
        final d = now.subtract(const Duration(days: 29));
        return DateTime(d.year, d.month, d.day);

      case ReportRange.allTime:
        return null;

      case ReportRange.custom:
        if (customStartDate == null) return null;
        return DateTime(
          customStartDate!.year,
          customStartDate!.month,
          customStartDate!.day,
        );
    }
  }

  DateTime? get endDate {
    switch (range) {
      case ReportRange.today:
        final now = DateTime.now();
        return DateTime(now.year, now.month, now.day, 23, 59, 59);

      case ReportRange.last7Days:
      case ReportRange.last30Days:
      case ReportRange.allTime:
        return null;

      case ReportRange.custom:
        if (customEndDate == null) return null;
        return DateTime(
          customEndDate!.year,
          customEndDate!.month,
          customEndDate!.day,
          23,
          59,
          59,
        );
    }
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is ReportQueryModel &&
            other.pharmacyId == pharmacyId &&
            other.range == range &&
            other.customStartDate == customStartDate &&
            other.customEndDate == customEndDate;
  }

  @override
  int get hashCode => Object.hash(
        pharmacyId,
        range,
        customStartDate,
        customEndDate,
      );
}

extension ReportRangeX on ReportRange {
  String get label {
    switch (this) {
      case ReportRange.today:
        return 'Today';
      case ReportRange.last7Days:
        return 'Last 7 Days';
      case ReportRange.last30Days:
        return 'Last 30 Days';
      case ReportRange.allTime:
        return 'All Time';
      case ReportRange.custom:
        return 'Custom';
    }
  }
}