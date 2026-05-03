import 'package:intl/intl.dart';

DateTime combineDateAndTime(String dateString, String timeString) {
  try {
    final DateFormat dateFormat = DateFormat('dd/MM/yyyy');
    final DateTime parsedDate = dateFormat.parse(dateString);

    final DateFormat timeFormat = DateFormat('h:mm a');
    final DateTime parsedTime = timeFormat.parse(timeString);

    final DateTime combinedDateTime = DateTime(
      parsedDate.year,
      parsedDate.month,
      parsedDate.day,
      parsedTime.hour,
      parsedTime.minute,
      parsedTime.second,
    );

    return combinedDateTime;
  } catch (e) {
    throw Exception('Error parsing date/time: $e');
  }
}

String formatDateTimeForUI(DateTime dateTime) {
  final DateFormat formatter = DateFormat('dd/MM/yyyy h:mm a');
  return formatter.format(dateTime);
}
