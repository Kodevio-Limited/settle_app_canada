import 'package:flutter_riverpod/flutter_riverpod.dart';

enum CalendarEventStatus { done, planned }

class CalendarEvent {
  final String id;
  final String title;
  final String subtitle;
  final DateTime date;
  final CalendarEventStatus status;
  final String? routePath;
  final bool isUserAdded;

  const CalendarEvent({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.status,
    this.routePath,
    this.isUserAdded = false,
  });

  DateTime get normalizedDate => DateTime(date.year, date.month, date.day);
}

DateTime normalizeCalendarDate(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

const List<String> _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _shortMonthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

String formatMonthYear(DateTime dt) =>
    '${_monthNames[dt.month - 1]} ${dt.year}';

String formatFullDayHeader(DateTime dt) =>
    '${_weekdayNames[dt.weekday - 1]}, ${_monthNames[dt.month - 1]} ${dt.day}';

String formatShortMonthDay(DateTime dt) =>
    '${_shortMonthNames[dt.month - 1]} ${dt.day}';

String formatShortDate(DateTime dt) =>
    '${_shortMonthNames[dt.month - 1]} ${dt.day}, ${dt.year}';

List<CalendarEvent> defaultCalendarSeedEvents() => [
      CalendarEvent(
        id: 'seed_landing_docs',
        title: 'Keep your landing documents safe',
        subtitle: 'Everyone · Marked done',
        date: DateTime(2026, 9, 16),
        status: CalendarEventStatus.done,
        routePath: '/stages/1',
      ),
      CalendarEvent(
        id: 'seed_bank',
        title: 'Open a bank account',
        subtitle: 'Layla, Omar · Marked done',
        date: DateTime(2026, 9, 17),
        status: CalendarEventStatus.done,
        routePath: '/stages/8',
      ),
      CalendarEvent(
        id: 'seed_presto',
        title: 'Get a PRESTO transit card',
        subtitle: 'Everyone · Marked done',
        date: DateTime(2026, 9, 18),
        status: CalendarEventStatus.done,
        routePath: '/stages/2',
      ),
      CalendarEvent(
        id: 'seed_pr_cards',
        title: 'Make sure your PR cards reach you',
        subtitle: 'Everyone · Marked done',
        date: DateTime(2026, 9, 20),
        status: CalendarEventStatus.done,
        routePath: '/task-status',
      ),
      CalendarEvent(
        id: 'seed_service_canada_sin',
        title: 'Visit Service Canada · SIN',
        subtitle: 'Layla, Omar · 10:00 am · in iPhone Calendar',
        date: DateTime(2026, 9, 29),
        status: CalendarEventStatus.planned,
        routePath: '/task-actions/location-detail',
      ),
      CalendarEvent(
        id: 'seed_school_reg',
        title: 'Register Sami & Nour for school',
        subtitle: 'Peel District · 9:30 am',
        date: DateTime(2026, 9, 30),
        status: CalendarEventStatus.planned,
        routePath: '/task-school',
      ),
    ];

class CalendarEventsNotifier extends StateNotifier<List<CalendarEvent>> {
  CalendarEventsNotifier() : super(defaultCalendarSeedEvents());

  void upsertEvent(CalendarEvent event) {
    final normalized = CalendarEvent(
      id: event.id,
      title: event.title,
      subtitle: event.subtitle,
      date: normalizeCalendarDate(event.date),
      status: event.status,
      routePath: event.routePath,
      isUserAdded: event.isUserAdded,
    );
    final idx = state.indexWhere((e) => e.id == normalized.id);
    if (idx >= 0) {
      final next = List<CalendarEvent>.from(state);
      next[idx] = normalized;
      state = next;
    } else {
      state = [...state, normalized];
    }
  }
}

final calendarEventsProvider =
    StateNotifierProvider<CalendarEventsNotifier, List<CalendarEvent>>(
  (ref) => CalendarEventsNotifier(),
);

/// Latest user-picked calendar date (null until user interacts with DonePicker / Snooze / Explore calendar).
final lastCalendarFocusDateProvider = StateProvider<DateTime?>((ref) => null);
