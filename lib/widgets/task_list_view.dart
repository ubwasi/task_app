import 'package:flutter/material.dart';
import 'package:task/database/database_helper.dart';
import 'package:task/databse_model/task_model.dart';

import '../screens/create_task.dart';

class TaskListView extends StatefulWidget {
  final String groupName;
  final bool isCompleted;

  const TaskListView({
    super.key,
    required this.groupName,
    required this.isCompleted,
  });

  @override
  State<TaskListView> createState() => _TaskListViewState();
}

class _TaskListViewState extends State<TaskListView> {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<TaskModel>>(
      future: DatabaseHelper.instance.getTasksByGroup(widget.groupName),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text("No tasks found", style: TextStyle(color: Colors.grey)),
          );
        }

        final allTasks = snapshot.data!;
        final tasks = allTasks.where((task) {
          return (task.isCompleted == 1) == widget.isCompleted;
        }).toList();

        if (tasks.isEmpty) {
          return const Center(
            child: Text("No tasks here", style: TextStyle(color: Colors.grey)),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white12,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.time,
                    style: const TextStyle(color: Colors.indigoAccent, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      InkWell(
                        onTap: () async {
                          int newStatus = widget.isCompleted ? 0 : 1;
                          await DatabaseHelper.instance.updateTaskStatus(task.id!, newStatus);
                          setState(() {});
                        },
                        child: Icon(
                          widget.isCompleted
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: widget.isCompleted ? Colors.green : Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              task.title,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                decoration: widget.isCompleted
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            Text(
                              task.description,
                              style: const TextStyle(color: Colors.grey, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => CreateTask(task: task),
                                ),
                              );

                              setState(() {});
                            },
                            icon: const Icon(Icons.edit, color: Colors.blueAccent, size: 20),
                          ),
                          IconButton(
                            onPressed: () async {
                              await DatabaseHelper.instance.deleteTaskWithGroupCheck(
                                  task.id!,
                                  task.taskGroup
                              );

                              setState(() {});
                            },
                            icon: const Icon(Icons.delete_outline, color: Colors.grey, size: 20),
                          )
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}