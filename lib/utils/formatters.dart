import 'package:intl/intl.dart';

final _currency = NumberFormat.currency(locale: 'it_IT', symbol: '€');
final _date = DateFormat('dd/MM/yyyy', 'it_IT');

String formatCurrency(double value) => _currency.format(value);
String formatDate(DateTime d) => _date.format(d);

const monthNames = [
  'Gennaio',
  'Febbraio',
  'Marzo',
  'Aprile',
  'Maggio',
  'Giugno',
  'Luglio',
  'Agosto',
  'Settembre',
  'Ottobre',
  'Novembre',
  'Dicembre',
];

const monthShort = [
  'Gen',
  'Feb',
  'Mar',
  'Apr',
  'Mag',
  'Giu',
  'Lug',
  'Ago',
  'Set',
  'Ott',
  'Nov',
  'Dic',
];

String monthName(int m) => monthNames[m - 1];
String monthShortName(int m) => monthShort[m - 1];
