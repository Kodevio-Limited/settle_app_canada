import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/figma_onboarding_widgets.dart';

/// 13.2 How we choose partners.
class HowPartnersScreen extends StatelessWidget {
  const HowPartnersScreen({super.key});

  static const _rules = [
    'Official government steps always come first and are never paid.',
    'Free help (settlement agencies, legal clinics) comes next and is never paid.',
    'Sponsored partners are labelled "Sponsored" and shown last.',
    'Partners never see your answers, your family or your location.',
    "Partners can't change, reorder or hide official steps.",
    'We never take referral fees from lawyers or immigration consultants.',
  ];

  static const _listingCriteria = [
    'They serve newcomers in the area shown',
    "They're licensed or registered where the law requires it",
    'Their offer is checked for clear, fair terms',
    'They can be removed if newcomers report problems',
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
                      context.canPop() ? context.pop() : context.go('/legal-help'),
                ),
                FigmaCircleActionButton(
                  icon: const Icon(Icons.more_horiz_rounded),
                  onPressed: () => context.push('/task-more'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'ABOUT SETTLE',
              style: AppTypography.caption1.copyWith(
                color: AppColors.red,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'How we choose partners',
              style: AppTypography.h1.copyWith(
                color: AppColors.mainFont,
                fontSize: 28,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Settle is free for newcomers. Some partners pay to appear — here's how that works.",
              style: AppTypography.body2.copyWith(color: AppColors.dark300),
            ),
            const SizedBox(height: 16),
            _BulletCard(title: 'Our rules', bullets: _rules),
            const SizedBox(height: 14),
            _BulletCard(
              title: 'How a partner gets listed',
              bullets: _listingCriteria,
            ),
            const SizedBox(height: 14),
            FigmaSurfaceCard(
              onTap: () => context.push('/report-outdated'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Free help',
                        style: AppTypography.h5.copyWith(
                          color: AppColors.mainFont,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'Free',
                          style: AppTypography.caption1.copyWith(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Divider(height: 1, color: AppColors.divider),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Report a problem with a partner',
                              style: AppTypography.body2.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppColors.mainFont,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'We review every report',
                              style: AppTypography.caption1.copyWith(
                                color: AppColors.dark300,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.dark200,
                      ),
                    ],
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
}

class _BulletCard extends StatelessWidget {
  final String title;
  final List<String> bullets;
  const _BulletCard({required this.title, required this.bullets});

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
