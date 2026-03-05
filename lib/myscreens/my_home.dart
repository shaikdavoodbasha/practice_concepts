import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:my_app/myscreens/my_add.dart';
import 'package:my_app/myscreens/my_status.dart';
import 'package:my_app/myscreens/my_timer.dart';
import 'package:my_app/providers/my_providers.dart';
import 'package:provider/provider.dart';

class My_Home extends StatelessWidget {
  const My_Home({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final allTask_Provider = Provider.of<My_Providers>(context);
    final completedTasks = allTask_Provider.tasks1
        .where((task) => task.isCompleted)
        .length;
    final totalTasks = allTask_Provider.tasks1.length;
    final progress = totalTasks > 0 ? completedTasks / totalTasks : 0.0;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF41295A),
                Color(0xFF2F0743),
              ],
            ),
            // borderRadius: const BorderRadius.only(
            //   bottomLeft: Radius.circular(30),
            //   bottomRight: Radius.circular(30),
            // ),
          ),
        ),
        title: const Text(
          "My Tasks",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 24,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              // color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(15),
            ),
            child: IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const My_Timer()),
                );
              },
              icon: const Icon(Icons.timer_outlined, size: 22),
              color: Colors.white,
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              // color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(15),
            ),
            child: IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const My_Stats()),
                );
              },
              icon: const Icon(Icons.analytics_outlined, size: 22),
              color: Colors.white,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress Section
          Container(
            margin: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF41295A), Color(0xFF2F0743)],
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF41295A).withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Today's Progress",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        "$completedTasks/$totalTasks",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.white.withOpacity(0.3),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "${(progress * 100).toStringAsFixed(0)}% Complete",
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    Text(
                      "${totalTasks - completedTasks} remaining",
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Tasks Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "All Tasks",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3142),
                  ),
                ),
                if (totalTasks > 0)
                  TextButton.icon(
                    onPressed: () {
                      // Clear completed tasks action
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text("Clear Completed?"),
                          content: const Text(
                            "Are you sure you want to clear all completed tasks?",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text("Cancel"),
                            ),
                            TextButton(
                              onPressed: () {
                                allTask_Provider.clearCompleted();
                                Navigator.pop(ctx);
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                              child: const Text("Clear"),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.auto_delete_outlined, size: 18),
                    label: const Text("Clear Completed"),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF41295A),
                    ),
                  ),
              ],
            ),
          ),

          // Tasks List
          Expanded(
            child: allTask_Provider.tasks1.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(30),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.1),
                                blurRadius: 20,
                                spreadRadius: 5,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.task_outlined,
                            size: 60,
                            color: Color(0xFF41295A),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          "No tasks yet",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D3142),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "Tap the + button to add a new task",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: allTask_Provider.tasks1.length,
                    itemBuilder: (context, index) {
                      final task = allTask_Provider.tasks1[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: task.isCompleted
                                    ? const Color(0xFF41295A)
                                    : Colors.grey.shade300,
                                width: 2,
                              ),
                            ),
                            child: Checkbox(
                              value: task.isCompleted,
                              onChanged: (_) {
                                allTask_Provider.toggle(task.id);
                              },
                              shape: const CircleBorder(),
                              activeColor: const Color(0xFF41295A),
                              checkColor: Colors.white,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                          title: Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF2D3142),
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              decorationColor: Colors.grey,
                              decorationThickness: 2,
                            ),
                          ),
                          subtitle: task.isCompleted
                              ? const Text(
                                  "Completed",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF41295A),
                                  ),
                                )
                              : null,
                          trailing: Container(
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: IconButton(
                              onPressed: () {
                                allTask_Provider.my_task_delete(task.id);
                              },
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 20,
                              ),
                              color: Colors.red.shade400,
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(10),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const My_Add_Task()),
          );
        },
        icon: const Icon(Icons.add, size: 24, color: Colors.white),
        label: const Text(
          "Add Task",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        backgroundColor: const Color(0xFF41295A),
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
    );
  }
}

// Add this extension to your My_Providers class
extension on My_Providers {
  void clearCompleted() {
    // Add this method to your provider class
    tasks1.removeWhere((task) => task.isCompleted);
    notifyListeners();
  }
}
