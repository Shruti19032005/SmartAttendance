import 'package:flutter/material.dart';

class TimetablePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Class Timetable"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            _buildDayTimetable("Monday", "Math", "9 AM"),
            _buildDayTimetable("Tuesday", "Physics", "10 AM"),
            _buildDayTimetable("Wednesday", "Chemistry", "11 AM"),
            _buildDayTimetable("Thursday", "Biology", "12 PM"),
            _buildDayTimetable("Friday", "Computer Science", "2 PM"),
          ],
        ),
      ),
    );
  }

  Widget _buildDayTimetable(String day, String subject, String time) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 4.0,
      child: ListTile(
        contentPadding: EdgeInsets.all(16.0),
        leading: Icon(
          Icons.access_time,
          color: Colors.deepPurple,
        ),
        title: Text(
          "$day: $subject",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          time,
          style: TextStyle(color: Colors.grey[600]),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          color: Colors.deepPurple,
        ),
        onTap: () {
          // Add functionality to navigate to a detailed class page or reminder
        },
      ),
    );
  }
}
