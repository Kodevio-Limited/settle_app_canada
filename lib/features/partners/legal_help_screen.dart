import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/figma_onboarding_widgets.dart';
import 'partner_data.dart';

/// 13.3 Legal help (free + licensed), ordered Free help -> Verify -> Sponsored.
class LegalHelpScreen extends StatelessWidget {
  const LegalHelpScreen({super.key});

  Future<void> _launchExternal(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open $url')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            FigmaSubPageHeader(
              onBack: () => context.canPop() ? context.pop() : context.go('/help'),
              title: 'Legal and immigration help',
            ),
            const SizedBox(height: 6),
            Text(
              'Free options first. Paid professionals are licensed, labelled and never paid per referral.',
              style: AppTypography.body2.copyWith(color: AppColors.dark300),
            ),
            const SizedBox(height: 12),
            const FigmaNoticeBanner(
              isWarmAlert: true,
              child: Text(
                'Settle gives no immigration or legal advice. For questions about your own status or application, talk to a lawyer or a licensed consultant.',
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Free help',
              style: AppTypography.h5.copyWith(color: AppColors.mainFont),
            ),
            const SizedBox(height: 10),
            ...freeLegalHelpResources.map((res) => _buildResourceCard(context, res)),
            const SizedBox(height: 16),
            Text(
              'Check anyone before you pay',
              style: AppTypography.h5.copyWith(color: AppColors.mainFont),
            ),
            const SizedBox(height: 10),
            ...directoryResources.map(
              (res) => _buildResourceCard(context, res, showBadge: false),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Licensed professionals',
                    style: AppTypography.h5.copyWith(color: AppColors.mainFont),
                  ),
                ),
                TextButton(
                  onPressed: () => context.push('/how-partners'),
                  child: const Text('How we choose partners'),
                ),
              ],
            ),
            const Row(
              children: [
                _TierBadge(tier: ResourceTier.sponsored),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Paid placements. Shown after official and free options.',
                    style: TextStyle(fontSize: 12, color: AppColors.dark300),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...licensedProfessionalResources
                .map((res) => _buildResourceCard(context, res, showBadge: false)),
          ],
        ),
      ),
    );
  }

  Widget _buildResourceCard(
    BuildContext context,
    LegalHelpResource res, {
    bool showBadge = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: FigmaSurfaceCard(
        onTap: () {
          if (res.routePath != null) {
            context.push(res.routePath!, extra: res.partnerExtra);
          } else if (res.externalUrl != null) {
            _launchExternal(context, res.externalUrl!);
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showBadge) ...[
              _TierBadge(tier: res.tier),
              const SizedBox(height: 8),
            ],
            Text(
              res.name,
              style: AppTypography.h5.copyWith(color: AppColors.mainFont),
            ),
            const SizedBox(height: 6),
            Text(
              res.description,
              style: AppTypography.body2.copyWith(color: AppColors.dark300),
            ),
            const SizedBox(height: 10),
            if (res.actionLabel != null)
              FigmaSoftOutlineButton(
                label: res.actionLabel!,
                onPressed: () => context.push(
                  res.routePath ?? '/partner-detail',
                  extra: res.partnerExtra,
                ),
              )
            else
              Text(
                res.contactLabel,
                style: AppTypography.caption1.copyWith(
                  color: AppColors.secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TierBadge extends StatelessWidget {
  final ResourceTier tier;

  const _TierBadge({required this.tier});

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tier) {
      ResourceTier.official => (
          AppColors.primary.withValues(alpha: 0.12),
          AppColors.primary,
        ),
      ResourceTier.freeHelp => (
          AppColors.secondary.withValues(alpha: 0.12),
          AppColors.secondary,
        ),
      ResourceTier.sponsored => (AppColors.dark50, AppColors.dark300),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        tier.label,
        style: AppTypography.caption1.copyWith(
          color: fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
