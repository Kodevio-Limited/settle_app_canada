import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/figma_onboarding_widgets.dart';

/// 8.12 Terms and Privacy Policy.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const _whatWeKeep = [
    'Your sign-in email',
    'Your household answers: names or nicknames, age ranges, city, optional status',
    'Your progress: tasks done, ticks, reminders',
  ];

  static const _neverCollect = [
    'Passport, SIN, UCI, PR card or health card numbers',
    'Exact birthdates or medical details',
    'Photos or scans of documents',
    'Your precise location',
  ];

  static const _yourChoices = [
    'Download your data any time',
    'Pause or delete your account inside the app',
    'Turn off reminders, nearby services or anonymous stats',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                FigmaCircleBackButton(
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/settings'),
                ),
                FigmaCircleActionButton(
                  icon: const Icon(Icons.more_horiz_rounded),
                  onPressed: () => context.push('/task-more'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'ME · LEGAL',
              style: AppTypography.caption1.copyWith(
                color: AppColors.red,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Terms and Privacy Policy',
              style: AppTypography.h1.copyWith(
                color: AppColors.mainFont,
                fontSize: 28,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Plain-language summary first. The full text is written by privacy counsel. Version [X] · updated [DATE].',
              style: AppTypography.body2.copyWith(color: AppColors.dark300),
            ),
            const SizedBox(height: 16),
            _BulletSectionCard(title: 'What we keep', bullets: _whatWeKeep),
            const SizedBox(height: 14),
            _BulletSectionCard(
              title: 'What we never collect',
              bullets: _neverCollect,
            ),
            const SizedBox(height: 14),
            _BulletSectionCard(title: 'Your choices', bullets: _yourChoices),
            const SizedBox(height: 14),
            FigmaSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Full documents',
                    style: AppTypography.h5.copyWith(color: AppColors.mainFont),
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: () => _showDocDialog(
                      context,
                      'Privacy Policy [full text from counsel]',
                      'Data stored in Canada. Questions: [privacy email]. Settle never asks for government ID numbers, passport/document uploads, or precise GPS location.',
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Privacy Policy [full text from counsel]',
                              style: AppTypography.body2.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.mainFont,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.dark200,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.divider),
                  InkWell(
                    onTap: () => _showDocDialog(
                      context,
                      'Terms of Use [full text from counsel]',
                      'Settle provides general organization guidance for newcomers to Canada and is not legal, immigration, or financial advice.',
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Terms of Use [full text from counsel]',
                              style: AppTypography.body2.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.mainFont,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.dark200,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Data stored in Canada. Questions: [privacy email].',
                    style: AppTypography.caption1.copyWith(
                      color: AppColors.dark300,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'General information to help you organize. Not immigration, legal or financial advice. Always confirm on the official source.',
              style: AppTypography.caption1.copyWith(color: AppColors.dark300),
            ),
          ],
        ),
      ),
    );
  }

  void _showDocDialog(BuildContext context, String title, String body) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _BulletSectionCard extends StatelessWidget {
  final String title;
  final List<String> bullets;
  const _BulletSectionCard({required this.title, required this.bullets});

  @override
  Widget build(BuildContext context) {
    return FigmaSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTypography.h5.copyWith(color: AppColors.mainFont),
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < bullets.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6, right: 10),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    bullets[i],
                    style: AppTypography.body2.copyWith(color: AppColors.dark300),
                  ),
                ),
              ],
            ),
            if (i < bullets.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

