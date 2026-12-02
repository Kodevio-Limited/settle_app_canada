import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/router/navigation_helpers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/figma_onboarding_widgets.dart';
import 'providers/calendar_provider.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _focusedMonth;
  late DateTime _selectedDate;
  bool _initializedFromProvider = false;

  @override
  void initState() {
    super.initState();
    final initial = DateTime(2026, 9, 29);
    _focusedMonth = DateTime(initial.year, initial.month);
    _selectedDate = normalizeCalendarDate(initial);
  }

  bool _hasProviderScope(BuildContext context) {
    return context.findAncestorWidgetOfExactType<ProviderScope>() != null ||
        context.findAncestorWidgetOfExactType<UncontrolledProviderScope>() !=
            null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initializedFromProvider) return;
    _initializedFromProvider = true;
    if (_hasProviderScope(context)) {
      final focus =
          ProviderScope.containerOf(context, listen: false)
              .read(lastCalendarFocusDateProvider);
      if (focus != null) {
        _focusedMonth = DateTime(focus.year, focus.month);
        _selectedDate = normalizeCalendarDate(focus);
      }
    }
  }

  void _shiftMonth(int delta) {
    setState(() {
      final next = DateTime(_focusedMonth.year, _focusedMonth.month + delta);
      _focusedMonth = next;
      final daysInNext = DateTime(next.year, next.month + 1, 0).day;
      final clampedDay = _selectedDate.day.clamp(1, daysInNext);
      _selectedDate = DateTime(next.year, next.month, clampedDay);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_hasProviderScope(context)) {
      return Consumer(
        builder: (context, ref, _) {
          final events = ref.watch(calendarEventsProvider);
          return _buildBody(context, events);
        },
      );
    }
    return _buildBody(context, defaultCalendarSeedEvents());
  }

  Widget _buildBody(BuildContext context, List<CalendarEvent> events) {
    final firstOfMonth = DateTime(_focusedMonth.year, _focusedMonth.month, 1);
    final leadingBlanks = firstOfMonth.weekday % 7;
    final daysInMonth =
        DateTime(_focusedMonth.year, _focusedMonth.month + 1, 0).day;
    final totalCells = leadingBlanks + daysInMonth;

    final selectedEvents =
        events.where((e) => e.normalizedDate == _selectedDate).toList();
    final userAddedOtherDays = events
        .where((e) => e.isUserAdded && e.normalizedDate != _selectedDate)
        .toList();

    final seedToday = DateTime(2026, 9, 28);
    final realToday = normalizeCalendarDate(DateTime.now());

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FigmaSubPageHeader(
                title: 'Reminders',
                onBack: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go('/home');
                  }
                },
                trailing: InkWell(
                  onTap: () => context.push('/reminders/settings'),
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: AppColors.dark50,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'Settings',
                      style: TextStyle(
                        fontFamily: AppTypography.fontBody,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.mainFont,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              FigmaSegmentedTabs(
                leftLabel: 'Upcoming',
                rightLabel: 'Calendar',
                isLeftSelected: false,
                onLeftTap: () => context.pushReplacement('/reminders'),
                onRightTap: () {},
              ),
              const SizedBox(height: 18),

              // Borderless Calendar Card
              FigmaSurfaceCard(
                radius: 18,
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        InkWell(
                          onTap: () => _shiftMonth(-1),
                          borderRadius: BorderRadius.circular(22),
                          child: const SizedBox(
                            width: 40,
                            height: 40,
                            child: Center(
                              child: Icon(
                                Icons.chevron_left_rounded,
                                size: 22,
                                color: AppColors.mainFont,
                              ),
                            ),
                          ),
                        ),
                        Text(
                          formatMonthYear(_focusedMonth),
                          style: const TextStyle(
                            fontFamily: AppTypography.fontHeading,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.mainFont,
                          ),
                        ),
                        InkWell(
                          onTap: () => _shiftMonth(1),
                          borderRadius: BorderRadius.circular(22),
                          child: const SizedBox(
                            width: 40,
                            height: 40,
                            child: Center(
                              child: Icon(
                                Icons.chevron_right_rounded,
                                size: 22,
                                color: AppColors.mainFont,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: ['S', 'M', 'T', 'W', 'T', 'F', 'S'].map((day) {
                        return SizedBox(
                          width: 36,
                          child: Text(
                            day,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: AppTypography.fontBody,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.dark200,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),

                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: totalCells,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        mainAxisSpacing: 4,
                        crossAxisSpacing: 4,
                        childAspectRatio: 1.0,
                      ),
                      itemBuilder: (context, index) {
                        if (index < leadingBlanks) {
                          return const SizedBox();
                        }
                        final dayNum = index - leadingBlanks + 1;
                        final cellDate = DateTime(
                          _focusedMonth.year,
                          _focusedMonth.month,
                          dayNum,
                        );
                        final isSelected = cellDate == _selectedDate;
                        final isToday =
                            cellDate == seedToday || cellDate == realToday;
                        final dayEvents = events
                            .where((e) => e.normalizedDate == cellDate)
                            .toList();
                        final hasGreenDot = dayEvents
                            .any((e) => e.status == CalendarEventStatus.done);
                        final hasPlannedDot = dayEvents.any(
                          (e) => e.status == CalendarEventStatus.planned,
                        );

                        return GestureDetector(
                          onTap: () => setState(() => _selectedDate = cellDate),
                          child: Container(
                            decoration: isSelected
                                ? const BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  )
                                : null,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '$dayNum',
                                  style: TextStyle(
                                    fontFamily: AppTypography.fontBody,
                                    fontSize: 14,
                                    fontWeight: (isSelected || isToday)
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    color: isSelected
                                        ? Colors.white
                                        : isToday
                                            ? AppColors.red
                                            : AppColors.mainFont,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                if (isSelected)
                                  Container(
                                    width: 4,
                                    height: 4,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                    ),
                                  )
                                else if (isToday)
                                  Container(
                                    width: 4,
                                    height: 4,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.red,
                                    ),
                                  )
                                else if (hasGreenDot)
                                  Container(
                                    width: 4,
                                    height: 4,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.secondary,
                                    ),
                                  )
                                else if (hasPlannedDot)
                                  Container(
                                    width: 4,
                                    height: 4,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.primary,
                                    ),
                                  )
                                else
                                  const SizedBox(height: 4),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              Text(
                formatFullDayHeader(_selectedDate),
                style: const TextStyle(
                  fontFamily: AppTypography.fontHeading,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.mainFont,
                ),
              ),
              const SizedBox(height: 8),

              if (selectedEvents.isEmpty)
                const FigmaSurfaceCard(
                  radius: 14,
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  child: Text(
                    'Nothing added for this day yet.',
                    style: TextStyle(
                      fontFamily: AppTypography.fontBody,
                      fontSize: 14,
                      color: AppColors.dark300,
                    ),
                  ),
                )
              else
                ...selectedEvents.map(
                  (ev) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildEventCard(context, ev),
                  ),
                ),

              if (userAddedOtherDays.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text(
                  'SAVED TO CALENDAR',
                  style: TextStyle(
                    fontFamily: AppTypography.fontBody,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: AppColors.dark300,
                  ),
                ),
                const SizedBox(height: 8),
                ...userAddedOtherDays.map(
                  (ev) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _buildEventCard(
                      context,
                      ev,
                      onSelectDate: () {
                        setState(() {
                          _focusedMonth = DateTime(ev.date.year, ev.date.month);
                          _selectedDate = ev.normalizedDate;
                        });
                      },
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),

              Row(
                children: [
                  _buildLegendItem(AppColors.secondary, 'Done'),
                  const SizedBox(width: 16),
                  _buildLegendItem(AppColors.red, 'Today'),
                  const SizedBox(width: 16),
                  _buildLegendItem(AppColors.primary, 'Planned'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEventCard(
    BuildContext context,
    CalendarEvent ev, {
    VoidCallback? onSelectDate,
  }) {
    final barColor = ev.status == CalendarEventStatus.done
        ? AppColors.secondary
        : AppColors.primary;
    return FigmaSurfaceCard(
      radius: 14,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      onTap: onSelectDate ??
          (ev.routePath != null ? () => context.pushSafe(ev.routePath!) : null),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 3.5,
              decoration: BoxDecoration(
                color: barColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ev.title,
                    style: const TextStyle(
                      fontFamily: AppTypography.fontBody,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.mainFont,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    ev.subtitle,
                    style: const TextStyle(
                      fontFamily: AppTypography.fontBody,
                      fontSize: 13,
                      color: AppColors.dark200,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color dotColor, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: dotColor,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontFamily: AppTypography.fontBody,
            fontSize: 12,
            color: AppColors.dark300,
          ),
        ),
      ],
    );
  }
}
