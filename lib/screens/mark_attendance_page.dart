import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MarkAttendancePage extends StatefulWidget {
  final String sessionId;

  MarkAttendancePage({required this.sessionId});

  @override
  _MarkAttendancePageState createState() => _MarkAttendancePageState();
}

class _MarkAttendancePageState extends State<MarkAttendancePage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  TextEditingController nameController = TextEditingController();
  TextEditingController rollNoController = TextEditingController();
  bool isLoading = false;

  // Mark attendance for a student
  Future<void> markAttendance() async {
    String? teacherId = _auth.currentUser?.uid;
    if (teacherId == null) {
      _showSnackbar("User not authenticated");
      return;
    }

    String studentName = nameController.text.trim();
    String rollNo = rollNoController.text.trim();

    if (studentName.isEmpty || rollNo.isEmpty) {
      _showSnackbar("Please enter student name and roll number");
      return;
    }

    setState(() => isLoading = true);

    try {
      await _firestore
          .collection("teachers")
          .doc(teacherId)
          .collection("sessions")
          .doc(widget.sessionId)
          .collection("attendance")
          .add({
        "name": studentName,
        "roll_no": rollNo,
        "status": "present",
        "timestamp": FieldValue.serverTimestamp(),
      });

      nameController.clear();
      rollNoController.clear();
      _showSnackbar("Attendance marked successfully!");
    } catch (e) {
      _showSnackbar("Error: ${e.toString()}");
    } finally {
      setState(() => isLoading = false);
    }
  }

  // Fetch list of students who marked attendance
  Stream<QuerySnapshot> _getAttendance() {
    return _firestore
        .collection("teachers")
        .doc(_auth.currentUser?.uid)
        .collection("sessions")
        .doc(widget.sessionId)
        .collection("attendance")
        .snapshots();
  }

  // Display Snackbar for messages
  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Mark Attendance")),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: "Enter Student Name"),
            ),
            TextField(
              controller: rollNoController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: "Enter Roll No"),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: isLoading ? null : markAttendance,
              child: isLoading
                  ? CircularProgressIndicator(color: Colors.white)
                  : Text("Mark Attendance"),
            ),
            SizedBox(height: 20),
            StreamBuilder<QuerySnapshot>(
              stream: _getAttendance(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(child: Text("No attendance marked yet"));
                }

                // Calculate the number of students who marked attendance
                int count = snapshot.data!.docs.length;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Total Students: $count"),
                    ListView(
                      shrinkWrap: true,
                      children: snapshot.data!.docs.map((doc) {
                        var data = doc.data() as Map<String, dynamic>;
                        return ListTile(
                          title: Text(data["name"]),
                          subtitle: Text("Roll No: ${data["roll_no"]}"),
                        );
                      }).toList(),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
