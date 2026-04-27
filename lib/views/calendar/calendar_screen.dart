import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../controllers/events_controller.dart';
import '../../controllers/colocation_controller.dart';
import '../../models/event_model.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDate = DateTime.now();
  DateTime _selectedDate = DateTime.now();
  bool _showMonthView = true;

  static const _monthNames = [
    'Janvier',
    'Février',
    'Mars',
    'Avril',
    'Mai',
    'Juin',
    'Juillet',
    'Août',
    'Septembre',
    'Octobre',
    'Novembre',
    'Décembre',
  ];

  static const _weekdayLabels = [
    'Lun',
    'Mar',
    'Mer',
    'Jeu',
    'Ven',
    'Sam',
    'Dim',
  ];

  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  void _previousMonth() {
    setState(() {
      _focusedDate = DateTime(_focusedDate.year, _focusedDate.month - 1, 1);
      _selectedDate = DateTime(_focusedDate.year, _focusedDate.month, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _focusedDate = DateTime(_focusedDate.year, _focusedDate.month + 1, 1);
      _selectedDate = DateTime(_focusedDate.year, _focusedDate.month, 1);
    });
  }

  Map<DateTime, List<EventModel>> _groupEventsByDay(List<EventModel> events) {
    final map = <DateTime, List<EventModel>>{};
    for (final event in events) {
      final day = _normalizeDate(event.date);
      map.putIfAbsent(day, () => []).add(event);
    }
    return map;
  }

  List<EventModel> _getUpcomingEvents(List<EventModel> events) {
    final now = DateTime.now();
    final upcoming = events
        .where(
          (event) => event.date.isAfter(now.subtract(const Duration(days: 1))),
        )
        .toList();
    upcoming.sort((a, b) => a.date.compareTo(b.date));
    return upcoming;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EventsProvider>();
    final events = provider.events;
    final eventMap = _groupEventsByDay(events);
    final upcomingEvents = _getUpcomingEvents(events);
    final selectedEvents = eventMap[_normalizeDate(_selectedDate)] ?? [];

    final colocProvider = context.watch<ColocationProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(70),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [const Color(0xFF8B5CF6), const Color(0xFF6D28D9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  // Title and coloc info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Calendrier',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  // No action buttons for calendar header — keep it simple
                ],
              ),
            ),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildCalendarCard(eventMap),
            const SizedBox(height: 24),
            const Text(
              'Prochains événements',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (provider.isLoading)
              const Center(child: CircularProgressIndicator())
            else if (upcomingEvents.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color.fromRGBO(0, 0, 0, 0.04),
                      blurRadius: 18,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: const Text(
                  'Aucun événement à venir pour le moment.',
                  style: TextStyle(color: Colors.grey, fontSize: 15),
                ),
              )
            else
              Column(
                children: upcomingEvents
                    .map(
                      (event) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _buildEventCard(event),
                      ),
                    )
                    .toList(),
              ),
            if (selectedEvents.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Événements du ${DateFormat('d MMMM', 'fr_FR').format(_selectedDate)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              Column(
                children: selectedEvents
                    .map(
                      (event) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildEventCard(event),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
      // FAB removed: main FAB in `MainShell` opens the add-event form.
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5B52CC), Color(0xFF7B61FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.12),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /*
          Text(
            '${_monthNames[_focusedDate.month - 1]} ${_focusedDate.year}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),*/
          Row(
            children: [
              _buildToggleButton('Mois', _showMonthView),
              const SizedBox(width: 12),
              _buildToggleButton('Semaine', !_showMonthView),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton(String label, bool selected) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _showMonthView = label == 'Mois';
        }),
        child: Container(
          height: 40,
          decoration: BoxDecoration(
            color: selected
                ? Colors.white
                : const Color.fromRGBO(255, 255, 255, 0.15),
            borderRadius: BorderRadius.circular(18),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? const Color(0xFF5B52CC) : Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCalendarCard(Map<DateTime, List<EventModel>> eventMap) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          const BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.05),
            blurRadius: 20,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildMonthNavigation(),
          const SizedBox(height: 18),
          if (_showMonthView)
            _buildMonthGrid(eventMap)
          else
            _buildWeekRow(eventMap),
        ],
      ),
    );
  }

  Widget _buildMonthNavigation() {
    return Row(
      children: [
        _buildNavIcon(Icons.arrow_back_ios_new, _previousMonth),
        const Spacer(),
        Text(
          '${_monthNames[_focusedDate.month - 1]} ${_focusedDate.year}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const Spacer(),
        _buildNavIcon(Icons.arrow_forward_ios, _nextMonth),
      ],
    );
  }

  Widget _buildNavIcon(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: const Color(0xFFF5F7FF),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 18, color: const Color(0xFF5B52CC)),
      ),
    );
  }

  Widget _buildMonthGrid(Map<DateTime, List<EventModel>> eventMap) {
    final firstDay = DateTime(_focusedDate.year, _focusedDate.month, 1);
    final startWeekday = firstDay.weekday - 1;
    final totalCells = 42;
    final dayCells = List<Widget>.generate(totalCells, (index) {
      final dayOffset = index - startWeekday;
      final dayDate = DateTime(
        _focusedDate.year,
        _focusedDate.month,
        1,
      ).add(Duration(days: dayOffset));
      final isInMonth = dayDate.month == _focusedDate.month;
      final hasEvent = eventMap.containsKey(_normalizeDate(dayDate));
      final isSelected =
          _normalizeDate(dayDate) == _normalizeDate(_selectedDate);

      return GestureDetector(
        onTap: isInMonth
            ? () => setState(() {
                _selectedDate = dayDate;
              })
            : null,
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFEEF2FF) : Colors.transparent,
            borderRadius: isSelected
                ? BorderRadius.circular(14)
                : BorderRadius.circular(0),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isInMonth ? '${dayDate.day}' : '',
                style: TextStyle(
                  color: isInMonth ? Colors.black87 : Colors.grey.shade300,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              if (hasEvent)
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF97316),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      );
    });

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: _weekdayLabels
              .map(
                (label) => Expanded(
                  child: Center(
                    child: Text(
                      label,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.0,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: dayCells,
        ),
      ],
    );
  }

  Widget _buildWeekRow(Map<DateTime, List<EventModel>> eventMap) {
    final selectedWeekday = _selectedDate.weekday;
    final weekStart = _selectedDate.subtract(
      Duration(days: selectedWeekday == 7 ? 6 : selectedWeekday - 1),
    );
    final days = List.generate(
      7,
      (index) => weekStart.add(Duration(days: index)),
    );

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: days
              .map(
                (day) => Expanded(
                  child: Column(
                    children: [
                      Text(
                        _weekdayLabels[day.weekday - 1],
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
                          color:
                              _normalizeDate(day) ==
                                  _normalizeDate(_selectedDate)
                              ? const Color(0xFFEEF2FF)
                              : const Color(0xFFF7F7FB),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Column(
                          children: [
                            Text(
                              '${day.day}',
                              style: TextStyle(
                                color:
                                    _normalizeDate(day) ==
                                        _normalizeDate(_selectedDate)
                                    ? const Color(0xFF5B52CC)
                                    : Colors.black87,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            if (eventMap.containsKey(_normalizeDate(day)))
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF97316),
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildEventCard(EventModel event) {
    final color = _colorForEvent(event);
    final formattedDate =
        '${event.date.day} ${_monthNames[event.date.month - 1]}';
    final formattedTime = DateFormat('HH:mm').format(event.date);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.03),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 6,
            height: 72,
            decoration: BoxDecoration(
              color: color,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(22),
                bottomLeft: Radius.circular(22),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$formattedDate • $formattedTime',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color.fromRGBO(249, 115, 22, 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.access_time, color: color, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  Color _colorForEvent(EventModel event) {
    if (event.title.toLowerCase().contains('poubelle') ||
        event.title.toLowerCase().contains('rappel')) {
      return const Color(0xFF24B47E);
    }
    if (event.title.toLowerCase().contains('courses')) {
      return const Color(0xFFF97316);
    }
    if (event.title.toLowerCase().contains('réunion') ||
        event.title.toLowerCase().contains(' réunion')) {
      return const Color(0xFF22C55E);
    }
    return const Color(0xFF6366F1);
  }
}
