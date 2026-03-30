import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:task/screens/text_field/custom_text_field.dart';
import 'package:task/widgets/add__group.dart';
import 'package:task/database/database_helper.dart';
import 'package:task/databse_model/task_model.dart';

class CreateTask extends StatefulWidget {
  TaskModel? task;

  CreateTask({super.key, this.task});

  @override
  State<CreateTask> createState() => _CreateTaskState();
}

class _CreateTaskState extends State<CreateTask> {
  late TextEditingController titleController = TextEditingController();
  late TextEditingController descriptionController = TextEditingController();

  DateTime selectedDate = DateTime.now();
  String selectedGroupName = "Default";
  Future<List<String>>? _groupsFuture;

  @override
  void initState() {
    super.initState();
    _refreshGroups();

    titleController = TextEditingController(text: widget.task?.title);
    descriptionController = TextEditingController(
      text: widget.task?.description,
    );
  }

  void _refreshGroups() {
    setState(() {
      _groupsFuture = DatabaseHelper.instance.getGroups();
    });
  }

  void _handleGroupSelection(String name) async {
    await DatabaseHelper.instance.insertGroup(name);

    setState(() {
      selectedGroupName = name;
    });

    _refreshGroups();

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Group '$name' selected!"),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void _saveTask() async {
    String title = titleController.text.trim();
    String desc = descriptionController.text.trim();

    if (title.isEmpty || desc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Title and Notes are required!"),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    bool isEdit = widget.task != null;

    if (isEdit) {

      TaskModel updatedTask = TaskModel(
        id: widget.task!.id,
        title: title,
        description: desc,
        time: DateFormat('EEEE, MMMM d, yyyy • hh:mm a').format(selectedDate),
        taskGroup: selectedGroupName,
        isCompleted: widget.task!.isCompleted,
      );

      await DatabaseHelper.instance.updateTask(updatedTask);
    } else {
      TaskModel newTask = TaskModel(
        title: title,
        description: desc,
        time: DateFormat('EEEE, MMMM d, yyyy • hh:mm a').format(selectedDate),
        taskGroup: selectedGroupName,
        isCompleted: 0,
      );

      await DatabaseHelper.instance.insertTask(newTask);
    }

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEdit
              ? "Task Updated Successfully!"
              : "Task Created Successfully!"
          ),
          backgroundColor: isEdit ? Colors.blueAccent : Colors.green,
        ),
      );
    }
  }

  void _showDateTimePicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (_) => Container(
        height: 300,
        color: const Color(0XFF0E192B),
        child: Column(
          children: [
            Container(
              color: Colors.white10,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "Done",
                      style: TextStyle(color: Colors.blueAccent),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoDatePicker(
                initialDateTime: selectedDate,
                mode: CupertinoDatePickerMode.dateAndTime,
                use24hFormat: false,
                onDateTimeChanged: (val) {
                  setState(() {
                    selectedDate = val;
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String formattedText = DateFormat(
      'EEEE, MMMM d, yyyy • hh:mm a',
    ).format(selectedDate);

    return Scaffold(
      backgroundColor: const Color(0XFF0E192B),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: Text(
          widget.task == null ? 'Create Task' : 'Update Task',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Task Group',
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 10),

            SizedBox(
              height: 45,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => _showGroupBottomSheet(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.add,
                        color: Colors.deepPurpleAccent,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  Expanded(
                    child: FutureBuilder<List<String>>(
                      future: _groupsFuture,
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) return const SizedBox();
                        final groups = snapshot.data!;

                        return ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: groups.length,
                          itemBuilder: (context, index) {
                            String groupName = groups[index];
                            bool isSelected = selectedGroupName == groupName;

                            return GestureDetector(
                              onTap: () =>
                                  setState(() => selectedGroupName = groupName),
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 15,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.deepPurpleAccent.withOpacity(0.3)
                                      : Colors.white12,
                                  borderRadius: BorderRadius.circular(10),
                                  border: isSelected
                                      ? Border.all(
                                          color: Colors.deepPurpleAccent,
                                        )
                                      : null,
                                ),
                                child: Center(
                                  child: Text(
                                    groupName,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            CustomTextField(controller: titleController, hint: 'Enter a title'),
            const SizedBox(height: 10),
            CustomTextField(
              controller: descriptionController,
              hint: 'Add some notes',
              maxLine: 3,
            ),

            const SizedBox(height: 20),
            GestureDetector(
              onTap: _showDateTimePicker,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 15,
                  horizontal: 15,
                ),
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.access_time,
                      color: Colors.deepPurpleAccent,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      formattedText,
                      style: const TextStyle(
                        color: Colors.deepPurpleAccent,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigoAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: _saveTask,
                child: Text(
                  widget.task == null ? "Create Task" : 'Update task',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showGroupBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0XFF0E192B),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: AddGroup(
                      onTap: () => _handleGroupSelection("Work"),
                      title: "Work",
                      icon: const Icon(
                        Icons.fitness_center,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AddGroup(
                      onTap: () => _handleGroupSelection("Personal"),
                      title: "Personal",
                      icon: const Icon(Icons.person, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: AddGroup(
                      onTap: () => _handleGroupSelection("Home"),
                      title: "Home",
                      icon: const Icon(Icons.home, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AddGroup(
                      onTap: () => _handleGroupSelection("Family"),
                      title: "Family",
                      icon: const Icon(
                        Icons.family_restroom,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}
