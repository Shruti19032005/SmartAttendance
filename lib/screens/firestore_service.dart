import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createSession(String subject, int duration) async {
    await _firestore.collection("sessions").add({
      'subject': subject,
      'duration': duration,
      'startTime': DateTime.now(),
      'endTime': DateTime.now().add(Duration(minutes: duration)),
    });
  }

  Future<void> markAttendance(String subject) async {
    // Example code to mark attendance, should include student details.
    await _firestore.collection("sessions").where('subject', isEqualTo: subject).get().then((snapshot) {
      snapshot.docs.forEach((doc) {
        _firestore.collection('sessions').doc(doc.id).update({
          'attendance': FieldValue.arrayUnion([{'student': 'John Doe', 'status': 'present'}])
        });
      });
    });
  }

  Future<void> deleteUser(String uid) async {
    await _firestore.collection("users").doc(uid).delete();
  }

  Future<void> viewUsers() async {
    var usersSnapshot = await _firestore.collection("users").get();
    usersSnapshot.docs.forEach((doc) {
      print(doc.data());
    });
  }
}
