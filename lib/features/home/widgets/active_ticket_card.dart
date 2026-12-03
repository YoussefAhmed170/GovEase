import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/booking/models/ticket_model.dart';

class ActiveTicketCard extends StatelessWidget {
  final TicketModel ticket;
  final VoidCallback onTap;

  const ActiveTicketCard({super.key, required this.ticket, required this.onTap});

  String get _statusLabel {
    switch (ticket.status) {
      case 'called':
        return 'حان دورك';
      case 'inService':
        return 'قيد الخدمة';
      default:
        return 'في الانتظار';
    }
  }

  @override
  Widget build(BuildContext context) {
    const light = TextStyle(fontSize: 12, color: Color(0xFFCBD5E1));

    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(child: Text('تذكرتك النشطة', style: light)),
                  Container(
                    width: 7,
                    height: 7,
                    decoration: const BoxDecoration(
                      color: AppColors.accentTeal,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _statusLabel,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.accentTeal,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      ticket.referenceCode,
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const Text(
                    'تتبّع',
                    style: TextStyle(fontSize: 13, color: Colors.white),
                  ),
                  const Icon(
                    Icons.chevron_left_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ],
              ),
              Text(
                '${ticket.serviceName} · ${ticket.branchName}',
                style: light,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Divider(height: 1, color: Color(0x33FFFFFF)),
              ),
              IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      child: _Stat(
                        label: 'أمامك',
                        value: '${ticket.peopleAhead}',
                        unit: 'أشخاص',
                      ),
                    ),
                    const VerticalDivider(width: 24, color: Color(0x33FFFFFF)),
                    Expanded(
                      child: _Stat(
                        label: 'الانتظار التقديري',
                        value: '≈${ticket.estimatedWaitMinutes}',
                        unit: 'دقيقة',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final String unit;

  const _Stat({required this.label, required this.value, required this.unit});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Color(0xFFCBD5E1)),
        ),
        const SizedBox(height: 4),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '$value ',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextSpan(text: unit, style: const TextStyle(fontSize: 14)),
            ],
          ),
          style: const TextStyle(color: Colors.white),
        ),
      ],
    );
  }
}
