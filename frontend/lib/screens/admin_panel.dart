import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminState();
}

class _AdminState extends State<AdminPanel> {
  List users = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  // ---------------- LOAD USERS ----------------
  void loadUsers() async {
    setState(() => loading = true);

    users = await ApiService.getUsers();

    if (!mounted) return;

    setState(() => loading = false);
  }

  // ---------------- CHANGE ROLE ----------------
  void changeRole(String userId, String newRole) async {
    bool success = await ApiService.changeRole(userId, newRole);

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Role updated to $newRole ✅"),
          backgroundColor: Colors.red.shade300,
        ),
      );
      loadUsers();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update role ❌")),
      );
    }
  }

  // ---------------- HEADER ----------------
  Widget buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 30, 20, 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.red.shade300,
            Colors.red.shade100,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(30),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Admin Panel",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6),
              Text(
                "Manage users & roles",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          IconButton(
            onPressed: loadUsers,
            icon: const Icon(Icons.refresh, color: Colors.white),
          )
        ],
      ),
    );
  }

  // ---------------- ROLE CHIP ----------------
  Widget roleChip(String role) {
    Color bg;
    Color text;

    switch (role) {
      case "admin":
        bg = Colors.red.shade100;
        text = Colors.red.shade600;
        break;
      case "teacher":
        bg = Colors.orange.shade100;
        text = Colors.orange.shade700;
        break;
      default:
        bg = Colors.green.shade100;
        text = Colors.green.shade700;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        role.toUpperCase(),
        style: TextStyle(
          color: text,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ---------------- USER CARD ----------------
  Widget userCard(Map user) {
    final name = user["name"] ?? "User";
    final email = user["email"] ?? "";
    final role = user["role"] ?? "student";

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: Material(
        elevation: 3,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
          ),
          child: Row(
            children: [
              // AVATAR
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.red.shade100,
                child: Text(
                  name[0].toUpperCase(),
                  style: TextStyle(
                    color: Colors.red.shade600,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(width: 14),

              // INFO
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    roleChip(role),
                  ],
                ),
              ),

              // ACTION MENU
              PopupMenuButton<String>(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                onSelected: (value) {
                  changeRole(user["id"], value);
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: "student",
                    child: Text("Make Student"),
                  ),
                  const PopupMenuItem(
                    value: "teacher",
                    child: Text("Make Teacher"),
                  ),
                  const PopupMenuItem(
                    value: "admin",
                    child: Text("Make Admin"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- BODY ----------------
  Widget buildBody() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (users.isEmpty) {
      return const Center(
        child: Text(
          "No users found",
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return Column(
      children: [
        buildHeader(),

        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ListView.builder(
              itemCount: users.length,
              itemBuilder: (_, i) => userCard(users[i]),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- MAIN ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F5),
      body: buildBody(),
    );
  }
}