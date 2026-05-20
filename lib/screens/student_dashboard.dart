import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'timetable_page.dart';
import 'todo_page.dart';
import 'notes_page.dart';
import 'grade_tracker_page.dart';
import 'profile_page.dart';
import 'package:smart_attendance/screens/login_screen.dart'; // Ensure you have a login page for redirection

class StudentDashboard extends StatelessWidget {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> _logout(BuildContext context) async {
    try {
      await _auth.signOut();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error logging out: ${e.toString()}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Student Dashboard"),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            _buildDashboardTile(
              context,
              "Class Timetable",
              Icons.access_alarm,
                  () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TimetablePage()),
                );
              },
            ),
            _buildDashboardTile(
              context,
              "Assignments/To-Do List",
              Icons.check_circle_outline,
                  () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TodoPage()),
                );
              },
            ),
            _buildDashboardTile(
              context,
              "Notes/Study Material",
              Icons.book,
                  () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => NotesPage()),
                );
              },
            ),
            _buildDashboardTile(
              context,
              "Grade Tracker",
              Icons.assessment,
                  () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => GradeTrackerPage()),
                );
              },
            ),
            _buildDashboardTile(
              context,
              "Personal Profile",
              Icons.account_circle,
                  () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ProfilePage()),
                );
              },
            ),
            _buildLogoutTile(context),
          ],
        ),
      ),
    );
  }

  Widget _buildDashboardTile(
      BuildContext context,
      String title,
      IconData icon,
      Function onTap,
      ) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 4,
      child: ListTile(
        leading: Icon(icon, size: 40, color: Colors.deepPurple),
        title: Text(
          title,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          color: Colors.deepPurple,
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        onTap: () => onTap(),
      ),
    );
  }

  Widget _buildLogoutTile(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 4,
      child: ListTile(
        leading: Icon(Icons.exit_to_app, size: 40, color: Colors.red),
        title: Text(
          "Logout",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          color: Colors.red,
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        onTap: () => _logout(context),
      ),
    );
  }
}