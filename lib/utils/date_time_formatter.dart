import 'package:intl/intl.dart';

class DateTimeFormatter {
  static String format(DateTime time) {
    return '${time.day}.${time.month}.${time.year}';
  }

  static String eventDateFormat(DateTime input) {
    final now = DateTime.now();
    final formattedDate = DateFormat('d. MMMM yyyy').format(input);
    final inputDate = DateTime(input.year, input.month, input.day);
    final dayName = DateFormat('EEEE').format(input);
    final time = DateFormat('jm').format(input);

    // Check if the date is today
    if (inputDate == DateTime(now.year, now.month, now.day)) {
      return 'Today at $time';
    }

    // Check if the date is tomorrow
    if (inputDate == DateTime(now.year, now.month, now.day + 1)) {
      return 'Tomorrow at $time';
    }

    // Check if the date was yesterday
    if (inputDate == DateTime(now.year, now.month, now.day - 1)) {
      return 'Yesterday at $time';
    }

    // Check if the date is in the past even before yesterday
    if (input.isBefore(now)) {
      return formattedDate;
    }

    // Check if the date is within this week
    if (isThisWeek(input)) {
      return 'This $dayName at $time';
    }

    // Check if the date is within the next week
    if (isNextWeek(input)) {
      return 'Next $dayName at $time';
    }

    return formattedDate;
  }

  static bool isThisWeek(DateTime input) {
    final now = DateTime.now();

    // Calculate the start of the week (Monday)
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));

    // Calculate the end of the week (Sunday)
    final endOfWeek =
        startOfWeek.add(Duration(days: 6, hours: 23, minutes: 59, seconds: 59));

    // Check if the input date falls within this week
    return input.isAfter(startOfWeek) && input.isBefore(endOfWeek);
  }

  static bool isNextWeek(DateTime input) {
    final now = DateTime.now();

    // Calculate the start of the next week (next Monday)
    final startOfNextWeek = now.add(Duration(days: 8 - now.weekday));

    // Calculate the end of the next week (next Sunday)
    final endOfNextWeek = startOfNextWeek
        .add(Duration(days: 6, hours: 23, minutes: 59, seconds: 59));

    // Check if the input date falls within the range of next week
    return input.isAfter(startOfNextWeek) && input.isBefore(endOfNextWeek);
  }
}
