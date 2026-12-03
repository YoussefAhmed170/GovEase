import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gov_ease/core/app_routes.dart';
import 'package:gov_ease/core/constants/app_colors.dart';
import 'package:gov_ease/features/authentication/data/auth_service.dart';
import '../models/profile_model.dart';
import '../widgets/profile_header_card.dart';
import '../widgets/section_title.dart';
import '../widgets/settings_card.dart';
import '../widgets/settings_link.dart';
import '../widgets/settings_toggle_title.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  ProfileModel _profile = _profileFromUser(FirebaseAuth.instance.currentUser);

  static ProfileModel _profileFromUser(User? user) {
    final email = user?.email ?? '';
    final displayName = user?.displayName?.trim() ?? '';
    final emailName = email.contains('@') ? email.split('@').first : email;
    final name = displayName.isNotEmpty
        ? displayName
        : (emailName.isNotEmpty ? emailName : 'مستخدم');
    return ProfileModel(
      name: name,
      email: email,
      memberSince: user?.metadata.creationTime ?? DateTime.now(),
    );
  }

  Future<void> _logout() async {
    try {
      await AuthService().logout();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تسجيل الخروج، حاول مرة أخرى')),
      );
      return;
    }
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 16, top: 8),
                child: Text(
                  'حسابي',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              ProfileHeaderCard(profile: _profile, onEdit: () {}),
              const SectionTitle('الإشعارات'),
              SettingsCard(
                children: [
                  SettingsToggleTile(
                    title: 'اقتراب الدور',
                    subtitle: 'تنبيه عندما يتبقى 3 أشخاص أمامك',
                    value: _profile.queueAlerts,
                    onChanged: (v) => setState(
                      () => _profile = _profile.copyWith(queueAlerts: v),
                    ),
                  ),
                  SettingsToggleTile(
                    title: 'تغيّر حالة التذكرة',
                    subtitle: 'النداء، بدء الخدمة، الاكتمال',
                    value: _profile.ticketAlerts,
                    onChanged: (v) => setState(
                      () => _profile = _profile.copyWith(ticketAlerts: v),
                    ),
                  ),
                  SettingsToggleTile(
                    title: 'تذكير المواعيد',
                    subtitle: 'قبل الموعد بيوم وبساعتين',
                    value: _profile.appointmentReminders,
                    onChanged: (v) => setState(
                      () =>
                          _profile = _profile.copyWith(appointmentReminders: v),
                    ),
                  ),
                ],
              ),
              const SectionTitle('المساعدة والخصوصية'),
              const SettingsCard(
                children: [
                  SettingsLinkTile(
                    icon: Icons.help_outline_rounded,
                    title: 'الأسئلة الشائعة',
                  ),
                  SettingsLinkTile(
                    icon: Icons.mail_outline_rounded,
                    title: 'تواصل مع الدعم',
                    subtitle: 'support@govease.app',
                  ),
                  SettingsLinkTile(
                    icon: Icons.shield_outlined,
                    title: 'سياسة الخصوصية',
                    subtitle: 'نستخدم بياناتك لإدارة حجوزاتك فقط',
                  ),
                  SettingsLinkTile(
                    icon: Icons.translate_rounded,
                    title: 'اللغة',
                    subtitle: 'العربية',
                  ),
                ],
              ),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: _logout,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  backgroundColor: AppColors.surface,
                  minimumSize: const Size.fromHeight(52),
                  side: BorderSide(color: AppColors.error.withOpacity(0.4)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'تسجيل الخروج',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(Icons.logout_rounded, size: 20),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Center(
                child: Text(
                  'الإصدار 1.0 (نموذج أولي) · GovEase',
                  style: TextStyle(fontSize: 12, color: AppColors.textHint),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
