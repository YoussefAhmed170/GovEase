import 'package:flutter/material.dart';

class HomeCategory {
  final String title;
  final IconData icon;

  const HomeCategory(this.title, this.icon);
}

const List<HomeCategory> homeCategories = [
  HomeCategory('الأحوال المدنية', Icons.people_outline_rounded),
  HomeCategory('وثائق الهوية', Icons.badge_outlined),
  HomeCategory('المرور والمركبات', Icons.directions_car_outlined),
  HomeCategory('العقار والتوثيق', Icons.description_outlined),
  HomeCategory('الضرائب والتأمين', Icons.receipt_outlined),
  HomeCategory('الخدمات البلدية', Icons.account_balance_outlined),
];

const List<String> homePopularServiceNames = [
  'تجديد البطاقة الشخصية',
  'إصدار جواز سفر',
  'استخراج شهادة ميلاد',
];

const List<String> homeWeekdays = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

const List<String> homeMonths = [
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
