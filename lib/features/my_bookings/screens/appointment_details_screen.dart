import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/booking/models/appointment_model.dart';
import '../services/my_bookings_service.dart';
import '../widgets/appointment_info_card.dart';
import '../widgets/branch_location_card.dart';
import '../widgets/bring_documents_card.dart';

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
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: Color(0xFFFECACA)),
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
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
                        onPressed: () {},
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
