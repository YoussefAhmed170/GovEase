import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/branches/constants/branch_colors.dart';
import 'package:gov_ease/features/branches/models/branch_model.dart';

/// خريطة توضيحية ثابتة (مرسومة بالكود) بدبابيس للفروع.
/// مش خريطة حقيقية، ممكن نستبدلها بـ Google Maps بعدين من غير ما نغير باقي الشاشات.
class StaticMapView extends StatelessWidget {
  final List<Branch> branches;
  final String? selectedId;
  final ValueChanged<Branch>? onPinTap;
  final double height;

  /// true = وضع المعاينة في شاشة التفاصيل (فرع واحد في النص من غير موقع المستخدم)
  final bool isPreview;

  const StaticMapView({
    super.key,
    required this.branches,
    this.selectedId,
    this.onPinTap,
    this.height = 320,
    this.isPreview = false,
  });

  static const double _pinSize = 40;
  static const double _stemHeight = 10;
  static const double _labelWidth = 170;

  /// نقطة طرف الدبوس (المكان اللي بيشاور عليه)
  Offset _tip(Branch b, double w, double h) {
    if (isPreview) return Offset(w * 0.5, h * 0.8);
    return Offset(b.mapX * w, b.mapY * h);
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;

            Branch? selected;
            for (final b in branches) {
              if (b.id == selectedId) selected = b;
            }

            // الدبوس المختار يترسم فوق الباقي
            final ordered = [
              ...branches.where((b) => b.id != selectedId),
              ...branches.where((b) => b.id == selectedId),
            ];

            return Stack(
              children: [
                const Positioned.fill(
                  child: CustomPaint(painter: _MapPainter()),
                ),
                if (!isPreview)
                  Positioned(
                    left: w * 0.42 - 14,
                    top: h * 0.56 - 14,
                    child: const _UserDot(),
                  ),
                for (final b in ordered) _buildPin(b, w, h),
                if (selected != null) _buildLabel(selected, w, h),
                PositionedDirectional(
                  end: 12,
                  bottom: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(230),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'خريطة توضيحية · مواقع افتراضية',
                      style: TextStyle(color: AppColors.textHint, fontSize: 10),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPin(Branch b, double w, double h) {
    final tip = _tip(b, w, h);
    final isSelected = b.id == selectedId;
    final Color color = isSelected
        ? AppColors.secondary
        : (b.queueStatus == QueueStatus.paused
              ? BranchColors.pinPaused
              : AppColors.primary);

    return Positioned(
      left: tip.dx - _pinSize / 2,
      top: tip.dy - (_pinSize + _stemHeight),
      child: GestureDetector(
        onTap: onPinTap == null ? null : () => onPinTap!(b),
        child: _MapPin(color: color, size: _pinSize, stemHeight: _stemHeight),
      ),
    );
  }

  Widget _buildLabel(Branch b, double w, double h) {
    final tip = _tip(b, w, h);
    final pinTop = tip.dy - (_pinSize + _stemHeight);

    // لو مفيش مكان فوق الدبوس نحط الاسم تحته
    final bool above = pinTop - 34 >= 4;
    final double top = above ? pinTop - 34 : tip.dy + 6;
    final double left = (tip.dx - _labelWidth / 2)
        .clamp(4.0, w - _labelWidth - 4)
        .toDouble();

    return Positioned(
      left: left,
      top: top,
      width: _labelWidth,
      child: IgnorePointer(
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x26000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              b.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  final Color color;
  final double size;
  final double stemHeight;

  const _MapPin({
    required this.color,
    required this.size,
    required this.stemHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: const Icon(Icons.account_balance, size: 20, color: Colors.white),
        ),
        Container(width: 12, height: stemHeight, color: color),
      ],
    );
  }
}

class _UserDot extends StatelessWidget {
  const _UserDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: AppColors.secondary.withAlpha(51),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          color: AppColors.secondary,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
      ),
    );
  }
}

/// بيرسم خلفية الخريطة: حدائق + نهر + شوارع
class _MapPainter extends CustomPainter {
  const _MapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // الخلفية
    canvas.drawRect(Offset.zero & size, Paint()..color = BranchColors.mapBack);

    // حدائق
    final park = Paint()..color = BranchColors.mapPark;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.08, h * 0.08, w * 0.17, h * 0.11),
        const Radius.circular(10),
      ),
      park,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.55, h * 0.50, w * 0.22, h * 0.13),
        const Radius.circular(10),
      ),
      park,
    );

    // نهر
    final river = Paint()
      ..color = BranchColors.mapRiver
      ..style = PaintingStyle.stroke
      ..strokeWidth = h * 0.075
      ..strokeCap = StrokeCap.round;
    final riverPath = Path()
      ..moveTo(0, h * 0.66)
      ..cubicTo(w * 0.25, h * 0.60, w * 0.45, h * 0.78, w * 0.70, h * 0.70)
      ..cubicTo(w * 0.85, h * 0.65, w * 0.95, h * 0.62, w, h * 0.66);
    canvas.drawPath(riverPath, river);

    // شوارع
    final road = Paint()
      ..color = BranchColors.mapRoad
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    for (final x in const [0.14, 0.37, 0.88]) {
      canvas.drawLine(Offset(w * x, 0), Offset(w * x, h), road);
    }
    for (final y in const [0.20, 0.40, 0.82]) {
      canvas.drawLine(Offset(0, h * y), Offset(w, h * y), road);
    }
    canvas.drawLine(Offset(0, h * 0.90), Offset(w, h * 0.12), road);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
