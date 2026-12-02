import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/router/navigation_helpers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../onboarding/onboarding_provider.dart';
import '../stages/models/stage_data.dart';
import 'providers/journey_progress_provider.dart';

class JourneyScreen extends ConsumerStatefulWidget {
  const JourneyScreen({super.key});

  @override
  ConsumerState<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends ConsumerState<JourneyScreen> {
  String _selectedPerson = 'Everyone';

  @override
  Widget build(BuildContext context) {
    final onboardingState = ref.watch(onboardingProvider);
    final doneStages = ref.watch(stageDoneProvider);
    final doneTasks = ref.watch(taskDoneProvider);
    final doneMembersMap = ref.watch(taskMemberDoneProvider);

    bool stageAppliesToPerson(String id, String person) {
      if (person == 'Everyone') return true;
      final lower = person.toLowerCase();
      if (lower == 'sami' || lower == 'nour') {
        return const {'1', '2', '4', '7', '10'}.contains(id);
      }
      if (lower == 'yasmin') {
        return const {'1', '2', '4', '7', '8', '9', '10'}.contains(id);
      }
      return true;
    }

    bool isTaskDoneForFilter(StageTask t) {
      if (t.isDone) return true;
      final key = t.title.trim().toLowerCase();
      if (_selectedPerson == 'Everyone') {
        return doneTasks.contains(key);
      }
      final members = doneMembersMap[key] ?? const <String>{};
      return members.any(
        (m) => m.toLowerCase() == _selectedPerson.toLowerCase(),
      );
    }

    bool isStageComplete(String id) {
      if (_selectedPerson == 'Everyone' && doneStages.contains(id)) return true;
      final match = allStagesData.where((s) => s.id == id).firstOrNull;
      if (match == null || match.tasks.isEmpty) {
        return doneStages.contains(id);
      }
      return match.tasks.every(isTaskDoneForFilter);
    }

    String stageDoneSubtitle(String id, String fallback) {
      final match = allStagesData.where((s) => s.id == id).firstOrNull;
      if (match == null || match.tasks.isEmpty) return fallback;
      final doneCount = match.tasks.where(isTaskDoneForFilter).length;
      if (_selectedPerson != 'Everyone') {
        if (doneCount == 0) return '$_selectedPerson · 0 of ${match.tasks.length} done';
        if (doneCount >= match.tasks.length) {
          return '$_selectedPerson · Done ($doneCount of ${match.tasks.length})';
        }
        return '$_selectedPerson · $doneCount of ${match.tasks.length} done';
      }
      final memberCount = match.tasks.fold<int>(
        0,
        (acc, t) =>
            acc +
            (doneMembersMap[t.title.trim().toLowerCase()]?.length ?? 0),
      );
      if (doneCount == 0 && memberCount == 0) return fallback;
      if (doneCount >= match.tasks.length) {
        return 'Done · $doneCount of ${match.tasks.length}';
      }
      if (memberCount > 0) {
        return 'In progress · $doneCount of ${match.tasks.length} ($memberCount member steps)';
      }
      return 'In progress · $doneCount of ${match.tasks.length}';
    }

    (int done, int total) stageCounts(String id) {
      final match = allStagesData.where((s) => s.id == id).firstOrNull;
      if (match == null || match.tasks.isEmpty) {
        return (isStageComplete(id) ? 3 : 0, 3);
      }
      final total = match.tasks.length;
      final done = isStageComplete(id)
          ? total
          : match.tasks.where(isTaskDoneForFilter).length;
      return (done, total);
    }
    final destinationCity = onboardingState.city.isNotEmpty
        ? onboardingState.city
        : 'Mississauga';
    final memberCount = onboardingState.members.isNotEmpty
        ? onboardingState.members.length
        : 5;

    final personOptions = [
      'Everyone',
      if (onboardingState.members.isNotEmpty)
        ...onboardingState.members.map((m) => m.name)
      else ...[
        'Layla',
        'Omar',
        'Yasmin',
        'Sami',
        'Nour',
      ],
    ];

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Centered Figma Header
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Text(
                    'Your journey',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppTypography.fontHeading,
                      fontSize: 30,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.6,
                      color: AppColors.mainFont,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$destinationCity · $memberCount people · arrived Sep 2026',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: AppTypography.fontBody,
                      fontSize: 13.5,
                      color: AppColors.dark300,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Full-pill Search Bar (preserves borderRadius(22) finder)
              InkWell(
                onTap: () => context.push('/search'),
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: AppColors.dark200,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Search',
                        style: TextStyle(
                          fontFamily: AppTypography.fontBody,
                          fontSize: 15,
                          color: AppColors.dark200,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Filter pills row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: personOptions.map((person) {
                    final isSelected = _selectedPerson == person;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _selectedPerson = person;
                          });
                        },
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.dark50,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            person,
                            style: TextStyle(
                              fontFamily: AppTypography.fontBody,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.dark300,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 18),

              // Clean Figma Timeline
              Stack(
                children: [
                  Positioned(
                    left: 15,
                    top: 24,
                    bottom: 24,
                    child: Container(
                      width: 1.5,
                      color: const Color(0xFFC5C5C7),
                    ),
                  ),
                  Column(
                    children: [
                      for (final item in [
                        ('1', 1, 'Status & arrival documents', '3 tasks · arrival documents'),
                        ('2', 2, 'Paperwork', 'In progress · 1 of 4 · SIN, health cards, tax'),
                        ('3', 3, 'Housing', '8 tasks · finding a place, lease, moving in'),
                        ('4', 4, 'School, college & university', '16 tasks · Sami, Nour, Yasmin'),
                        ('5', 5, 'Car & driving', '9 tasks · Layla, Omar'),
                        ('6', 6, 'Insurance', '5 tasks · auto, tenant, health gap, benefits'),
                        ('7', 7, 'Health care', '8 tasks · family doctor, clinics, prescriptions'),
                        ('8', 8, 'Money & benefits', '8 tasks · bank, credit, benefits, taxes'),
                        ('9', 9, 'Work & credentials', '8 tasks · résumé, rights, P.Eng. licence'),
                        ('10', 10, 'Community & belonging', '2 tasks · library, local groups'),
                      ].where((it) => stageAppliesToPerson(it.$1, _selectedPerson)))
                        _buildTimelineStage(
                          context,
                          stageId: item.$1,
                          stageNumber: item.$2,
                          title: item.$3,
                          subtitle: item.$1 == '1'
                              ? (isStageComplete('1')
                                  ? 'Done · 3 of 3'
                                  : item.$4)
                              : stageDoneSubtitle(item.$1, item.$4),
                          subtitleColor: isStageComplete(item.$1)
                              ? AppColors.secondary
                              : item.$1 == '2'
                                  ? AppColors.red
                                  : AppColors.dark300,
                          isDone: isStageComplete(item.$1),
                          isInProgress: item.$1 == '1'
                              ? !isStageComplete('1')
                              : item.$1 == '2'
                                  ? !isStageComplete('2')
                                  : !isStageComplete(item.$1) &&
                                      stageDoneSubtitle(item.$1, '') != '',
                          doneSegments: stageCounts(item.$1).$1,
                          totalSegments: stageCounts(item.$1).$2,
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineStage(
    BuildContext context, {
    required String stageId,
    required int stageNumber,
    required String title,
    required String subtitle,
    required Color subtitleColor,
    required bool isDone,
    required bool isInProgress,
    int doneSegments = 0,
    int totalSegments = 4,
  }) {
    final Widget indicator = AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOut,
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: isDone
            ? AppColors.secondary
            : isInProgress
                ? AppColors.primary
                : AppColors.dark50,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: isDone
          ? const Icon(Icons.check_rounded, size: 17, color: Colors.white)
          : Text(
              '$stageNumber',
              style: TextStyle(
                fontFamily: AppTypography.fontBody,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: isInProgress ? Colors.white : AppColors.dark300,
              ),
            ),
    );

    final Widget progressPipe = Row(
      children: [
        for (int s = 0; s < totalSegments; s++) ...[
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              height: 4,
              decoration: BoxDecoration(
                color: s < doneSegments
                    ? const Color(0xFF4CA87A)
                    : AppColors.dark50,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          if (s < totalSegments - 1) const SizedBox(width: 4),
        ],
      ],
    );

    return InkWell(
      onTap: () => context.pushSafe('/stages/$stageId'),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            indicator,
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: AppTypography.fontBody,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mainFont,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontFamily: AppTypography.fontBody,
                      fontSize: 12.5,
                      color: subtitleColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  progressPipe,
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: Color(0xFF989898),
            ),
          ],
        ),
      ),
    );
  }
}
