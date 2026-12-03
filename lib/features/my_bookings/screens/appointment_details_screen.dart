import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/booking/models/appointment_model.dart';
import 'package:gov_ease/main_layout_screen.dart';
import '../services/my_bookings_service.dart';
import '../widgets/appointment_info_card.dart';
import '../widgets/branch_location_card.dart';
import '../widgets/bring_documents_card.dart';
import 'reschedule_screen.dart';

class AppointmentDetailsScreen extends StatefulWidget {
  final AppointmentModel appointment;

  const AppointmentDetailsScreen({super.key, required this.appointment});

  @override
  State<AppointmentDetailsScreen> createState() =>
      _AppointmentDetailsScreenState();
}

class _AppointmentDetailsScreenState extends State<AppointmentDetailsScreen> {
  final MyBookingsService _service = MyBookingsService();

  String? _address;
  bool _addressFailed = false;
  List<String> _documents = [];
  bool _isCancelling = false;

  AppointmentModel get appointment => widget.appointment;

  bool get _isUpcoming => appointment.status == 'confirmed';

  String get _addressText {
    if (_addressFailed) return 'تعذر تحميل عنوان الفرع';
    return _address ?? '...';
  }

  @override
  void initState() {
    super.initState();
    _loadAddress();
    _loadDocuments();
  }

  Future<void> _loadAddress() async {
    try {
      final branch = await _service.getBranch(appointment.branchId);
      if (!mounted) return;
      setState(() {
        _address = branch?.address;
        _addressFailed = branch == null || branch.address.isEmpty;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _addressFailed = true);
    }
  }

  Future<void> _loadDocuments() async {
    try {
      final documents = await _service.getRequiredDocuments(
        appointment.serviceId,
      );
      if (!mounted) return;
      setState(() => _documents = documents);
    } catch (_) {}
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<bool> _confirmCancel() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إلغاء الموعد'),
          content: const Text(
            'هل أنت متأكد من إلغاء الموعد؟ لا يمكن التراجع عن هذا الإجراء.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('تراجع'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('تأكيد الإلغاء'),
            ),
          ],
        ),
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _cancel() async {
    if (_isCancelling) return;
    if (!await _confirmCancel()) return;
    if (!mounted || _isCancelling) return;

    setState(() => _isCancelling = true);

    try {
      await _service.cancelAppointment(appointment.id);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const MainLayoutScreen(initialIndex: 1),
        ),
        (route) => false,
      );
    } on MyBookingsException catch (e) {
      if (!mounted) return;
      setState(() => _isCancelling = false);
      _showMessage(e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isCancelling = false);
      _showMessage('تعذر إلغاء الحجز، حاول مرة أخرى');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: const Text(
            'تفاصيل الموعد',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              AppointmentInfoCard(appointment: appointment),
              const SizedBox(height: 16),
              BranchLocationCard(address: _addressText),
              const SizedBox(height: 16),
              if (_isUpcoming) ...[
                if (_documents.isNotEmpty) ...[
                  BringDocumentsCard(documents: _documents),
                  const SizedBox(height: 16),
                ],
                const Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: AppColors.textHint,
                    ),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'يمكن الإلغاء أو إعادة الجدولة حتى 24 ساعة قبل الموعد.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textHint,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isCancelling ? null : _cancel,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: Color(0xFFFECACA)),
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _isCancelling
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColors.error,
                                ),
                              )
                            : const Text(
                                'إلغاء الموعد',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isCancelling
                            ? null
                            : () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => RescheduleScreen(
                                    appointment: appointment,
                                  ),
                                ),
                              ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.iconBackground,
                          foregroundColor: AppColors.textPrimary,
                          elevation: 0,
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'إعادة الجدولة',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
