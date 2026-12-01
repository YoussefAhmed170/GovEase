class AppDateFormatter {
  static const List<String> _weekdays = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const List<String> _months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  // Example: الاثنين، 26 أكتوبر
  static String weekdayDayMonth(DateTime d) {
    return '${_weekdays[d.weekday - 1]}، ${d.day} ${_months[d.month - 1]}';
  }

  // Example: 12 أكتوبر 2026
  static String dayMonthYear(DateTime d) {
    return '${d.day} ${_months[d.month - 1]} ${d.year}';
  }

  // Example: 9:12 ص
  static String time(DateTime d) {
    final hour12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final minute = d.minute.toString().padLeft(2, '0');
    final period = d.hour < 12 ? 'ص' : 'م';
    return '$hour12:$minute $period';
  }

  // Example: الخميس
  static String weekdayName(DateTime d) => _weekdays[d.weekday - 1];

  // Example: أكتوبر
  static String monthName(DateTime d) => _months[d.month - 1];
}
