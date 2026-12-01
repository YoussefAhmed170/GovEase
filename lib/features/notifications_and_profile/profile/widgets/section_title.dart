import 'package:flutter/material.dart';
import 'package:gov_ease/core/constants/app_colors.dart';

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8, right: 4),
      child: Text(
        text,
        style: const TextStyle(fontSize: 14, color: AppColors.textHint),
      ),
    );
  }
}
