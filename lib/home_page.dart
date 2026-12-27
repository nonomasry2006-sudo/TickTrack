import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/adapters.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController taskController = TextEditingController();
  final Box<String> tasksBox = Hive.box<String>("tasks");
  final Box<bool> completedBox = Hive.box<bool>("completed");

  void addTask() {
    if (taskController.text.isEmpty) return;
    tasksBox.add(taskController.text.trim());
    setState(() {});
    taskController.clear();
  }

  void deleteTask(int index) {
    tasksBox.deleteAt(index);
    completedBox.delete(index);
    setState(() {});
  }

  void clearAllTasks() {
    tasksBox.clear();
    completedBox.clear();
    setState(() {});
  }

  void toggleCompletion(int index) {
    setState(() {
      final bool currentState = completedBox.get(index) ?? false;
      completedBox.put(index, !currentState);
    });
  }

  int getCompletedCount() {
    return completedBox.values.where((v) => v).length;
  }

  @override
  Widget build(BuildContext context) {
    final bool hasTasks = tasksBox.isNotEmpty;
    final int totalTasks = tasksBox.length;
    final int completedCount = getCompletedCount();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 0.8,
            colors: [
              const Color.fromARGB(255, 216, 216, 216),
              const Color.fromARGB(255, 195, 194, 194),
            ],
            stops: const [0.0, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(hasTasks, totalTasks, completedCount),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      if (!hasTasks)
                        Expanded(
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.checklist_rounded,
                                  size: 80,
                                  color: Colors.grey.shade300,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  "No tasks yet",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "Add a new task below",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        Expanded(
                          child: ListView.separated(
                            physics: const BouncingScrollPhysics(),
                            itemBuilder: (context, index) {
                              final String? task = tasksBox.getAt(index);
                              final bool isCompleted = completedBox.get(index) ?? false;

                              return Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color.fromRGBO(255, 255, 255, 0.9),
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.shade200,
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () => toggleCompletion(index),
                                      child: Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: isCompleted
                                                ? const Color(0xff393433)
                                                : Colors.grey.shade300,
                                            width: 2,
                                          ),
                                          color: isCompleted
                                              ? const Color(0xff393433)
                                              : Colors.transparent,
                                        ),
                                        child: isCompleted
                                            ? const Icon(
                                                Icons.check,
                                                color: Colors.white,
                                                size: 16,
                                              )
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Text(
                                        task ?? "",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: const Color(0xff1A1A1A),
                                          decoration: isCompleted
                                              ? TextDecoration.lineThrough
                                              : TextDecoration.none,
                                          decorationColor: Colors.grey.shade900,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => deleteTask(index),
                                      icon: Icon(
                                        Icons.delete_outline,
                                        color: Colors.grey.shade400,
                                        size: 22,
                                      ),
                                      splashRadius: 20,
                                      tooltip: "Delete task",
                                    ),
                                  ],
                                ),
                              );
                            },
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: 12),
                            itemCount: tasksBox.length,
                          ),
                        ),
                      const SizedBox(height: 16),
                      _buildInputField(),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(bool hasTasks, int totalTasks, int completedCount) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "My Tasks",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(0xff1A1A1A),
                  ),
                ),
                if (hasTasks)
                  Text(
                    "$completedCount of $totalTasks completed",
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: Color(0xff777777),
                    ),
                  ),
              ],
            ),
          ),
          if (hasTasks)
            IconButton(
              onPressed: () => _showClearAllDialog(context),
              icon: const Icon(
                Icons.delete_sweep_outlined,
                color: Color(0xff999999),
                size: 24,
              ),
              tooltip: "Clear all tasks",
            ),
        ],
      ),
    );
  }

  Widget _buildInputField() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(255, 255, 255, 0.9),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: taskController,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xff1A1A1A),
              ),
              decoration: InputDecoration(
                hintText: "Write a task...",
                hintStyle: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey.shade400,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              onSubmitted: (_) => addTask(),
            ),
          ),
          Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xff393433),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              onPressed: addTask,
              icon: const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 24,
              ),
              tooltip: "Add task",
            ),
          ),
        ],
      ),
    );
  }

  void _showClearAllDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Clear all tasks?"),
        content: const Text(
          "This action cannot be undone. All tasks will be permanently deleted.",
          style: TextStyle(color: Color(0xff666666)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              "Cancel",
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          TextButton(
            onPressed: () {
              clearAllTasks();
              Navigator.pop(context);
            },
            child: const Text(
              "Clear All",
              style: TextStyle(color: Color(0xff393433)),
            ),
          ),
        ],
      ),
    );
  }
}