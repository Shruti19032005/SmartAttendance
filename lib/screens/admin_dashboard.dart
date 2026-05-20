import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'login_screen.dart';

class AdminPage extends StatefulWidget {
  @override
  _AdminPageState createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _searchController = TextEditingController();
  List<DocumentSnapshot> _usersList = [];
  List<DocumentSnapshot> _filteredUsersList = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  Future<void> fetchUsers() async {
    try {
      setState(() => _isLoading = true);
      var users = await _firestore.collection("users").get();
      setState(() {
        _usersList = users.docs;
        _filteredUsersList = _usersList;
        _isLoading = false;
      });
    } catch (e) {
      showError("Error fetching users: \${e.toString()}");
    }
  }

  Future<void> deleteUser(String userId) async {
    try {
      setState(() => _isLoading = true);
      await _firestore.collection("users").doc(userId).delete();
      showSuccess("User deleted successfully!");
      fetchUsers();
    } catch (e) {
      showError("Error deleting user: \${e.toString()}");
    }
  }

  void searchUser(String query) {
    setState(() {
      _filteredUsersList = _usersList.where((user) {
        var userData = user.data() as Map<String, dynamic>;
        String userName = userData["name"]?.toLowerCase() ?? "";
        return userName.contains(query.toLowerCase());
      }).toList();
    });
  }

  Future<void> assignRole(String userId, String role) async {
    try {
      await _firestore.collection("users").doc(userId).update({"role": role});
      showSuccess("User role updated to $role");
    } catch (e) {
      showError("Error updating role: \${e.toString()}");
    }
  }

  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    setState(() => _isLoading = false);
  }

  void showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> logout(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => LoginScreen()),
              (Route<dynamic> route) => false,
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error logging out: \${e.toString()}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Page", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: Icon(Icons.exit_to_app),
            onPressed: () => showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text("Log Out"),
                content: const Text("Are you sure you want to log out?"),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Cancel"),
                  ),
                  TextButton(
                    onPressed: () async {
                      await logout(context);
                    },
                    child: const Text("Logout", style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              onChanged: searchUser,
              decoration: const InputDecoration(
                labelText: 'Search Users',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          if (_isLoading) const Center(child: CircularProgressIndicator()),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredUsersList.length,
              itemBuilder: (context, index) {
                var user = _filteredUsersList[index];
                var userData = user.data() as Map<String, dynamic>;
                String userId = user.id;
                String userName = userData["name"] ?? "Unknown";
                String role = userData["role"] ?? "User";

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
                    title: Text(userName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                    subtitle: Text("Role: $role", style: const TextStyle(fontSize: 16, color: Colors.grey)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Assign Role"),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ElevatedButton(
                                    onPressed: () async {
                                      await assignRole(userId, 'Admin');
                                      Navigator.pop(context);
                                    },
                                    child: Text("Admin"),
                                  ),
                                  ElevatedButton(
                                    onPressed: () async {
                                      await assignRole(userId, 'User');
                                      Navigator.pop(context);
                                    },
                                    child: Text("User"),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Delete User"),
                              content: const Text("Are you sure you want to delete this user?"),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text("Cancel"),
                                ),
                                
                                TextButton(
                                  onPressed: () async {
                                    await deleteUser(userId);
                                    Navigator.pop(context);
                                  },
                                  child: const Text("Delete", style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
