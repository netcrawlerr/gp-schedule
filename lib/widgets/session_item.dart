import 'package:flutter/material.dart';

class SessionItem extends StatelessWidget {
  final String day;
  final String session;
  final String time;
  final bool isUpcoming;

  const SessionItem({
    super.key,
    required this.day,
    required this.session,
    required this.time,
    this.isUpcoming = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            day,
            style: TextStyle(
              fontSize: 16,
              fontFamily: "F1",
              fontWeight: FontWeight.bold,
              color: isUpcoming ? Colors.white : Colors.grey,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session,
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: "F1",
                    fontWeight: FontWeight.bold,
                    color: isUpcoming ? Colors.white : Colors.grey,
                  ),
                ),
                Text(
                  time,
                  style: const TextStyle(
                    fontSize: 12,
                    fontFamily: "F1",
                    color: Colors.white54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
