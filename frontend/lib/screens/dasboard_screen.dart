import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'admin_panel.dart';
import 'teacher_create_exam.dart';
import 'student_exam_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String role;

  const DashboardScreen({super.key, required this.role});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List exams = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    if (widget.role == "student") {
      loadExams();
    }
  }

  // ---------------- LOAD EXAMS ----------------
  void loadExams() async {
    exams = await ApiService.getExams();

    if (!mounted) return;

    setState(() {
      loading = false;
    });
  }

  // ---------------- START EXAM ----------------
  void startExam(String examId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentExamScreen(examId: examId),
      ),
    );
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            "Welcome 👋",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text(
            "Ready to take your exams?",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- EXAM CARD ----------------
  Widget examCard(Map exam) {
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
              // LEFT ICON
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.description, color: Colors.red.shade400),
              ),

              const SizedBox(width: 14),

              // TEXT
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      exam["title"] ?? "",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Duration: ${exam["duration"]} mins",
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              // BUTTON
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade400,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 0,
                ),
                onPressed: () => startExam(exam["_id"]),
                child: const Text("Start"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- STUDENT UI ----------------
  Widget studentUI() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (exams.isEmpty) {
      return const Center(
        child: Text(
          "No exams available",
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
              itemCount: exams.length,
              itemBuilder: (_, i) => examCard(exams[i]),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- MAIN BUILD ----------------
  @override
  Widget build(BuildContext context) {
    if (widget.role == "student") {
      return Scaffold(
        backgroundColor: const Color(0xFFFFF5F5),
        body: studentUI(),
      );
    }

    if (widget.role == "teacher") {
      return const TeacherCreateExam();
    }

    if (widget.role == "admin") {
      return const AdminPanel();
    }

    return const Scaffold(
      body: Center(child: Text("Unknown role")),
    );
  }
}