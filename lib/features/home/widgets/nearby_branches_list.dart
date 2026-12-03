import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/branches/models/branch_model.dart';

class NearbyBranchesList extends StatelessWidget {
  final List<Branch> branches;
  final ValueChanged<Branch> onTap;

  const NearbyBranchesList({
    super.key,
    required this.branches,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.6)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < branches.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                color: AppColors.border.withValues(alpha: 0.6),
              ),
            _BranchRow(branch: branches[i], onTap: () => onTap(branches[i])),
          ],
        ],
      ),
    );
  }
}

class _BranchRow extends StatelessWidget {
  final Branch branch;
  final VoidCallback onTap;

  const _BranchRow({required this.branch, required this.onTap});

  String get _hours {
    if (!branch.isOpen) return 'مغلق الآن';
    final parts = branch.workingHours.split(RegExp(r'[–-]'));
    if (parts.length < 2) return branch.workingHours;
    return 'يغلق ${parts.last.trim()}';
  }

  @override
  Widget build(BuildContext context) {
    final details = [
      '${branch.distanceKm} كم',
      if (_hours.isNotEmpty) _hours,
    ].join(' · ');

    final String badgeText;
    final Color badgeBack;
    final Color badgeFore;
    if (!branch.isOpen) {
      badgeText = 'مغلق';
      badgeBack = AppColors.backNeutral;
      badgeFore = AppColors.textHint;
    } else if (branch.isQueuePaused) {
      badgeText = 'متوقف مؤقتاً';
      badgeBack = AppColors.backWarning;
      badgeFore = AppColors.textWarning;
    } else {
      badgeText = '${branch.waitingCount} في الانتظار';
      badgeBack = AppColors.backSuccess;
      badgeFore = AppColors.textSuccess;
    }

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.iconBackground,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.location_on_outlined,
                size: 22,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    branch.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    details,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textHint,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: badgeBack,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: badgeFore,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    badgeText,
                    style: TextStyle(fontSize: 11, color: badgeFore),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
