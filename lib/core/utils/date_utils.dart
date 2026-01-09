import 'package:intl/intl.dart';

/// Date and time formatting utilities
class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');
  static final DateFormat _timeFormat = DateFormat('hh:mm a');
  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat _shortDateFormat = DateFormat('dd/MM/yy');
  static final DateFormat _isoFormat = DateFormat("yyyy-MM-dd'T'HH:mm:ss'Z'");

  /// Format date as "07 Jan 2026"
  static String formatDate(DateTime date) => _dateFormat.format(date);

  /// Format time as "10:30 AM"
  static String formatTime(DateTime time) => _timeFormat.format(time);

  /// Format date and time as "07 Jan 2026, 10:30 AM"
  static String formatDateTime(DateTime dateTime) =>
      _dateTimeFormat.format(dateTime);

  /// Format date as "07/01/26"
  static String formatShortDate(DateTime date) => _shortDateFormat.format(date);

  /// Format to ISO 8601
  static String formatIso(DateTime dateTime) => _isoFormat.format(dateTime);

  /// Parse ISO 8601 string
  static DateTime parseIso(String isoString) => DateTime.parse(isoString);

  /// Calculate age in hours from birth date
  static int ageInHours(DateTime birthDate, {DateTime? from}) {
    final now = from ?? DateTime.now();
    return now.difference(birthDate).inHours;
  }

  /// Calculate age in days from birth date
  static int ageInDays(DateTime birthDate, {DateTime? from}) {
    final now = from ?? DateTime.now();
    return now.difference(birthDate).inDays;
  }

  /// Format postnatal age as "2d 4h" or "48h"
  static String formatPostnatalAge(DateTime birthDate, {DateTime? from}) {
    final now = from ?? DateTime.now();
    final age = now.difference(birthDate);

    if (age.inDays == 0) {
      return '${age.inHours}h';
    } else if (age.inDays < 7) {
      final hours = age.inHours % 24;
      return '${age.inDays}d${hours > 0 ? ' ${hours}h' : ''}';
    } else {
      final weeks = age.inDays ~/ 7;
      final days = age.inDays % 7;
      return '${weeks}w${days > 0 ? ' ${days}d' : ''}';
    }
  }

  /// Format duration as "2h 15min"
  static String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;

    if (hours == 0) {
      return '${minutes}min';
    } else if (minutes == 0) {
      return '${hours}h';
    } else {
      return '${hours}h ${minutes}min';
    }
  }

  /// Format duration as "2:15:00"
  static String formatDurationClock(Duration duration) {
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  /// Get time ago string (e.g., "2h ago", "5min ago")
  static String timeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}min ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return formatDate(dateTime);
    }
  }

  /// Check if date is today
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// Get greeting based on time of day
  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    } else if (hour < 17) {
      return 'Good afternoon';
    } else {
      return 'Good evening';
    }
  }
}
