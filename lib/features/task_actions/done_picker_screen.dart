import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/figma_onboarding_widgets.dart';
import '../../core/widgets/settle_button.dart';
import '../journey/providers/journey_progress_provider.dart';
import '../reminders/providers/calendar_provider.dart';

class DonePickerScreen extends ConsumerStatefulWidget {
  final String taskTitle;

  const DonePickerScreen({
    super.key,
    this.taskTitle = 'Apply for your SIN',
  });

  @override
  ConsumerState<DonePickerScreen> createState() => _DonePickerScreenState();
}

class _DonePickerScreenState extends ConsumerState<DonePickerScreen> {
  final Set<String> _selectedPeople = {'Layla'};
  Set<String> _alreadyDonePeople = const {};
  String _selectedWhen = 'Today';
  DateTime? _pickedDate;

  DateTime _resolvedDate() {
    final now = DateTime.now();
    switch (_selectedWhen) {
      case 'Yesterday':
        return normalizeCalendarDate(now.subtract(const Duration(days: 1)));
      case 'Before we arrived':
        return DateTime(2026, 9, 15);
      case 'Pick a date…':
        return normalizeCalendarDate(_pickedDate ?? now);
      default:
        return normalizeCalendarDate(now);
    }
  }

  Future<void> _pickCompletionDate() async {
    final now = DateTime.now();
    final chosen = await showDatePicker(
      context: context,
      initialDate: _pickedDate ?? now,
      firstDate: DateTime(2020),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (chosen != null && mounted) {
      setState(() {
        _pickedDate = normalizeCalendarDate(chosen);
        _selectedWhen = 'Pick a date…';
      });
    }
  }

  @override
  void initState() {
    super.initState();
    final key = widget.taskTitle.trim().toLowerCase();
    final existing = ref.read(taskMemberDoneProvider)[key] ?? const <String>{};
    _alreadyDonePeople = existing;
    if (existing.isNotEmpty) {
      _selectedPeople.clear();
      const allMembers = ['Layla', 'Omar', 'Yasmin'];
      final nextOpen = allMembers.where((m) => !existing.contains(m)).firstOrNull;
      if (nextOpen != null) {
        _selectedPeople.add(nextOpen);
      }
    }
  }
  final List<String> _whenOptions = [
    'Today',
    'Yesterday',
    'Before we arrived',
    'Pick a date…',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF4A4D55),
      body: SafeArea(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: SingleChildScrollView(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.bg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const FigmaSheetHandle(),
                  const SizedBox(height: 14),

                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(width: 40),
                      const Expanded(
                        child: Text(
                          'Who has done this?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: AppTypography.fontHeading,
                            fontSize: 23,
                            fontWeight: FontWeight.w500,
                            color: AppColors.mainFont,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 22,
                          color: AppColors.mainFont,
                        ),
                        onPressed: () => context.pop(),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    widget.taskTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: AppTypography.fontBody,
                      fontSize: 13.5,
                      color: AppColors.dark300,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // People pill tiles
                  _buildPersonRow('Layla', 'L', AppColors.primary),
                  const SizedBox(height: 10),
                  _buildPersonRow('Omar', 'O', AppColors.secondary),
                  const SizedBox(height: 10),
                  _buildPersonRow('Yasmin', 'Y', const Color(0xFF4A6FA5)),
                  const SizedBox(height: 16),

                  // When Dropdown
                  const FigmaInputLabel('When'),
                  const SizedBox(height: 6),
                  Container(
                    height: 54,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: AppColors.dark50,
                      borderRadius: BorderRadius.circular(55),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedWhen,
                        isExpanded: true,
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.dark300,
                        ),
                        items: _whenOptions.map((opt) {
                          return DropdownMenuItem<String>(
                            value: opt,
                            child: Text(
                              opt,
                              style: const TextStyle(
                                fontFamily: AppTypography.fontBody,
                                fontSize: 15.5,
                                color: AppColors.mainFont,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) async {
                          if (val == null) return;
                          setState(() {
                            _selectedWhen = val;
                          });
                          if (val == 'Pick a date…') {
                            await _pickCompletionDate();
                          }
                        },
                      ),
                    ),
                  ),
                  if (_selectedWhen == 'Pick a date…') ...[
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: _pickCompletionDate,
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_rounded,
                              size: 16,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Selected date: ${formatShortDate(_pickedDate ?? DateTime.now())}',
                              style: const TextStyle(
                                fontFamily: AppTypography.fontBody,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                            const Spacer(),
                            const Text(
                              'Change',
                              style: TextStyle(
                                fontFamily: AppTypography.fontBody,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),

                  const Text(
                    'This only updates your checklist. Nothing is sent to Service Canada or anyone else.',
                    style: TextStyle(
                      fontFamily: AppTypography.fontBody,
                      fontSize: 12.5,
                      height: 1.45,
                      color: AppColors.dark200,
                    ),
                  ),
                  const SizedBox(height: 20),

                  SettleButton(
                    label: 'Save',
                    onPressed: (_selectedPeople.isEmpty &&
                            _alreadyDonePeople.isEmpty)
                        ? null
                        : () {
                            final allToSave = {
                              ..._alreadyDonePeople,
                              ..._selectedPeople,
                            };
                            final taskNotifier =
                                ref.read(taskDoneProvider.notifier);
                            final memberNotifier =
                                ref.read(taskMemberDoneProvider.notifier);
                            final chosenDate = _resolvedDate();
                            taskNotifier.markDone(widget.taskTitle);
                            memberNotifier.markMembersDone(
                              widget.taskTitle,
                              allToSave,
                            );
                            ref
                                .read(taskCompletionDateProvider.notifier)
                                .setDate(widget.taskTitle, chosenDate);
                            final originTitle =
                                ref.read(lastOpenedTaskTitleProvider);
                            if (originTitle != null) {
                              taskNotifier.markDone(originTitle);
                              memberNotifier.markMembersDone(
                                originTitle,
                                allToSave,
                              );
                              ref
                                  .read(taskCompletionDateProvider.notifier)
                                  .setDate(originTitle, chosenDate);
                            }
                            final stageId = ref.read(lastOpenedStageIdProvider);
                            final key = widget.taskTitle.trim().toLowerCase();
                            ref.read(calendarEventsProvider.notifier).upsertEvent(
                                  CalendarEvent(
                                    id: 'done_$key',
                                    title: widget.taskTitle,
                                    subtitle:
                                        '${allToSave.join(', ')} · Done (${formatShortMonthDay(chosenDate)})',
                                    date: chosenDate,
                                    status: CalendarEventStatus.done,
                                    routePath: stageId != null
                                        ? '/stages/$stageId'
                                        : '/tasks/${Uri.encodeComponent(widget.taskTitle)}',
                                    isUserAdded: true,
                                  ),
                                );
                            if (_selectedWhen == 'Pick a date…') {
                              ref
                                  .read(lastCalendarFocusDateProvider.notifier)
                                  .state = chosenDate;
                            }
                            context.push('/task-done');
                          },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPersonRow(String name, String initial, Color bg) {
    final isAlreadyDone = _alreadyDonePeople.contains(name);
    final isChecked = isAlreadyDone || _selectedPeople.contains(name);
    return InkWell(
      onTap: isAlreadyDone
          ? null
          : () {
              setState(() {
                if (_selectedPeople.contains(name)) {
                  _selectedPeople.remove(name);
                } else {
                  _selectedPeople.add(name);
                }
              });
            },
      borderRadius: BorderRadius.circular(55),
      child: Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: isAlreadyDone
              ? AppColors.secondary.withValues(alpha: 0.1)
              : AppColors.white500,
          borderRadius: BorderRadius.circular(55),
          border: isAlreadyDone
              ? Border.all(color: AppColors.secondary, width: 1.5)
              : null,
          boxShadow: (!isAlreadyDone && isChecked) ? kFigmaSelectedGlow : null,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: bg,
              child: Text(
                initial,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                isAlreadyDone ? '$name · Done' : name,
                style: TextStyle(
                  fontFamily: AppTypography.fontBody,
                  fontSize: 15.5,
                  fontWeight: isChecked ? FontWeight.w600 : FontWeight.w500,
                  color: isAlreadyDone ? AppColors.secondary : AppColors.mainFont,
                ),
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isAlreadyDone
                    ? AppColors.secondary
                    : isChecked
                        ? AppColors.primary
                        : Colors.transparent,
                border: isChecked
                    ? null
                    : Border.all(color: AppColors.dark100, width: 1.5),
              ),
              child: isChecked
                  ? const Icon(Icons.check, size: 15, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
