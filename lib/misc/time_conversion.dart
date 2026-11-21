import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

class NepaliTimeConverter {
  static const String nepalTz = 'Asia/Kathmandu';

  /// Convert Nepali Time (String) → UTC DateTime
  static DateTime nepaliToUtc(String nepaliTimeString) {
    final nepaliTz = tz.getLocation(nepalTz);
    final nepaliDt = DateTime.parse(nepaliTimeString);
    return tz.TZDateTime.from(nepaliDt, nepaliTz).toUtc();
  }

  /// Convert Nepali Time (DateTime) → UTC DateTime
  static DateTime nepaliToUtcDateTime(DateTime nepaliDateTime) {
    final nepaliTz = tz.getLocation(nepalTz);
    return tz.TZDateTime.from(nepaliDateTime, nepaliTz).toUtc();
  }

  /// Convert UTC (String) → Nepali DateTime
  static DateTime utcToNepali(String utcTimeString) {
    final nepaliTz = tz.getLocation(nepalTz);
    final utcDt = DateTime.parse(utcTimeString);
    return tz.TZDateTime.from(utcDt, nepaliTz);
  }

  /// Convert UTC DateTime → Nepali DateTime
  static DateTime utcToNepaliDateTime(DateTime utcDateTime) {
    final nepaliTz = tz.getLocation(nepalTz);
    return tz.TZDateTime.from(utcDateTime, nepaliTz);
  }

  /// Format Nepali time as string
  static String formatNepaliTime(DateTime nepaliDateTime, String pattern) {
    return DateFormat(pattern).format(nepaliDateTime);
  }

  /// Format UTC time as string
  static String formatUtcTime(DateTime utcDateTime, String pattern) {
    return DateFormat(pattern).format(utcDateTime);
  }
}

// Nepali String → UTC String
String nepaliToUtcString(String nepaliTime) {
  return NepaliTimeConverter.nepaliToUtc(nepaliTime).toIso8601String();
}

// UTC String → Nepali String
String utcToNepaliString(String utcTime) {
  return NepaliTimeConverter.formatNepaliTime(
    NepaliTimeConverter.utcToNepali(utcTime),
    'yyyy-MM-dd HH:mm:ss',
  );
}
String convert24to12(String time24) {
  return DateFormat('hh:mm a').format(DateFormat('HH:mm').parse(time24));
}
String full24To12(String full24) {
  return DateFormat('yyyy-MM-dd hh:mm a').format(DateFormat('yyyy-MM-dd HH:mm').parse(full24));
}