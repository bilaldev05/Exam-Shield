import 'package:flutter/material.dart';
import '../services/api_service.dart';

class TeacherCreateExam extends StatefulWidget {
  const TeacherCreateExam({super.key});

  @override
  State<TeacherCreateExam> createState() => _TeacherCreateExamState();
}

class _TeacherCreateExamState extends State<TeacherCreateExam> {
  final titleController = TextEditingController();
  final durationController = TextEditingController(text: "30");

  List<Map<String, dynamic>> questions = [];
  bool loading = false;

  // ---------------- THEME ----------------
  final bg = const Color(0xFFFFF5F5);
  final primary = Colors.red.shade300;

  // ---------------- LOAD ----------------
  void addMCQ() {
    setState(() {
      questions.add({
        "type": "mcq",
        "question": "",
        "options": ["", "", "", ""],
        "answer": 0,
      });
    });
  }

  void addDescriptive() {
    setState(() {
      questions.add({
        "type": "descriptive",
        "question": "",
        "model_answer": "",
      });
    });
  }

  void updateQuestion(int i, String v) {
    questions[i]["question"] = v;
  }

  void updateOption(int qi, int oi, String v) {
    questions[qi]["options"][oi] = v;
  }

  void setAnswer(int i, int v) {
    setState(() => questions[i]["answer"] = v);
  }

  void remove(int i) {
    setState(() => questions.removeAt(i));
  }

  // ---------------- CREATE ----------------
  void createExam() async {
    if (titleController.text.isEmpty || questions.isEmpty) return;

    setState(() => loading = true);

    await ApiService.createExam(
      titleController.text,
      int.parse(durationController.text),
      questions,
    );

    setState(() => loading = false);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text("Exam created successfully"),
        backgroundColor: Colors.red.shade300,
      ),
    );

    setState(() {
      questions.clear();
      titleController.clear();
    });
  }

  // ---------------- HEADER (LIKE ADMIN PANEL) ----------------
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
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Create Exam",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text(
            "Build MCQs & Descriptive questions",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- QUESTION CARD ----------------
  Widget questionCard(int i, Map q) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: Material(
        elevation: 3,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER ROW
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      q["type"].toString().toUpperCase(),
                      style: TextStyle(
                        color: Colors.red.shade400,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => remove(i),
                  )
                ],
              ),

              const SizedBox(height: 8),

              TextField(
                onChanged: (v) => updateQuestion(i, v),
                decoration: const InputDecoration(
                  hintText: "Enter question...",
                  border: UnderlineInputBorder(),
                ),
              ),

              const SizedBox(height: 12),

              // MCQ
              if (q["type"] == "mcq") ...[
                ...List.generate(4, (oi) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: TextField(
                      onChanged: (v) => updateOption(i, oi, v),
                      decoration: InputDecoration(
                        hintText: "Option ${oi + 1}",
                        border: const UnderlineInputBorder(),
                      ),
                    ),
                  );
                }),

                DropdownButton<int>(
                  value: q["answer"],
                  items: const [
                    DropdownMenuItem(value: 0, child: Text("A")),
                    DropdownMenuItem(value: 1, child: Text("B")),
                    DropdownMenuItem(value: 2, child: Text("C")),
                    DropdownMenuItem(value: 3, child: Text("D")),
                  ],
                  onChanged: (v) => setAnswer(i, v!),
                ),
              ],

              // DESCRIPTIVE
              if (q["type"] == "descriptive")
                TextField(
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: "Model answer...",
                    border: UnderlineInputBorder(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- MAIN UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,

      // HEADER LIKE ADMIN PANEL
      body: Column(
        children: [
          buildHeader(),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // EXAM INFO CARD
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                        )
                      ],
                    ),
                    child: Column(
                      children: [
                        TextField(
                          controller: titleController,
                          decoration: const InputDecoration(
                            labelText: "Exam Title",
                            border: OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: durationController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: "Duration (minutes)",
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Questions",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red.shade300,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: questions.length,
                    itemBuilder: (_, i) =>
                        questionCard(i, questions[i]),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade300,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: loading ? null : createExam,
                      child: loading
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                          : const Text("Create Exam",style: TextStyle(color: Colors.white),),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),

      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton(
            heroTag: "mcq",
            backgroundColor: Colors.red.shade300,
            onPressed: addMCQ,
            child: const Icon(Icons.check_box),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: "desc",
            backgroundColor: Colors.red.shade100,
            onPressed: addDescriptive,
            child: const Icon(Icons.notes),
          ),
        ],
      ),
    );
  }
}