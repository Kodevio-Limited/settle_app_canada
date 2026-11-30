import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/map_launcher.dart';
import '../../core/widgets/figma_onboarding_widgets.dart';
import '../../core/widgets/settle_button.dart';
import 'partner_data.dart';

/// 13.1 Partner detail (sponsored).
class PartnerDetailScreen extends StatelessWidget {
  final PartnerDetailData? partner;
  const PartnerDetailScreen({super.key, this.partner});

  @override
  Widget build(BuildContext context) {
    final data = partner ?? defaultSponsoredPartner;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            FigmaSubPageHeader(
              onBack: () =>
                  context.canPop() ? context.pop() : context.go('/legal-help'),
              title: 'Sponsored partner',
            ),
            const SizedBox(height: 16),
            FigmaSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.dark50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      data.category,
                      style: AppTypography.caption1.copyWith(
                        color: AppColors.dark300,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    data.name,
                    style: AppTypography.h3.copyWith(color: AppColors.mainFont),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    data.summary,
                    style: AppTypography.body2.copyWith(color: AppColors.dark300),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: () => context.push('/how-partners'),
                    child: Text(
                      'How we choose partners',
                      style: AppTypography.caption1.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            FigmaSurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'What they offer newcomers',
                    style: AppTypography.h5.copyWith(color: AppColors.mainFont),
                  ),
                  const SizedBox(height: 10),
                  ...data.whatTheyOffer.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            size: 18,
                            color: AppColors.secondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item,
                              style: AppTypography.body2.copyWith(
                                color: AppColors.mainFont,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (data.branches.isNotEmpty) ...[
              const SizedBox(height: 14),
              FigmaSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Their branches near you',
                      style: AppTypography.h5.copyWith(color: AppColors.mainFont),
                    ),
                    const SizedBox(height: 10),
                    ...data.branches.map(
                      (b) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                b.number,
                                style: const TextStyle(
                                  fontFamily: AppTypography.fontBody,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    b.name,
                                    style: AppTypography.body2.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.mainFont,
                                    ),
                                  ),
                                  Text(
                                    b.detail,
                                    style: AppTypography.caption1.copyWith(
                                      color: AppColors.dark300,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    InteractiveMapPreview(
                      height: 170,
                      query: data.name,
                      center: const LatLng(43.5890, -79.6441),
                      mapPins: const [
                        MapPinData(
                          label: '1',
                          title: 'Office 1 · Square One / City Centre',
                          position: LatLng(43.5918, -79.6422),
                        ),
                        MapPinData(
                          label: '2',
                          title: 'Office 2 · Hurontario',
                          position: LatLng(43.5855, -79.6410),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    FigmaSoftOutlineButton(
                      label: 'See all on the map',
                      onPressed: () => context.push('/nearby'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            FigmaNoticeBanner(child: Text(data.disclosure)),
            const SizedBox(height: 14),
            if (data.websiteUrl != null) ...[
              SettleButton(
                label: 'Visit partner website',
                onPressed: () async {
                  await launchUrl(
                    Uri.parse(data.websiteUrl!),
                    mode: LaunchMode.externalApplication,
                  );
                },
              ),
              const SizedBox(height: 12),
            ],
            if (data.freeAlternativeTitle != null) ...[
              FigmaSurfaceCard(
                onTap: () => context.push('/legal-help'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Free help · Free',
                        style: AppTypography.caption1.copyWith(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data.freeAlternativeTitle!,
                      style: AppTypography.body1.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.mainFont,
                      ),
                    ),
                    if (data.freeAlternativeSub != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        data.freeAlternativeSub!,
                        style: AppTypography.caption1.copyWith(
                          color: AppColors.dark300,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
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
