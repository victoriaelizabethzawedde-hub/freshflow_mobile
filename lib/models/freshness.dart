import '../core/constants/app_constants.dart';

/// Freshness status derived from days-until-expiry, mirroring the green /
/// amber / red traffic-light states used throughout the design.
enum FreshnessStatus {
  /// Expired.
  expired,

  /// Expires today or tomorrow.
  critical,

  /// A few days left (warning band).
  warning,

  /// Plenty of shelf life.
  fresh;

  /// Human-readable short label, e.g. "Expires in 3d".
  String labelFor(int daysLeft) {
    switch (this) {
      case FreshnessStatus.expired:
        return daysLeft == 0 ? 'Expired today' : 'Expired ${-daysLeft}d ago';
      case FreshnessStatus.critical:
        return 'Expires today';
      case FreshnessStatus.warning:
        return 'Expires in ${daysLeft}d';
      case FreshnessStatus.fresh:
        return 'Fresh · ${daysLeft}d left';
    }
  }

  String get shortLabel {
    switch (this) {
      case FreshnessStatus.expired:
        return 'Expired';
      case FreshnessStatus.critical:
        return 'Expires today';
      case FreshnessStatus.warning:
        return 'Expiring soon';
      case FreshnessStatus.fresh:
        return 'Fresh';
    }
  }
}

/// Pure helper that converts a remaining-shelf-life (in days) into a
/// [FreshnessStatus], using the thresholds in [AppConstants].
FreshnessStatus computeFreshness(int daysLeft) {
  if (daysLeft < 0) return FreshnessStatus.expired;
  if (daysLeft == 0) return FreshnessStatus.critical;
  if (daysLeft <= 3) {
    // 1..3 days → warning band ("Low Shelf-life")
    return FreshnessStatus.warning;
  }
  return FreshnessStatus.fresh;
}
