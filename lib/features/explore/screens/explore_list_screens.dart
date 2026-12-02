import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/data/explore_figma_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/figma_onboarding_widgets.dart';
import '../../../core/widgets/settle_button.dart';
import '../providers/explore_providers.dart';

/// 20.9 Saved & 21.13 ExploreSavedEmpty.
class ExploreSavedScreen extends ConsumerStatefulWidget {
  const ExploreSavedScreen({super.key});

  @override
  ConsumerState<ExploreSavedScreen> createState() => _ExploreSavedScreenState();
}

class _ExploreSavedScreenState extends ConsumerState<ExploreSavedScreen> {
  String _tab = 'All';
  static const _tabs = ['All', 'Places', 'Events', 'Offers'];

  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(exploreSavedProvider);
    final items = saved
        .map((id) => kExploreDetailPages[id])
        .whereType<ExploreDetailPageData>()
        .where((item) {
      if (_tab == 'All') return true;
      if (_tab == 'Places') return item.eyebrow.startsWith('PLACE') || item.eyebrow.startsWith('LIBRARY PASS');
      if (_tab == 'Events') return item.eyebrow.startsWith('EVENT');
      if (_tab == 'Offers') return item.isSponsored;
      return true;
    }).toList();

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
                      context.canPop() ? context.pop() : context.go('/explore'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'EXPLORE',
              style: AppTypography.caption1.copyWith(
                color: AppColors.red,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Saved',
              style: AppTypography.h1.copyWith(
                color: AppColors.mainFont,
                fontSize: 28,
              ),
            ),
            if (saved.isNotEmpty) ...[
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _tabs.map((tab) {
                    final selected = _tab == tab;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(tab),
                        selected: selected,
                        onSelected: (_) => setState(() => _tab = tab),
                        selectedColor: AppColors.primary,
                        backgroundColor: Colors.white,
                        labelStyle: AppTypography.caption1.copyWith(
                          color: selected ? Colors.white : AppColors.mainFont,
                          fontWeight: FontWeight.w600,
                        ),
                        shape: const StadiumBorder(),
                        side: BorderSide(
                          color: selected ? AppColors.primary : AppColors.divider,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (items.isEmpty) ...[
              FigmaSurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nothing saved yet',
                      style: AppTypography.h3.copyWith(color: AppColors.mainFont),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap the bookmark on a place, event or offer to keep it here.',
                      style: AppTypography.body2.copyWith(color: AppColors.dark300),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SettleButton(
                label: 'Explore places',
                onPressed: () => context.push('/explore/places'),
              ),
            ] else
              ...items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FigmaSurfaceCard(
                    onTap: () => context.push('/explore/${item.id}'),
                    child: item.isSponsored
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '[Partner store]',
                                    style: AppTypography.caption1.copyWith(
                                      color: AppColors.dark300,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.dark50,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'Sponsored',
                                      style: AppTypography.caption1.copyWith(
                                        color: AppColors.dark300,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                item.title,
                                style: AppTypography.body1.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.mainFont,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Saved offer · Ends [date] · we'll remind you 3 days before",
                                style: AppTypography.caption1.copyWith(
                                  color: AppColors.dark300,
                                ),
                              ),
                            ],
                          )
                        : Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: item.bannerStart,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  item.bannerIcon,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: AppTypography.body1.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.mainFont,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.eyebrow.startsWith('LIBRARY')
                                          ? 'Library pass'
                                          : 'Place · ${item.grid.length > 1 ? item.grid[1].value : ''}',
                                      style: AppTypography.caption1.copyWith(
                                        color: AppColors.dark300,
                                      ),
                                    ),
                                    if (item.tags.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 6,
                                        children: item.tags
                                            .take(2)
                                            .map(
                                              (t) => Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: t == 'Free' || t == 'Library pass'
                                                      ? const Color(0xFFE7F3ED)
                                                      : AppColors.dark50,
                                                  borderRadius: BorderRadius.circular(999),
                                                ),
                                                child: Text(
                                                  t,
                                                  style: AppTypography.caption1.copyWith(
                                                    color: t == 'Free' || t == 'Library pass'
                                                        ? AppColors.secondary
                                                        : AppColors.mainFont,
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                      ),
                                    ],
                                  ],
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
              ),
              const SizedBox(height: 8),
              Text(
                "Saved items stay on this device and in your account. They're never shared with partners.",
                style: AppTypography.caption1.copyWith(color: AppColors.dark300),
              ),
          ],
        ),
      ),
    );
  }
}

/// 20.12 City selector (Mississauga, Brampton, Toronto, Oakville).
class ExploreCityScreen extends ConsumerStatefulWidget {
  const ExploreCityScreen({super.key});

  @override
  ConsumerState<ExploreCityScreen> createState() => _ExploreCityScreenState();
}

class _ExploreCityScreenState extends ConsumerState<ExploreCityScreen> {
  final _searchController = TextEditingController();
  static const _cities = ['Mississauga', 'Brampton', 'Toronto', 'Oakville'];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = ref.watch(exploreCityProvider);
    final query = _searchController.text.trim().toLowerCase();
    final filtered = _cities
        .where((c) => query.isEmpty || c.toLowerCase().contains(query))
        .toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            Row(
              children: [
                FigmaCircleBackButton(
                  onPressed: () {
                    final router = GoRouter.maybeOf(context);
                    if (router != null) {
                      router.canPop() ? router.pop() : router.go('/explore');
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'EXPLORE',
              style: AppTypography.caption1.copyWith(
                color: AppColors.red,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Where should we look?',
              style: AppTypography.h1.copyWith(
                color: AppColors.mainFont,
                fontSize: 28,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Explore shows places and events in the city you pick. No GPS required.',
              style: AppTypography.body2.copyWith(color: AppColors.dark300),
            ),
            const SizedBox(height: 14),
            FigmaSearchBar(
              controller: _searchController,
              hintText: 'Search a city',
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            Text(
              'NEARBY CITIES',
              style: AppTypography.caption1.copyWith(
                color: AppColors.dark200,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 8),
            ...filtered.map(
              (city) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FigmaSurfaceCard(
                  onTap: () {
                    ref.read(exploreCityProvider.notifier).state = city;
                    final router = GoRouter.maybeOf(context);
                    if (router != null) {
                      router.canPop() ? router.pop() : router.go('/explore');
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$city, ON',
                        style: AppTypography.body1.copyWith(
                          color: AppColors.mainFont,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (city == current)
                        const Icon(Icons.check_circle_rounded, color: AppColors.secondary),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            FigmaSoftOutlineButton(
              label: 'Turn on approximate location',
              onPressed: () => context.push('/location-permission'),
            ),
          ],
        ),
      ),
    );
  }
}

/// 20.10 Explore · Filters sheet.
class ExploreFiltersScreen extends ConsumerWidget {
  const ExploreFiltersScreen({super.key});

  static const _showOptions = ['Places', 'Events', 'Free passes', 'Offers'];
  static const _costOptions = ['Free', 'Under \$20', 'Any'];
  static const _goodForOptions = ['Kids', 'Teens', 'Seniors', 'Accessible'];
  static const _gettingThereOptions = ['Walk', 'Transit', 'Car'];
  static const _distanceOptions = ['5 km', '10 km', '25 km', 'Day trips'];

  void _closeSheet(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      if (router.canPop()) {
        router.pop();
      } else {
        router.go('/explore');
      }
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(exploreSheetFiltersProvider);
    final notifier = ref.read(exploreSheetFiltersProvider.notifier);
    final count = filters.estimatedResultCount();

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  FigmaCircleActionButton(
                    icon: const Icon(Icons.close_rounded, color: AppColors.mainFont),
                    tooltip: 'Close filters',
                    onPressed: () => _closeSheet(context),
                  ),
                  Expanded(
                    child: Text(
                      'Filters',
                      textAlign: TextAlign.center,
                      style: AppTypography.h2.copyWith(color: AppColors.mainFont),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      notifier.reset();
                      ref.read(exploreFilterProvider.notifier).reset();
                      _closeSheet(context);
                    },
                    child: Text(
                      'Reset',
                      style: AppTypography.body2.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                children: [
                  _FilterSection(
                    title: 'Show',
                    options: _showOptions,
                    isSelected: (opt) => filters.showCategories.contains(opt),
                    onTap: notifier.toggleShow,
                  ),
                  const SizedBox(height: 18),
                  _FilterSection(
                    title: 'Cost',
                    options: _costOptions,
                    isSelected: (opt) => filters.cost == opt,
                    onTap: notifier.setCost,
                  ),
                  const SizedBox(height: 18),
                  _FilterSection(
                    title: 'Good for',
                    options: _goodForOptions,
                    isSelected: (opt) => filters.goodFor.contains(opt),
                    onTap: notifier.toggleGoodFor,
                  ),
                  const SizedBox(height: 18),
                  _FilterSection(
                    title: 'Getting there',
                    options: _gettingThereOptions,
                    isSelected: (opt) => filters.gettingThere.contains(opt),
                    onTap: notifier.toggleGettingThere,
                  ),
                  const SizedBox(height: 18),
                  _FilterSection(
                    title: 'Distance',
                    options: _distanceOptions,
                    isSelected: (opt) => filters.distance == opt,
                    onTap: notifier.toggleDistance,
                  ),
                  const SizedBox(height: 18),
                  FigmaSurfaceCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Hide sponsored offers',
                        style: AppTypography.body1.copyWith(
                          color: AppColors.mainFont,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      value: filters.hideSponsoredOffers,
                      activeTrackColor: AppColors.primary,
                      onChanged: notifier.setHideSponsored,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: SettleButton(
                label: 'Show $count results',
                onPressed: () {
                  ref
                      .read(exploreFilterProvider.notifier)
                      .setFilters(filters.toQuickChips());
                  _closeSheet(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterSection extends StatelessWidget {
  final String title;
  final List<String> options;
  final bool Function(String) isSelected;
  final ValueChanged<String> onTap;

  const _FilterSection({
    required this.title,
    required this.options,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.h3.copyWith(color: AppColors.mainFont),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((opt) {
            final selected = isSelected(opt);
            return ChoiceChip(
              label: Text(opt),
              selected: selected,
              onSelected: (_) => onTap(opt),
              selectedColor: AppColors.primary,
              backgroundColor: Colors.white,
              labelStyle: AppTypography.body2.copyWith(
                color: selected ? Colors.white : AppColors.mainFont,
                fontWeight: FontWeight.w600,
              ),
              shape: const StadiumBorder(),
              side: BorderSide(
                color: selected ? AppColors.primary : AppColors.divider,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
