import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:schedule/widgets/session_item.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: RaceScheduleCard(),
            ),
          ),
        ),
      ),
    );
  }
}

class RaceScheduleCard extends StatefulWidget {
  const RaceScheduleCard({super.key});

  @override
  State<RaceScheduleCard> createState() => _RaceScheduleCardState();
}

class _RaceScheduleCardState extends State<RaceScheduleCard> {
  Map<String, dynamic>? raceData;
  List<Map<String, String>> sessions = [];

  @override
  void initState() {
    super.initState();
    fetchRaceData();
  }

  Future<void> fetchRaceData() async {
    final url = Uri.parse(dotenv.env['URL']!);
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final jsonData = json.decode(response.body);
      final race = jsonData['race'][0];
      final schedule = race['schedule'];

      List<Map<String, String>> tempSessions = [];
      List<DateTime> sessionDates = [];

      // session order
      const sessionOrder = [
        'fp1',
        'fp2',
        'fp3',
        'sprintQualy',
        'sprintRace',
        'qualy',
        'race',
      ];

      for (final key in sessionOrder) {
        final value = schedule[key];
        if (value != null && value['date'] != null && value['time'] != null) {
          DateTime dt = DateTime.parse("${value['date']}T${value['time']}");
          sessionDates.add(dt);
          tempSessions.add({
            'day': dt.day.toString().padLeft(2, '0'),
            'session': sessionName(key),
            'time':
                "${_weekdayShort(dt.weekday)} ${_formatTimeLocalWithOffset(dt)}",
          });
        }
      }

      setState(() {
        raceData = race;
        sessions = tempSessions;
        _sessionDates = sessionDates;
      });
    } else {
      debugPrint("Failed to fetch data: ${response.statusCode}");
    }
  }

  List<DateTime> _sessionDates = [];

  String _monthShort(int month) {
    const months = [
      "JAN",
      "FEB",
      "MAR",
      "APR",
      "MAY",
      "JUN",
      "JUL",
      "AUG",
      "SEP",
      "OCT",
      "NOV",
      "DEC",
    ];
    return months[month - 1];
  }

  String _weekdayShort(int weekday) {
    const weekdays = ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"];
    return weekdays[weekday - 1];
  }

  String _formatTimeLocalWithOffset(DateTime utcDt) {
    final localDt = utcDt.toLocal();
    int hour = localDt.hour;
    String ampm = hour >= 12 ? 'PM' : 'AM';
    int hour12 = hour % 12 == 0 ? 12 : hour % 12;
    String min = localDt.minute.toString().padLeft(2, '0');
    return "${hour12.toString().padLeft(2, '0')}:$min $ampm ";
  }

  String sessionName(String key) {
    switch (key.toLowerCase()) {
      case 'fp1':
        return 'Practice 1';
      case 'fp2':
        return 'Practice 2';
      case 'fp3':
        return 'Practice 3';
      case 'sprintqualy':
        return 'Sprint Qualifying';
      case 'sprintrace':
        return 'Sprint Race';
      case 'qualy':
        return 'Qualifying';
      case 'race':
        return 'Race';
      default:
        return key;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (raceData == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final circuit = raceData!['circuit'];

    String dateRange = '';
    if (_sessionDates.isNotEmpty) {
      final start = _sessionDates.first;
      final end = _sessionDates.last;
      if (start.month == end.month) {
        dateRange = "${_monthShort(start.month)} ${start.day}-${end.day}";
      } else {
        dateRange =
            "${_monthShort(start.month)} ${start.day} - ${_monthShort(end.month)} ${end.day}";
      }
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Scroll the list to see full schedule",
          style: TextStyle(fontFamily: "F1"),
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Container(
            height: 180,
            decoration: BoxDecoration(
              color: const Color(0xFF0D0D0D),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                // lft pnl
                Expanded(
                  flex: 3,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          circuit['country'],
                          style: const TextStyle(
                            fontSize: 18,
                            fontFamily: "F1",
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          circuit['circuitName'],
                          style: const TextStyle(
                            fontSize: 12,
                            fontFamily: "F1",
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          dateRange,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontFamily: "F1",
                          ),
                        ),
                        const Spacer(),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              raceData!['round'].toString(),
                              style: const TextStyle(
                                fontSize: 32,
                                fontFamily: "F1",
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Race",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontFamily: "F1",
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                Text(
                                  // shw race time (am/pm)
                                  _sessionDates.isNotEmpty
                                      ? _formatTimeLocalWithOffset(
                                        _sessionDates.last,
                                      )
                                      : '',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontFamily: "F1",
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
                ),

                // ryt pnl
                Expanded(
                  flex: 4,
                  child: Container(
                    color: const Color(0xFF1A1A1A),
                    padding: const EdgeInsets.all(16),
                    child: ListView.builder(
                      itemCount: sessions.length,
                      itemBuilder: (context, index) {
                        final s = sessions[index];
                        bool isUpcoming =
                            _sessionDates.isNotEmpty &&
                            _sessionDates[index].isAfter(DateTime.now());
                        return Align(
                          alignment: Alignment.centerRight,
                          child: SessionItem(
                            day: s['day']!,
                            session: s['session']!,
                            time: s['time']!,
                            isUpcoming: isUpcoming,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// weekday int to name
extension DateTimeWeekday on DateTime {
  String weekdayName() {
    const weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
    return weekdays[this.weekday - 1];
  }
}
