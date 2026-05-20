import 'package:flutter/material.dart';

class ExamTimerPage extends StatefulWidget {
  @override
  _ExamTimerPageState createState() => _ExamTimerPageState();
}

class _ExamTimerPageState extends State<ExamTimerPage> {
  DateTime _examDate = DateTime(2025, 5, 15);

  String _countdown() {
    Duration diff = _examDate.difference(DateTime.now());
    return "${diff.inDays} days left";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Exam Countdown Timer"),
      ),
      body: Center(
        child: Text(
          _countdown(),
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
