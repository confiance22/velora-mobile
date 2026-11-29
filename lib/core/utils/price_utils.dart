import 'package:velora_app/features/fleet/domain/models/bike.dart';

class PriceUtils {
  const PriceUtils._();

  static String format(num value) => '\$${value.toStringAsFixed(2)}';

  static double estimate({
    required double pricePerHour,
    required double pricePerDay,
    required DateTime start,
    required DateTime end,
  }) {
    final minutes = end.difference(start).inMinutes;
    if (minutes <= 0) return 0;
    final hourly = pricePerHour * minutes / 60;
    final startedDays = (minutes / 1440).ceil();
    final daily = pricePerDay * startedDays;
    final best = hourly < daily ? hourly : daily;
    return (best * 100).roundToDouble() / 100;
  }

  static double estimateFor(Bike bike, DateTime start, DateTime end) {
    return estimate(
      pricePerHour: bike.pricePerHour,
      pricePerDay: bike.pricePerDay,
      start: start,
      end: end,
    );
  }

  static String duration(DateTime start, DateTime end) {
    final minutes = end.difference(start).inMinutes;
    if (minutes < 60) return '$minutes min';
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    if (hours < 24) return rest == 0 ? '$hours h' : '${hours}h ${rest}m';
    final days = minutes / 1440;
    return days == days.roundToDouble()
        ? '${days.round()} d'
        : '${days.toStringAsFixed(1)} d';
  }
}
