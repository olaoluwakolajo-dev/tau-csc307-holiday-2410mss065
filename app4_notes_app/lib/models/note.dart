
class Note {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isPinned;
  final bool isCompleted;
  final bool isTask;

  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.updatedAt,
    this.isPinned = false,
    this.isCompleted = false,
    this.isTask = false,
  });

  // Create a new note.
  factory Note.create({
    required String title,
    required String body,
    bool isTask = false,
  }) {
    final now = DateTime.now();

    return Note(
      id: now.microsecondsSinceEpoch.toString(),
      title: title,
      body: body,
      createdAt: now,
      updatedAt: now,
      isTask: isTask,
    );
  }

  // Convert note data into JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isPinned': isPinned,
      'isCompleted': isCompleted,
      'isTask': isTask,
    };
  }

  // Restore a note from JSON.
  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      createdAt: DateTime.tryParse(
        json['createdAt']?.toString() ?? '',
      ) ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(
        json['updatedAt']?.toString() ?? '',
      ) ??
          DateTime.now(),
      isPinned: json['isPinned'] == true,
      isCompleted: json['isCompleted'] == true,
      isTask: json['isTask'] == true,
    );
  }

  // Create an updated copy of a note.
  Note copyWith({
    String? title,
    String? body,
    DateTime? updatedAt,
    bool? isPinned,
    bool? isCompleted,
    bool? isTask,
  }) {
    return Note(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
      isCompleted: isCompleted ?? this.isCompleted,
      isTask: isTask ?? this.isTask,
    );
  }
}

