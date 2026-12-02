
import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/branches/constants/branch_colors.dart';
import 'package:gov_ease/features/branches/models/branch_model.dart';

class QueueStatusBadge extends StatelessWidget {
  final QueueStatus status;
  final int waitingCount;

  const QueueStatusBadge({
    super.key,
    required this.status,
    required this.waitingCount,
  });

  @override
  Widget build(BuildContext context) {
    Color back;
    Color fore;
    String label;

    switch (status) {
      case QueueStatus.normal:
        back = AppColors.backSuccess;
        fore = AppColors.textSuccess;
        label = '$waitingCount في الانتظار';
        break;

      case QueueStatus.busy:
        back = AppColors.backWarning;
        fore = AppColors.textWarning;
        label = '$waitingCount في الانتظار';
        break;

      case QueueStatus.paused:
        back = BranchColors.backNeutral;
        fore = BranchColors.textNeutral;
        label = 'الطابور متوقف';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: back,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: fore,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: fore,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
