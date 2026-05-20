import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'teacher_attendance_report.dart';
import 'login_screen.dart';
import 'dart:async';

class TeacherDashboard extends StatefulWidget {
  @override
  _TeacherDashboardState createState() => _TeacherDashboardState();
}

class _TeacherDashboardState extends State<TeacherDashboard> {
  final TextEditingController subjectController = TextEditingController();
  final TextEditingController durationController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool isLoading = false;
  String sessionStatus = 'active';
  Timer? _timer;

  Map<String, String> updatedSessionStatus = {};

  Future<void> createAttendanceSession() async {
    String? teacherId = _auth.currentUser?.uid;
    if (teacherId == null) {
      _showSnackbar("User not authenticated");
      return;
    }

    String subject = subjectController.text.trim();
    String durationText = durationController.text.trim();

    if (subject.isEmpty || durationText.isEmpty) {
      _showSnackbar("Please enter subject and duration");
      return;
    }

    int? durationMinutes = int.tryParse(durationText);
    if (durationMinutes == null || durationMinutes <= 0) {
      _showSnackbar("Enter a valid duration in minutes");
      return;
    }

    setState(() => isLoading = true);

    DateTime startTime = DateTime.now();
    DateTime endTime = startTime.add(Duration(minutes: durationMinutes));

    try {
      DocumentReference sessionRef = await _firestore
          .collection("teachers")
          .doc(teacherId)
          .collection("sessions")
          .add({
        "subject": subject,
        "start_time": Timestamp.fromDate(startTime),
        "end_time": Timestamp.fromDate(endTime),
        "created_at": FieldValue.serverTimestamp(),
        "teacher_id": teacherId,
        "status": "active",
      });

      await sessionRef.collection("attendance").doc("init").set({"init": true});
      _showSnackbar("Session created successfully!");
      subjectController.clear();
      durationController.clear();
    } catch (e) {
      _showSnackbar("Error: ${e.toString()}");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  void markAttendance(String sessionId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TeacherAttendanceReport(sessionId: sessionId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String? teacherId = _auth.currentUser?.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Teacher Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.black),
            onPressed: () async {
              await _auth.signOut();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => LoginScreen()),
                    (route) => false,
              );
            },
            tooltip: "Logout",
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: subjectController,
              decoration: const InputDecoration(labelText: "Enter Subject"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: durationController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Enter Duration (minutes)"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isLoading ? null : createAttendanceSession,
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Create Attendance Session"),
            ),
            const SizedBox(height: 20),
            DropdownButton<String>(
              value: sessionStatus,
              onChanged: (String? newValue) {
                setState(() {
                  sessionStatus = newValue!;
                });
              },
              items: <String>["active", "inactive"]
                  .map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value.toUpperCase()),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: teacherId != null
                  ? StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection("teachers")
                    .doc(teacherId)
                    .collection("sessions")
                    .orderBy("created_at", descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("No attendance sessions available"));
                  }
                  return ListView(
                    children: snapshot.data!.docs.map((doc) {
                      var data = doc.data() as Map<String, dynamic>;
                      String sessionId = doc.id;
                      String subject = data["subject"] ?? "Unknown Subject";
                      DateTime endTime = data["end_time"].toDate();

                      String status = DateTime.now().isAfter(endTime) ? "inactive" : "active";

                      if (status == "inactive" && updatedSessionStatus[sessionId] != "inactive") {
                        _firestore
                            .collection("teachers")
                            .doc(teacherId)
                            .collection("sessions")
                            .doc(sessionId)
                            .update({"status": "inactive"});
                        updatedSessionStatus[sessionId] = "inactive";
                      }

                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: ListTile(
                          title: Text("Subject: $subject"),
                          subtitle: Text("Session until: ${DateFormat.yMMMd().add_jm().format(endTime)}\nStatus: $status"),
                          trailing: status == "active"
                              ? IconButton(
                            icon: const Icon(Icons.check_circle, color: Colors.green),
                            onPressed: () => markAttendance(sessionId),
                          )
                              : null,
                        ),
                      );
                    }).toList(),
                  );
                },
              )
                  : const Center(child: Text("No user logged in")),
            ),
          ],
        ),
      ),
    );
  }
}
