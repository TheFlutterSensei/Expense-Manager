import 'package:intl/intl.dart';

String formatDate(DateTime date) {
  return DateFormat('dd MMM, y').format(date);
}

String formatTime(DateTime time) {
  return DateFormat('hh:mm a').format(time);
}
