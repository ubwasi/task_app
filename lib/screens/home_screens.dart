import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:task/database/database_helper.dart';
import 'package:task/databse_model/task_model.dart';
import 'package:task/screens/create_task.dart';
import 'package:task/screens/g_roup_details_page.dart';
import '../widgets/small_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  void _refresh() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const  Color(0XFF0E192B),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.deepPurpleAccent,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) =>  CreateTask()),
          );
          _refresh();
        },
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: FutureBuilder<List<String>>(
                future: DatabaseHelper.instance.getGroups(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const SizedBox();
                  final groups = snapshot.data!;

                  return GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing:9,
                      mainAxisSpacing: 5,
                      childAspectRatio: 1.6,
                    ),
                    itemCount: groups.length + 1,
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        return SmallCard(
                          title: "Create\nNew Group",
                          isAction: true,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => CreateTask()),
                            );
                            _refresh();
                          },
                        );
                      }
                      String groupName = groups[index - 1];

                      return FutureBuilder<Map<String, dynamic>>(
                        future: DatabaseHelper.instance.getGroupTaskStats(groupName),
                        builder: (context, statsSnapshot) {
                          double progress = 0.0;
                          String taskCountText = "0/0 tasks";

                          if (statsSnapshot.hasData) {
                            final stats = statsSnapshot.data!;
                            progress = stats['progress'];
                            taskCountText = "${stats['completed']}/${stats['total']} tasks";
                          }

                          return SmallCard(
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => GroupDetailsPage(groupName: groupName),
                                ),
                              );
                              _refresh();
                            },
                            title: groupName,
                            icon: Icons.business_center_outlined,
                            progress: progress,
                            taskCount: taskCountText,
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFF1C1C23),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Today's Tasks",
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 15),

                    FutureBuilder<List<TaskModel>>(
                      future: DatabaseHelper.instance.getAllTasks(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                        final tasks = snapshot.data!;

                        if (tasks.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Center(child: Text("No tasks for today", style: TextStyle(color: Colors.grey))),
                          );
                        }

                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: tasks.length,
                          itemBuilder: (context, index) {
                            final task = tasks[index];
                            return _buildTaskItem(task);
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskItem(TaskModel task) {
    bool isDone = task.isCompleted == 1;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          InkWell(
            onTap: () async {
              int newStatus = isDone ? 0 : 1;
              await DatabaseHelper.instance.updateTaskStatus(task.id!, newStatus);
              _refresh();
            },
            child: Icon(
              isDone ? Icons.check_circle : Icons.radio_button_unchecked,
              color: isDone ? Colors.green : Colors.grey.shade600,
              size: 26,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    decoration: isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                Text(
                  "${task.taskGroup} • ${task.description}",
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () async {
              await DatabaseHelper.instance.deleteTaskWithGroupCheck(task.id!, task.taskGroup);
              _refresh();
            },
            icon: const Icon(Icons.delete_outline, color: Colors.grey, size: 20),
          ),
        ],
      ),
    );
  }


  Widget _buildHeader(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 20, right: 20, top: 50, bottom: 20),
      decoration: const BoxDecoration(
        color: Color(0xFF1C1C23),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(35),
          bottomRight: Radius.circular(35),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 55,
            height: 55,
            decoration: BoxDecoration(
              color: const Color(0xFFE91E63),
              shape: BoxShape.circle,
              image: user?.photoURL != null
                  ? DecorationImage(
                image: NetworkImage(user!.photoURL!),
                fit: BoxFit.cover,
              )
                  : null,
            ),
            child: user?.photoURL == null
                ? const Center(
              child: Icon(Icons.person, color: Colors.white, size: 30),
            )
                : null,
          ),
          const SizedBox(width: 15),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Hello,",
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
              Text(
                user?.displayName ?? "Guest User",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}