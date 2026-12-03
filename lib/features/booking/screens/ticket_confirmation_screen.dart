import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/my_bookings/screens/ticket_tracking_screen.dart';
import 'package:gov_ease/main_layout_screen.dart';
import '../models/ticket_model.dart';

class TicketConfirmationScreen extends StatelessWidget {
  final TicketModel ticket;
  final String noticeText;

  const TicketConfirmationScreen({
    super.key,
    required this.ticket,
    required this.noticeText,
  });

  static const List<String> _weekdayNames = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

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

  String get _formattedDate {
    final d = ticket.createdAt;
    return '${_weekdayNames[d.weekday - 1]}، ${d.day} ${_monthNames[d.month - 1]}';
  }

  void _openMainTab(BuildContext context, int index) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => MainLayoutScreen(initialIndex: index)),
      (route) => false,
    );
  }

  void _trackTicket(BuildContext context) {
    final navigator = Navigator.of(context);
    _openMainTab(context, 1);
    navigator.push(
      MaterialPageRoute(builder: (_) => TicketTrackingScreen(ticket: ticket)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IconButton(
                    onPressed: () => _openMainTab(context, 3),
                    icon: const Icon(Icons.close),
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      color: AppColors.textSuccess,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      size: 34,
                      color: AppColors.surface,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'تم حجز تذكرتك',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'أنت الآن في طابور اليوم',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: AppColors.textHint),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        'رقم التذكرة',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textHint,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        ticket.referenceCode,
                        style: const TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Divider(color: AppColors.border, height: 1),
                      const SizedBox(height: 12),
                      _DetailRow(label: 'الخدمة', value: ticket.serviceName),
                      _DetailRow(label: 'الفرع', value: ticket.branchName),
                      _DetailRow(label: 'التاريخ', value: _formattedDate),
                      _DetailRow(
                        label: 'أمامك الآن',
                        value: '${ticket.peopleAhead} أشخاص',
                      ),
                      _DetailRow(
                        label: 'الانتظار التقديري',
                        value: '≈ ${ticket.estimatedWaitMinutes} دقيقة',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.notifications_none,
                        size: 20,
                        color: AppColors.actionBlue,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          noticeText,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.6,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () => _trackTicket(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.actionBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'تتبع تذكرتي',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => _openMainTab(context, 1),
                  child: const Text(
                    'عرض حجوزاتي',
                    style: TextStyle(color: AppColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.textHint),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
