
import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/branches/constants/branch_colors.dart';
import 'package:gov_ease/features/branches/models/branch_model.dart';
import 'package:gov_ease/features/branches/data/branch_service.dart';
import 'package:gov_ease/features/branches/widgets/static_map_view.dart';
import '../../booking/screens/booking_screen.dart';

import 'package:gov_ease/features/services/data/services_repository.dart';
import 'package:gov_ease/features/services/models/service_model.dart';
import 'package:gov_ease/features/services/screens/service_details_screen.dart';

class BranchDetailsScreen extends StatefulWidget {
  final Branch branch;
  final ServiceModel? service;

  const BranchDetailsScreen({
    super.key,
    required this.branch,
    this.service,
  });

  @override
  State<BranchDetailsScreen> createState() =>
      _BranchDetailsScreenState();
}

class _BranchDetailsScreenState extends State<BranchDetailsScreen> {
  final BranchService _branchService = BranchService();

  late Future<(Branch?, List<ServiceModel>)> _detailsFuture;

  @override
  void initState() {
    super.initState();
    _detailsFuture = _loadDetails();
  }

  Future<(Branch?, List<ServiceModel>)> _loadDetails() async {
    final results = await Future.wait<Object?>([
      _branchService.getBranch(widget.branch.id),
      ServicesRepository().getServices(),
    ]);

    return (results[0] as Branch?, results[1] as List<ServiceModel>);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<(Branch?, List<ServiceModel>)>(
      future: _detailsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError || snapshot.data?.$1 == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: const Text('تفاصيل الفرع'),
              backgroundColor: AppColors.background,
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'تعذر تحميل بيانات الفرع',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _detailsFuture = _loadDetails();
                        });
                      },
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final branch = snapshot.data!.$1!;

        return _BranchDetailsContent(
          branch: branch,
          service: widget.service,
          branchServices: snapshot.data!.$2
              .where(
                (service) => branch.availableServiceIds.contains(service.id),
              )
              .toList(),
        );
      },
    );
  }
}

class _BranchDetailsContent extends StatelessWidget {
  final Branch branch;
  final ServiceModel? service;
  final List<ServiceModel> branchServices;

  const _BranchDetailsContent({
    required this.branch,
    required this.service,
    required this.branchServices,
  });

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.right,
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.textPrimary,
          elevation: 0,
          scrolledUnderElevation: 0,
          title: const Text(
            'تفاصيل الفرع',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            StaticMapView(
              branches: [branch],
              selectedId: branch.id,
              height: 170,
              isPreview: true,
            ),

            const SizedBox(height: 16),

            Text(
              branch.name,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: AppColors.textHint,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${branch.address} · '
                    '${branch.distanceKm.toStringAsFixed(1)} كم منك',
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: AppColors.textHint,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            _OpenStatus(isOpen: branch.isOpen),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    icon: Icons.near_me_outlined,
                    label: 'الاتجاهات',
                    onTap: () {
                      _showMessage(
                        context,
                        'الاتجاهات: ميزة توضيحية',
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionButton(
                    icon: Icons.phone_outlined,
                    label: 'اتصال',
                    onTap: () {
                      _showMessage(
                        context,
                        'الاتصال: ميزة توضيحية',
                      );
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            _QueueCard(branch: branch),

            const SizedBox(height: 20),

            const _SectionTitle(
              title: 'ساعات العمل',
              icon: Icons.access_time,
            ),

            const SizedBox(height: 10),

            _HoursCard(branch: branch),

            const SizedBox(height: 12),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final facility in branch.facilities)
                  _FacilityChip(label: facility),
              ],
            ),

            const SizedBox(height: 20),

            _SectionTitle(
              title: 'الخدمات المتاحة (${branchServices.length})',
            ),

            const SizedBox(height: 10),

            _ServicesCard(
              services: branchServices,
              onServiceTap: (service) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ServiceDetailsScreen(
                      service: service,
                    ),
                  ),
                );
              },
            ),
          ],
        ),

        bottomNavigationBar: SafeArea(
          child: Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(
                  color: BranchColors.softBorder,
                ),
              ),
            ),
            child: ElevatedButton(
              onPressed: branch.isQueuePaused
                  ? null
                  : () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BookingScreen(
                            service: service,
                            branch: branch,
                          ),
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.actionBlue,
                foregroundColor: Colors.white,
                disabledBackgroundColor: BranchColors.backNeutral,
                disabledForegroundColor: BranchColors.textNeutral,
                elevation: 0,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                branch.isQueuePaused
                    ? 'الطابور متوقف حالياً'
                    : 'احجز في هذا الفرع',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

IconData _facilityIcon(String name) {
  if (name.contains('مواقف')) return Icons.local_parking;
  if (name.contains('إعاقة')) return Icons.accessible;
  if (name.contains('مكي')) return Icons.ac_unit;

  return Icons.check_circle_outline;
}

IconData _serviceIcon(String name) {
  if (name.contains('بطاقة')) return Icons.badge_outlined;
  if (name.contains('جواز')) return Icons.flight;
  if (name.contains('ميلاد')) return Icons.child_care;
  if (name.contains('زواج')) return Icons.favorite_border;
  if (name.contains('وكالة')) return Icons.approval;
  if (name.contains('ضريب')) return Icons.receipt_long_outlined;
  if (name.contains('رخصة')) return Icons.directions_car_outlined;
  if (name.contains('مركبة')) return Icons.vpn_key_outlined;
  if (name.contains('سند')) return Icons.home_outlined;
  if (name.contains('تأميني')) return Icons.verified_user_outlined;

  return Icons.description_outlined;
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: BranchColors.softBorder,
    ),
  );
}

class _OpenStatus extends StatelessWidget {
  final bool isOpen;

  const _OpenStatus({
    required this.isOpen,
  });

  @override
  Widget build(BuildContext context) {
    final color = isOpen
        ? AppColors.textSuccess
        : AppColors.error;

    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          isOpen ? 'مفتوح الآن' : 'مغلق الآن',
          textAlign: TextAlign.right,
          style: TextStyle(
            color: color,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.primary,
        side: const BorderSide(
          color: BranchColors.softBorder,
        ),
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final IconData? icon;

  const _SectionTitle({
    required this.title,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(
            icon!,
            size: 18,
            color: AppColors.primary,
          ),
          const SizedBox(width: 6),
        ],
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _QueueCard extends StatelessWidget {
  final Branch branch;

  const _QueueCard({
    required this.branch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'حالة طابور اليوم',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),

          const Divider(
            height: 1,
            color: BranchColors.softBorder,
          ),

          if (branch.isQueuePaused)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.pause_circle_outline,
                    color: BranchColors.textNeutral,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'الطابور متوقف حالياً في هذا الفرع',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: BranchColors.textNeutral,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _QueueCell(
                      label: 'في الانتظار',
                      value: '${branch.waitingCount}',
                      unit: 'شخص',
                    ),
                  ),

                  const VerticalDivider(
                    width: 1,
                    color: BranchColors.softBorder,
                  ),

                  Expanded(
                    child: _QueueCell(
                      label: 'متوسط الانتظار (تقديري)',
                      value: '≈ ${branch.estimatedWaitMinutes}',
                      unit: 'دقيقة',
                    ),
                  ),
                ],
              ),
            ),

          const Divider(
            height: 1,
            color: BranchColors.softBorder,
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Text(
              'استقبال تذاكر الطابور حتى ${branch.ticketCutoff}',
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.textHint,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QueueCell extends StatelessWidget {
  final String label;
  final String value;
  final String unit;

  const _QueueCell({
    required this.label,
    required this.value,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppColors.textHint,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),

          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                unit,
                style: const TextStyle(
                  color: AppColors.textHint,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HoursCard extends StatelessWidget {
  final Branch branch;

  const _HoursCard({
    required this.branch,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration(),
      child: Column(
        children: [
          _HoursRow(
            label: branch.workingDays,
            value: branch.workingHours,
          ),

          const Divider(
            height: 1,
            color: BranchColors.softBorder,
          ),

          _HoursRow(
            label: branch.closedDays,
            value: 'مغلق',
            muted: true,
          ),
        ],
      ),
    );
  }
}

class _HoursRow extends StatelessWidget {
  final String label;
  final String value;
  final bool muted;

  const _HoursRow({
    required this.label,
    required this.value,
    this.muted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: AppColors.textHint,
                fontSize: 13,
              ),
            ),
          ),
          Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              color: muted
                  ? AppColors.textHint
                  : AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _FacilityChip extends StatelessWidget {
  final String label;

  const _FacilityChip({
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: AppColors.iconBackground,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _facilityIcon(label),
            size: 16,
            color: AppColors.primary,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            textAlign: TextAlign.right,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ServicesCard extends StatelessWidget {
  final List<ServiceModel> services;
  final Function(ServiceModel) onServiceTap;

  const _ServicesCard({
    required this.services,
    required this.onServiceTap,
  });

  @override
  Widget build(BuildContext context) {
    if (services.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: _cardDecoration(),
        child: const Column(
          children: [
            Icon(
              Icons.info_outline,
              size: 30,
              color: AppColors.textHint,
            ),
            SizedBox(height: 8),
            Text(
              'لا توجد خدمات متاحة في هذا الفرع حالياً',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textHint,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: _cardDecoration(),
      child: Column(
        children: [
          for (int i = 0; i < services.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 1,
                color: BranchColors.softBorder,
              ),

            InkWell(
              onTap: () => onServiceTap(services[i]),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.iconBackground,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Image.asset(
                        services[i].iconPath,
                        width: 44,
                        height: 44,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                        isAntiAlias: true,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            _serviceIcon(services[i].name),
                            size: 28,
                            color: AppColors.primary,
                          );
                        },
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            services[i].name,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'الرسوم: ${services[i].fee} جنيه',
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              color: AppColors.textHint,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: AppColors.textHint,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
