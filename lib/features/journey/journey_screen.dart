import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/router/navigation_helpers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../onboarding/onboarding_provider.dart';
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
                        subtitle: doneStages.contains('1')
                            ? 'Done · 3 of 3'
                            : '3 tasks · arrival documents',
                        subtitleColor: doneStages.contains('1')
                            ? AppColors.secondary
                            : AppColors.dark300,
                        isDone: doneStages.contains('1'),
                        isInProgress: !doneStages.contains('1'),
                      ),
                      _buildTimelineStage(
                        context,
                        stageId: '2',
                        stageNumber: 2,
                        title: 'Paperwork',
                        subtitle: doneStages.contains('2')
                            ? 'Done · 4 of 4'
                            : 'In progress · 1 of 4 · SIN, health cards, tax',
                        subtitleColor: doneStages.contains('2')
                            ? AppColors.secondary
                            : AppColors.red,
                        isDone: doneStages.contains('2'),
                        isInProgress: !doneStages.contains('2'),
                      ),
                      _buildTimelineStage(
                        context,
                        stageId: '3',
                        stageNumber: 3,
                        title: 'Housing',
                        subtitle: doneStages.contains('3')
                            ? 'Done · 8 of 8'
                            : '8 tasks · finding a place, lease, moving in',
                        subtitleColor: doneStages.contains('3')
                            ? AppColors.secondary
                            : AppColors.dark300,
                        isDone: doneStages.contains('3'),
                        isInProgress: false,
                      ),
                      _buildTimelineStage(
                        context,
                        stageId: '4',
                        stageNumber: 4,
                        title: 'School, college & university',
                        subtitle: doneStages.contains('4')
                            ? 'Done · 16 of 16'
                            : '16 tasks · Sami, Nour, Yasmin',
                        subtitleColor: doneStages.contains('4')
                            ? AppColors.secondary
                            : AppColors.dark300,
                        isDone: doneStages.contains('4'),
                        isInProgress: false,
                      ),
                      _buildTimelineStage(
                        context,
                        stageId: '5',
                        stageNumber: 5,
                        title: 'Car & driving',
                        subtitle: doneStages.contains('5')
                            ? 'Done · 9 of 9'
                            : '9 tasks · Layla, Omar',
                        subtitleColor: doneStages.contains('5')
                            ? AppColors.secondary
                            : AppColors.dark300,
                        isDone: doneStages.contains('5'),
                        isInProgress: false,
                      ),
                      _buildTimelineStage(
                        context,
                        stageId: '6',
                        stageNumber: 6,
                        title: 'Insurance',
                        subtitle: doneStages.contains('6')
                            ? 'Done · 5 of 5'
                            : '5 tasks · auto, tenant, health gap, benefits',
                        subtitleColor: doneStages.contains('6')
                            ? AppColors.secondary
                            : AppColors.dark300,
                        isDone: doneStages.contains('6'),
                        isInProgress: false,
                      ),
                      _buildTimelineStage(
                        context,
                        stageId: '7',
                        stageNumber: 7,
                        title: 'Health care',
                        subtitle: doneStages.contains('7')
                            ? 'Done · 8 of 8'
                            : '8 tasks · family doctor, clinics, prescriptions',
                        subtitleColor: doneStages.contains('7')
                            ? AppColors.secondary
                            : AppColors.dark300,
                        isDone: doneStages.contains('7'),
                        isInProgress: false,
                      ),
                      _buildTimelineStage(
                        context,
                        stageId: '8',
                        stageNumber: 8,
                        title: 'Money & benefits',
                        subtitle: doneStages.contains('8')
                            ? 'Done · 8 of 8'
                            : '8 tasks · bank, credit, benefits, taxes',
                        subtitleColor: doneStages.contains('8')
                            ? AppColors.secondary
                            : AppColors.dark300,
                        isDone: doneStages.contains('8'),
                        isInProgress: false,
                      ),
                      _buildTimelineStage(
                        context,
                        stageId: '9',
                        stageNumber: 9,
                        title: 'Work & credentials',
                        subtitle: doneStages.contains('9')
                            ? 'Done · 8 of 8'
                            : '8 tasks · résumé, rights, P.Eng. licence',
                        subtitleColor: doneStages.contains('9')
                            ? AppColors.secondary
                            : AppColors.dark300,
                        isDone: doneStages.contains('9'),
                        isInProgress: false,
                      ),
                      _buildTimelineStage(
                        context,
                        stageId: '10',
                        stageNumber: 10,
                        title: 'Community & belonging',
                        subtitle: doneStages.contains('10')
                            ? 'Done · 2 of 2'
                            : '2 tasks · library, local groups',
                        subtitleColor: doneStages.contains('10')
                            ? AppColors.secondary
                            : AppColors.dark300,
                        isDone: doneStages.contains('10'),
                        isInProgress: false,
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
    final Widget indicator = GestureDetector(
      onTap: () => ref.read(stageDoneProvider.notifier).toggle(stageId),
      child: AnimatedContainer(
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
