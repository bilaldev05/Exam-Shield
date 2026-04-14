import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class StudentExamScreen extends StatefulWidget {
  final String examId;

  const StudentExamScreen({super.key, required this.examId});

  @override
  State<StudentExamScreen> createState() => _StudentExamState();
}

class _StudentExamState extends State<StudentExamScreen> {
  List<Map<String, dynamic>> questions = [];
  List<dynamic> answers = [];

  bool loading = true;
  int currentIndex = 0;

  Timer? timer;
  int remainingSeconds = 0;

  bool get timeUp => remainingSeconds <= 0;

  @override
  void initState() {
    super.initState();
    loadExam();
  }

  // ---------------- LOAD EXAM ----------------
  void loadExam() async {
    setState(() {
      loading = true;
      questions = [];
      answers = [];
      currentIndex = 0;
    });

    final data = await ApiService.getExam(widget.examId);

    if (!mounted) return;

    if (data == null || data["questions"] == null) {
      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to load exam ❌")),
      );
      return;
    }

    final durationMinutes = data["duration"] ?? 10;

    setState(() {
      questions = List<Map<String, dynamic>>.from(data["questions"]);
      answers = List.filled(questions.length, null);
      remainingSeconds = durationMinutes * 60;
      loading = false;
    });

    startTimer();
  }

  // ---------------- TIMER ----------------
  void startTimer() {
    timer?.cancel();

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;

      if (remainingSeconds <= 0) {
        t.cancel();
        submitExam();
      } else {
        setState(() => remainingSeconds--);
      }
    });
  }

  String formatTime(int sec) {
    return "${(sec ~/ 60).toString().padLeft(2, '0')}:${(sec % 60).toString().padLeft(2, '0')}";
  }

  // ---------------- ANSWERS ----------------
  void selectMCQ(int value) {
    if (timeUp) return;
    setState(() => answers[currentIndex] = value);
  }

  void updateText(String value) {
    if (timeUp) return;
    answers[currentIndex] = value;
  }

  // ---------------- SUBMIT ----------------
  void submitExam() async {
    timer?.cancel();

    final success = await ApiService.submitExam(
      widget.examId,
      answers,
    );

    if (!mounted) return;

    if (success) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text("Exam Submitted"),
          content: const Text("Your answers submitted successfully."),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text("OK"),
            )
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Submission failed ❌")),
      );
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    final q = questions.isNotEmpty ? questions[currentIndex] : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),

      // ---------------- APP BAR ----------------
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        title: const Text(
          "Exam",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: remainingSeconds < 60
                  ? Colors.red.shade50
                  : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              formatTime(remainingSeconds),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: remainingSeconds < 60 ? Colors.red : Colors.black87,
              ),
            ),
          )
        ],
      ),

      // ---------------- BODY ----------------
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // ---------------- PROGRESS ----------------
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Column(
                    children: [
                      LinearProgressIndicator(
                        value: questions.isEmpty
                            ? 0
                            : (currentIndex + 1) / questions.length,
                        color: Colors.red.shade300,
                        backgroundColor: Colors.grey.shade200,
                        minHeight: 6,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Question ${currentIndex + 1}/${questions.length}",
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          Text(
                            "${(((currentIndex + 1) / questions.length) * 100).toStringAsFixed(0)}%",
                            style: const TextStyle(color: Colors.grey),
                          ),
                        ],
                      )
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // ---------------- QUESTION ----------------
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 12,
                            color: Colors.black.withOpacity(0.05),
                          )
                        ],
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              q?["question"] ?? "",
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),

                            const SizedBox(height: 20),

                            // ---------------- MCQ ----------------
                            if (q?["options"] != null)
                              ...List.generate(q!["options"].length, (i) {
                                final selected =
                                    answers[currentIndex] == i;

                                return GestureDetector(
                                  onTap: timeUp ? null : () => selectMCQ(i),
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 10),
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? Colors.red.shade50
                                          : Colors.grey.shade50,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: selected
                                            ? Colors.red
                                            : Colors.grey.shade300,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          selected
                                              ? Icons.check_circle
                                              : Icons.circle_outlined,
                                          color:
                                              selected ? Colors.red : Colors.grey,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(q["options"][i]),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }),

                            // ---------------- DESCRIPTIVE ----------------
                            if (q?["options"] == null)
                              TextField(
                                enabled: !timeUp,
                                maxLines: 6,
                                onChanged: updateText,
                                decoration: InputDecoration(
                                  hintText: "Write your answer...",
                                  filled: true,
                                  fillColor: Colors.grey.shade100,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // ---------------- NAVIGATION ----------------
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.white,
                  child: Row(
                    children: [
                      OutlinedButton(
                        onPressed: timeUp || currentIndex == 0
                            ? null
                            : () => setState(() => currentIndex--),
                        child: const Text("Previous"),
                      ),
                      const Spacer(),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade400,
                        ),
                        onPressed: timeUp
                            ? null
                            : (currentIndex < questions.length - 1
                                ? () => setState(() => currentIndex++)
                                : submitExam),
                        child: Text(
                          currentIndex == questions.length - 1
                              ? "Submit"
                              : "Next",
                              style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
    );
  }
}