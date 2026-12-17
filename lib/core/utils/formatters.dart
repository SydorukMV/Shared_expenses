const _nbsp = '\u00A0';
const _currency = '\u00A0грн';

const _monthsGenitive = [
  'січня',
  'лютого',
  'березня',
  'квітня',
  'травня',
  'червня',
  'липня',
  'серпня',
  'вересня',
  'жовтня',
  'листопада',
  'грудня',
];

String formatMoney(int kopecks, {bool signed = false}) {
  final hryvnias = (kopecks.abs() ~/ 100).toString();
  final rest = kopecks.abs() % 100;
  final buffer = StringBuffer();
  for (var i = 0; i < hryvnias.length; i++) {
    if (i > 0 && (hryvnias.length - i) % 3 == 0) buffer.write(_nbsp);
    buffer.write(hryvnias[i]);
  }
  if (rest != 0) buffer.write(',${rest.toString().padLeft(2, '0')}');
  final sign = kopecks < 0 ? '−' : (signed && kopecks > 0 ? '+' : '');
  return '$sign$buffer$_currency';
}

String formatMoneyInput(int kopecks) {
  final rest = kopecks % 100;
  final hryvnias = kopecks ~/ 100;
  return rest == 0
      ? '$hryvnias'
      : '$hryvnias,${rest.toString().padLeft(2, '0')}';
}

int? parseMoney(String text) {
  final normalized = text
      .replaceAll(RegExp(r'[\s\u00A0]'), '')
      .replaceAll(',', '.');
  if (!RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(normalized)) return null;
  return (double.parse(normalized) * 100).round();
}

String formatShortDate(DateTime date) {
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  return '$day.$month';
}

String formatDate(DateTime date) => '${formatShortDate(date)}.${date.year}';

String formatDayMonth(DateTime date) =>
    '${date.day} ${_monthsGenitive[date.month - 1]}';

String formatDayHeader(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  final difference = today.difference(day).inDays;
  if (difference == 0) return 'Сьогодні';
  if (difference == 1) return 'Вчора';
  if (date.year != now.year) return '${formatDayMonth(date)} ${date.year}';
  return formatDayMonth(date);
}

String pluralize(int count, String one, String few, String many) {
  final mod10 = count % 10;
  final mod100 = count % 100;
  if (mod10 == 1 && mod100 != 11) return one;
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) return few;
  return many;
}

String formatMembers(int count) =>
    '$count ${pluralize(count, 'учасник', 'учасники', 'учасників')}';

String formatExpenses(int count) =>
    '$count ${pluralize(count, 'витрата', 'витрати', 'витрат')}';
