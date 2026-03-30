class TaskModel {
  final int? id;
  final String title;
  final String description;
  final String time;
  final String taskGroup;
  final int isCompleted;

  TaskModel({
    this.id,
    required this.title,
    required this.description,
    required this.time,
    required this.taskGroup,
    this.isCompleted = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'time': time,
      'task_group': taskGroup,
      'is_completed': isCompleted,
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map) {
    return TaskModel(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      time: map['time'],
      taskGroup: map['task_group'],

      isCompleted: map['is_completed'] ?? 0,
    );
  }
}