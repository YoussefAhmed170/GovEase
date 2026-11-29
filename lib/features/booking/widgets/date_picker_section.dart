import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';

class DatePickerSection extends StatefulWidget {
  final DateTime firstDate;
  final DateTime lastDate;
  final DateTime? selectedDate;
  final bool Function(DateTime date) isDayAvailable;
  final ValueChanged<DateTime> onDateSelected;

  const DatePickerSection({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.selectedDate,
    required this.isDayAvailable,
    required this.onDateSelected,
  });

  @override
  State<DatePickerSection> createState() => _DatePickerSectionState();
}

class _DatePickerSectionState extends State<DatePickerSection> {
  static const List<String> _monthNames = [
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

  static const List<String> _weekdayNames = [
    'سبت',
    'أحد',
    'اثنين',
    'ثلاثاء',
    'أربعاء',
    'خميس',
    'جمعة',
  ];

  late int _year;
  late int _month;

  @override
  void initState() {
    super.initState();
    final start = widget.selectedDate ?? widget.firstDate;
    _year = start.year;
    _month = start.month;
  }

  bool _sameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  bool _inRange(DateTime date) {
    final first = DateTime(
      widget.firstDate.year,
      widget.firstDate.month,
      widget.firstDate.day,
    );
    final last = DateTime(
      widget.lastDate.year,
      widget.lastDate.month,
      widget.lastDate.day,
    );
    return !date.isBefore(first) && !date.isAfter(last);
  }

  int _minMonthFor(int year) {
    return year == widget.firstDate.year ? widget.firstDate.month : 1;
  }

  int _maxMonthFor(int year) {
    return year == widget.lastDate.year ? widget.lastDate.month : 12;
  }

  bool get _canGoPrevious {
    return DateTime(
      _year,
      _month,
    ).isAfter(DateTime(widget.firstDate.year, widget.firstDate.month));
  }

  bool get _canGoNext {
    return DateTime(
      _year,
      _month,
    ).isBefore(DateTime(widget.lastDate.year, widget.lastDate.month));
  }

  void _goTo(int year, int month) {
    final clamped = month.clamp(_minMonthFor(year), _maxMonthFor(year)).toInt();
    setState(() {
      _year = year;
      _month = clamped;
    });
  }

  void _previousMonth() {
    if (_month == 1) {
      _goTo(_year - 1, 12);
    } else {
      _goTo(_year, _month - 1);
    }
  }

  void _nextMonth() {
    if (_month == 12) {
      _goTo(_year + 1, 1);
    } else {
      _goTo(_year, _month + 1);
    }
  }

  List<List<DateTime?>> _buildWeeks() {
    final daysInMonth = DateUtils.getDaysInMonth(_year, _month);
    final leading = (DateTime(_year, _month, 1).weekday + 1) % 7;
    final cells = <DateTime?>[
      for (var i = 0; i < leading; i++) null,
      for (var d = 1; d <= daysInMonth; d++) DateTime(_year, _month, d),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    return [for (var i = 0; i < cells.length; i += 7) cells.sublist(i, i + 7)];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _buildHeader(context),
          const SizedBox(height: 12),
          _buildWeekdayRow(),
          const SizedBox(height: 6),
          for (final week in _buildWeeks())
            Row(children: [for (final date in week) _buildDayCell(date)]),
          const SizedBox(height: 12),
          _buildLegend(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final years = List<int>.generate(
      widget.lastDate.year - widget.firstDate.year + 1,
      (i) => widget.firstDate.year + i,
    );
    final months = [
      for (var m = _minMonthFor(_year); m <= _maxMonthFor(_year); m++) m,
    ];
    final textStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w500,
      color: AppColors.textPrimary,
    );

    return Row(
      children: [
        IconButton(
          onPressed: _canGoPrevious ? _previousMonth : null,
          icon: const Icon(Icons.chevron_right),
          color: AppColors.textPrimary,
          disabledColor: AppColors.border,
        ),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _month,
                  isDense: true,
                  style: textStyle,
                  icon: const Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.textHint,
                  ),
                  items: [
                    for (final m in months)
                      DropdownMenuItem(
                        value: m,
                        child: Text(_monthNames[m - 1]),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) _goTo(_year, v);
                  },
                ),
              ),
              const SizedBox(width: 16),
              DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _year,
                  isDense: true,
                  style: textStyle,
                  icon: const Icon(
                    Icons.keyboard_arrow_down,
                    color: AppColors.textHint,
                  ),
                  items: [
                    for (final y in years)
                      DropdownMenuItem(value: y, child: Text('$y')),
                  ],
                  onChanged: (v) {
                    if (v != null) _goTo(v, _month);
                  },
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: _canGoNext ? _nextMonth : null,
          icon: const Icon(Icons.chevron_left),
          color: AppColors.textPrimary,
          disabledColor: AppColors.border,
        ),
      ],
    );
  }

  Widget _buildWeekdayRow() {
    return Row(
      children: [
        for (final name in _weekdayNames)
          Expanded(
            child: Center(
              child: Text(
                name,
                style: const TextStyle(fontSize: 11, color: AppColors.textHint),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDayCell(DateTime? date) {
    if (date == null) {
      return const Expanded(child: SizedBox());
    }

    final bool inRange = _inRange(date);
    final bool available = inRange && widget.isDayAvailable(date);
    final bool selected =
        widget.selectedDate != null && _sameDay(date, widget.selectedDate!);

    Color background = Colors.transparent;
    Color borderColor = Colors.transparent;
    Color textColor = AppColors.border;

    if (selected) {
      background = AppColors.actionBlue;
      borderColor = AppColors.actionBlue;
      textColor = AppColors.surface;
    } else if (available) {
      background = AppColors.surface;
      borderColor = AppColors.border;
      textColor = AppColors.textPrimary;
    } else if (inRange) {
      background = AppColors.iconBackground;
    }

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: AspectRatio(
          aspectRatio: 1,
          child: GestureDetector(
            onTap: available ? () => widget.onDateSelected(date) : null,
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: background,
                shape: BoxShape.circle,
                border: Border.all(color: borderColor),
              ),
              child: Text(
                '${date.day}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: textColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _legendItem('متاح', AppColors.surface, AppColors.border),
        const SizedBox(width: 16),
        _legendItem('مختار', AppColors.actionBlue, AppColors.actionBlue),
        const SizedBox(width: 16),
        _legendItem(
          'مكتمل الحجز',
          AppColors.iconBackground,
          Colors.transparent,
        ),
      ],
    );
  }

  Widget _legendItem(String label, Color fill, Color border) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: fill,
            shape: BoxShape.circle,
            border: Border.all(color: border),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textHint),
        ),
      ],
    );
  }
}
