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

    bool isStageComplete(String id) {
      if (doneStages.contains(id)) return true;
      final match = allStagesData.where((s) => s.id == id).firstOrNull;
      if (match == null || match.tasks.isEmpty) return false;
      return match.tasks.every(
        (t) => t.isDone || doneTasks.contains(t.title.trim().toLowerCase()),
      );
    }

    String stageDoneSubtitle(String id, String fallback) {
      final match = allStagesData.where((s) => s.id == id).firstOrNull;
      if (match == null || match.tasks.isEmpty) return fallback;
      final doneCount = match.tasks
          .where((t) =>
              t.isDone || doneTasks.contains(t.title.trim().toLowerCase()))
          .length;
      if (doneCount == 0) return fallback;
      if (doneCount >= match.tasks.length) {
        return 'Done · $doneCount of ${match.tasks.length}';
      }
      return 'In progress · $doneCount of ${match.tasks.length}';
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
                      _buildTimelineStage(
                        context,
                        stageId: '1',
                        stageNumber: 1,
                        title: 'Status & arrival documents',
                        subtitle: isStageComplete('1')
                            ? 'Done · 3 of 3'
                            : '3 tasks · arrival documents',
                        subtitleColor: isStageComplete('1')
                            ? AppColors.secondary
                            : AppColors.dark300,
                        isDone: isStageComplete('1'),
                        isInProgress: !isStageComplete('1'),
                      ),
                      _buildTimelineStage(
                        context,
                        stageId: '2',
                        stageNumber: 2,
                        title: 'Paperwork',
                        subtitle: stageDoneSubtitle(
                          '2',
                          'In progress · 1 of 4 · SIN, health cards, tax',
                        ),
                        subtitleColor: isStageComplete('2')
                            ? AppColors.secondary
                            : AppColors.red,
                        isDone: isStageComplete('2'),
                        isInProgress: !isStageComplete('2'),
                      ),
                      _buildTimelineStage(
                        context,
                        stageId: '3',
                        stageNumber: 3,
                        title: 'Housing',
                        subtitle: stageDoneSubtitle(
                          '3',
                          '8 tasks · finding a place, lease, moving in',
                        ),
                        subtitleColor: isStageComplete('3')
                            ? AppColors.secondary
                            : AppColors.dark300,
                        isDone: isStageComplete('3'),
                        isInProgress: !isStageComplete('3') &&
                            stageDoneSubtitle('3', '') != '',
                      ),
                      _buildTimelineStage(
                        context,
                        stageId: '4',
                        stageNumber: 4,
                        title: 'School, college & university',
                        subtitle: stageDoneSubtitle(
                          '4',
                          '16 tasks · Sami, Nour, Yasmin',
                        ),
                        subtitleColor: isStageComplete('4')
                            ? AppColors.secondary
                            : AppColors.dark300,
                        isDone: isStageComplete('4'),
                        isInProgress: !isStageComplete('4') &&
                            stageDoneSubtitle('4', '') != '',
                      ),
                      _buildTimelineStage(
                        context,
                        stageId: '5',
                        stageNumber: 5,
                        title: 'Car & driving',
                        subtitle: stageDoneSubtitle('5', '9 tasks · Layla, Omar'),
                        subtitleColor: isStageComplete('5')
                            ? AppColors.secondary
                            : AppColors.dark300,
                        isDone: isStageComplete('5'),
                        isInProgress: !isStageComplete('5') &&
                            stageDoneSubtitle('5', '') != '',
                      ),
                      _buildTimelineStage(
                        context,
                        stageId: '6',
                        stageNumber: 6,
                        title: 'Insurance',
                        subtitle: stageDoneSubtitle(
                          '6',
                          '5 tasks · auto, tenant, health gap, benefits',
                        ),
                        subtitleColor: isStageComplete('6')
                            ? AppColors.secondary
                            : AppColors.dark300,
                        isDone: isStageComplete('6'),
                        isInProgress: !isStageComplete('6') &&
                            stageDoneSubtitle('6', '') != '',
                      ),
                      _buildTimelineStage(
                        context,
                        stageId: '7',
                        stageNumber: 7,
                        title: 'Health care',
                        subtitle: stageDoneSubtitle(
                          '7',
                          '8 tasks · family doctor, clinics, prescriptions',
                        ),
                        subtitleColor: isStageComplete('7')
                            ? AppColors.secondary
                            : AppColors.dark300,
                        isDone: isStageComplete('7'),
                        isInProgress: !isStageComplete('7') &&
                            stageDoneSubtitle('7', '') != '',
                      ),
                      _buildTimelineStage(
                        context,
                        stageId: '8',
                        stageNumber: 8,
                        title: 'Money & benefits',
                        subtitle: stageDoneSubtitle(
                          '8',
                          '8 tasks · bank, credit, benefits, taxes',
                        ),
                        subtitleColor: isStageComplete('8')
                            ? AppColors.secondary
                            : AppColors.dark300,
                        isDone: isStageComplete('8'),
                        isInProgress: !isStageComplete('8') &&
                            stageDoneSubtitle('8', '') != '',
                      ),
                      _buildTimelineStage(
                        context,
                        stageId: '9',
                        stageNumber: 9,
                        title: 'Work & credentials',
                        subtitle: stageDoneSubtitle(
                          '9',
                          '8 tasks · résumé, rights, P.Eng. licence',
                        ),
                        subtitleColor: isStageComplete('9')
                            ? AppColors.secondary
                            : AppColors.dark300,
                        isDone: isStageComplete('9'),
                        isInProgress: !isStageComplete('9') &&
                            stageDoneSubtitle('9', '') != '',
                      ),
                      _buildTimelineStage(
                        context,
                        stageId: '10',
                        stageNumber: 10,
                        title: 'Community & belonging',
                        subtitle: stageDoneSubtitle(
                          '10',
                          '2 tasks · library, local groups',
                        ),
                        subtitleColor: isStageComplete('10')
                            ? AppColors.secondary
                            : AppColors.dark300,
                        isDone: isStageComplete('10'),
                        isInProgress: !isStageComplete('10') &&
                            stageDoneSubtitle('10', '') != '',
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
