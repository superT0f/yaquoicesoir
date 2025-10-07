import 'package:intl/intl.dart';

String formatTime(DateTime dateTime) {
  return DateFormat('HH:mm').format(dateTime);
}

String formatDisplayDate(DateTime date) {
  // Temporary fix: use default locale instead of French
  //return DateFormat('EEEE d MMMM yyyy').format(date);
  // Or use a simpler format:
  return DateFormat.yMMMMd().format(date);
}

String truncateDescription(String description, [int maxLength = 120]) {
  if (description.isEmpty) return 'Aucune description disponible';
  return description.length > maxLength 
      ? '${description.substring(0, maxLength)}...' 
      : description;
}