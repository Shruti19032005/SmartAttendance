import 'package:flutter/material.dart';

class GradeTrackerPage extends StatefulWidget {
  @override
  _GradeTrackerPageState createState() => _GradeTrackerPageState();
}

class _GradeTrackerPageState extends State<GradeTrackerPage> {
  TextEditingController _gradeController = TextEditingController();
  List<double> _grades = [];
  double _gpa = 0.0;

  _calculateGPA() {
    if (_grades.isNotEmpty) {
      double total = _grades.reduce((a, b) => a + b);
      setState(() {
        _gpa = total / _grades.length;
      });
    }
  }

  _addGrade() {
    if (_gradeController.text.isNotEmpty) {
      setState(() {
        _grades.add(double.parse(_gradeController.text));
      });
      _calculateGPA();
      _gradeController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Grade Tracker", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.deepPurple,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Track Your Grades",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            SizedBox(height: 20),
            TextField(
              controller: _gradeController,
              decoration: InputDecoration(
                hintText: "Enter Grade (0.0 - 10.0)",
                hintStyle: TextStyle(color: Colors.grey),
                labelText: "Grade",
                labelStyle: TextStyle(color: Colors.deepPurple),
                filled: true,
                fillColor: Colors.grey[200],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.deepPurple, width: 2),
                ),
              ),
              keyboardType: TextInputType.number,
              style: TextStyle(color: Colors.black),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _addGrade,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                padding: EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                "Add Grade",
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold,color: Colors.white),
              ),
            ),
            SizedBox(height: 30),
            Text(
              "GPA: $_gpa",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: Colors.deepPurple,
              ),
            ),
            SizedBox(height: 30),
            Text(
              "Grades List",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: _grades.length,
                itemBuilder: (context, index) {
                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 5),
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      title: Text(
                        "Grade ${index + 1}: ${_grades[index].toStringAsFixed(2)}",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Colors.deepPurple,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
