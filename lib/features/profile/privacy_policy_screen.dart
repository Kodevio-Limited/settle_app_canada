import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/figma_onboarding_widgets.dart';

/// 8.12 Terms and Privacy Policy screen.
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Row(
              children: [
                FigmaCircleBackButton(
                  onPressed: () =>
                      context.canPop() ? context.pop() : context.go('/settings'),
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
            _BulletSectionCard(
              title: 'What we keep',
              items: _whatWeKeep,
              dotColor: AppColors.secondary,
            ),
            const SizedBox(height: 12),
            _BulletSectionCard(
              title: 'What we never collect',
              items: _neverCollect,
              dotColor: AppColors.red,
            ),
            const SizedBox(height: 12),
            FigmaSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your choices',
                    style: AppTypography.h5.copyWith(color: AppColors.mainFont),
                  ),
                  const SizedBox(height: 8),
                  _ChoiceLinkRow(
                    label: 'Download your data any time',
                    onTap: () => context.push('/data-export'),
                    showBorder: true,
                  ),
                  _ChoiceLinkRow(
                    label: 'Pause or delete your account inside the app',
                    onTap: () => context.push('/deactivate'),
                    showBorder: true,
                  ),
                  _ChoiceLinkRow(
                    label: 'Turn off reminders, nearby services or anonymous stats',
                    onTap: () => context.push('/privacy-data'),
                    showBorder: false,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            FigmaSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Full documents',
                    style: AppTypography.h5.copyWith(color: AppColors.mainFont),
                  ),
                  const SizedBox(height: 8),
                  _ChoiceLinkRow(
                    label: 'Privacy Policy [full text from counsel]',
                    onTap: () => ScaffoldMessenger.of(context)
                      ..clearSnackBars()
                      ..showSnackBar(
                        const SnackBar(
                          duration: Duration(seconds: 2),
                          content: Text('Full Privacy Policy document'),
                        ),
                      ),
                    showBorder: true,
                  ),
                  _ChoiceLinkRow(
                    label: 'Terms of Use [full text from counsel]',
                    onTap: () => ScaffoldMessenger.of(context)
                      ..clearSnackBars()
                      ..showSnackBar(
                        const SnackBar(
                          duration: Duration(seconds: 2),
                          content: Text('Full Terms of Use document'),
                        ),
                      ),
                    showBorder: false,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Data stored in Canada. Questions: [privacy email].',
              style: AppTypography.caption1.copyWith(
                color: AppColors.mainFont,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'General information to help you organize. Not immigration, legal or financial advice. Always confirm on the official source.',
              style: AppTypography.caption1.copyWith(color: AppColors.dark300),
            ),
          ],
        ),
      ),
    );
  }
}

class _BulletSectionCard extends StatelessWidget {
  final String title;
  final List<String> items;
  final Color dotColor;

  const _BulletSectionCard({
    required this.title,
    required this.items,
    required this.dotColor,
  });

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
          for (int i = 0; i < items.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6, right: 10),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    items[i],
                    style: AppTypography.body2.copyWith(color: AppColors.dark300),
                  ),
                ),
              ],
            ),
            if (i < items.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _ChoiceLinkRow extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool showBorder;

  const _ChoiceLinkRow({
    required this.label,
    required this.onTap,
    required this.showBorder,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: showBorder
              ? const Border(bottom: BorderSide(color: AppColors.divider))
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTypography.body2.copyWith(color: AppColors.mainFont),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.dark200),
          ],
        ),
      ),
    );
  }
}
