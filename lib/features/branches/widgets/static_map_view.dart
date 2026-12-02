
import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/branches/constants/branch_colors.dart';
import 'package:gov_ease/features/branches/models/branch_model.dart';

class StaticMapView extends StatelessWidget {
  final List<Branch> branches;
  final String selectedId;
  final double height;
  final bool isPreview;
  final ValueChanged<Branch>? onPinTap;

  const StaticMapView({
    super.key,
    required this.branches,
    required this.selectedId,
    this.height = 340,
    this.isPreview = false,
    this.onPinTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: BranchColors.mapBack,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(
              painter: _MapPainter(),
            ),
          ),
          for (final branch in branches)
            Positioned(
              left: branch.mapX * (MediaQuery.of(context).size.width - 64),
              top: branch.mapY * height,
              child: GestureDetector(
                onTap: onPinTap == null
                    ? null
                    : () => onPinTap!(branch),
                child: Icon(
                  Icons.location_on,
                  size: branch.id == selectedId ? 38 : 30,
                  color: branch.id == selectedId
                      ? AppColors.primary
                      : branch.isQueuePaused
                          ? BranchColors.pinPaused
                          : AppColors.secondary,
                ),
              ),
            ),
          const Positioned(
            bottom: 10,
            right: 12,
            child: Text(
              'خريطة توضيحية · مواقع افتراضية',
              style: TextStyle(
                color: AppColors.textHint,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  const _MapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = BranchColors.mapRoad
      ..strokeWidth = 13
      ..style = PaintingStyle.stroke;

    final parkPaint = Paint()
      ..color = BranchColors.mapPark;

    final riverPaint = Paint()
      ..color = BranchColors.mapRiver;

    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.08,
        size.height * 0.12,
        size.width * 0.22,
        size.height * 0.20,
      ),
      parkPaint,
    );

    canvas.drawRect(
      Rect.fromLTWH(
        size.width * 0.68,
        size.height * 0.55,
        size.width * 0.22,
        size.height * 0.25,
      ),
      parkPaint,
    );

    final river = Path()
      ..moveTo(0, size.height * 0.82)
      ..quadraticBezierTo(
        size.width * 0.4,
        size.height * 0.65,
        size.width,
        size.height * 0.9,
      );

    canvas.drawPath(
      river,
      Paint()
        ..color = riverPaint.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22,
    );

    final road1 = Path()
      ..moveTo(0, size.height * 0.35)
      ..lineTo(size.width, size.height * 0.35);

    final road2 = Path()
      ..moveTo(size.width * 0.48, 0)
      ..lineTo(size.width * 0.48, size.height);

    canvas.drawPath(road1, roadPaint);
    canvas.drawPath(road2, roadPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
