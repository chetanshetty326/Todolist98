class TaskItem {
  String id;
  String title;
  bool isCompleted;

  TaskItem({required this.id, required this.title, this.isCompleted = false});

  factory TaskItem.fromJson(String id, Map<String, dynamic> json) {
    return TaskItem(
      id: id,
      title: json['title'],
      isCompleted: json['isCompleted'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'isCompleted': isCompleted,
  };
}