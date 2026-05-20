import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TeacherAttendanceReport extends StatefulWidget {
  final String sessionId;
  TeacherAttendanceReport({required this.sessionId});

  @override
  _TeacherAttendanceReportState createState() => _TeacherAttendanceReportState();
}

class _TeacherAttendanceReportState extends State<TeacherAttendanceReport> {
  final TextEditingController studentNameController = TextEditingController();
  final TextEditingController rollNoController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String? teacherId; // Store teacherId to prevent flickering
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _getTeacherId(); // Get teacher ID once when screen loads
  }

  // ✅ Fetch the teacher's ID once (fixes session flickering issue)
  Future<void> _getTeacherId() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      setState(() {
        teacherId = user.uid;
      });
    }
  }

  // ✅ Mark Attendance for a student
  Future<void> markStudentAttendance() async {
    String studentName = studentNameController.text.trim();
    String rollNo = rollNoController.text.trim();

    if (studentName.isEmpty || rollNo.isEmpty) {
      _showSnackbar("Please enter student name and roll number");
      return;
    }

    bool? confirm = await _showConfirmationDialog();
    if (confirm == null || !confirm) return;

    setState(() => isLoading = true);

    try {
      await _firestore
          .collection("teachers")
          .doc(teacherId)
          .collection("sessions")
          .doc(widget.sessionId)
          .collection("attendance")
          .add({
        "student_name": studentName,
        "roll_no": rollNo,
        "status": "present",
        "timestamp": FieldValue.serverTimestamp(),
      });

      _showSnackbar("Attendance marked successfully!");
      studentNameController.clear();
      rollNoController.clear();
    } catch (e) {
      _showSnackbar("Error: ${e.toString()}");
    } finally {
      setState(() => isLoading = false);
    }
  }

  // ✅ Helper function to show snackbar
  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  // ✅ Show confirmation dialog before marking attendance
  Future<bool?> _showConfirmationDialog() async {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Confirm Attendance"),
          content: const Text("Are you sure you want to mark this student as present?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text("Confirm"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mark Attendance"),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: studentNameController,
              decoration: const InputDecoration(
                labelText: "Enter Student Name",
                border: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.teal),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: rollNoController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Enter Roll Number",
                border: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.teal),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isLoading ? null : markStudentAttendance,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                padding: EdgeInsets.symmetric(vertical: 15, horizontal: 40),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Mark Attendance"),
            ),
            const SizedBox(height: 20),
            // Attendance Report Section (only show present students)
            Expanded(
              child: teacherId == null
                  ? const Center(child: CircularProgressIndicator()) // Wait for teacherId
                  : StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection("teachers")
                    .doc(teacherId)
                    .collection("sessions")
                    .doc(widget.sessionId)
                    .collection("attendance")
                    .where("status", isEqualTo: "present")
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("No attendance marked yet"));
                  }

                  int presentCount = snapshot.data!.docs.length;

                  return Column(
                    children: [
                      Text("Present: $presentCount",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      Expanded(
                        child: ListView(
                          children: snapshot.data!.docs.map((doc) {
                            var data = doc.data() as Map<String, dynamic>;
                            String studentName = data["student_name"];
                            String rollNo = data["roll_no"];

                            return Card(
                              elevation: 3,
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              child: ListTile(
                                title: Text(studentName,
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                subtitle: Text("Roll No: $rollNo\nStatus: Present",
                                    style: TextStyle(fontSize: 14)),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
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
