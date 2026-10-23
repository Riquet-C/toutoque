import 'package:intl/intl.dart';

String formatShortDate(DateTime date, {String locale = 'fr_FR'}) =>
    DateFormat.yMd(locale).format(date);
