import 'package:intl/intl.dart';

String formatTime(DateTime dateTime) {
  return DateFormat('HH:mm').format(dateTime);
}

String formatDisplayDate(DateTime date) {
  return DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(date);
}

String truncateDescription(String description, [int maxLength = 120]) {
  if (description.isEmpty) return 'Aucune description disponible';
  return description.length > maxLength 
      ? '${description.substring(0, maxLength)}...' 
      : description;
}