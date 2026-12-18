class UserNote {
  final String id;
  final String text;
  final bool isDone;

  const UserNote({
    required this.id,
    required this.text,
    this.isDone = false,
  });

  UserNote copyWith({
    String? id,
    String? text,
    bool? isDone,
  }) {
    return UserNote(
      id: id ?? this.id,
      text: text ?? this.text,
      isDone: isDone ?? this.isDone,
    );
  }

  factory UserNote.fromJson(Map<String, dynamic> json) {
    return UserNote(
      id: (json['id'] as String?) ?? '',
      text: (json['text'] as String?) ?? '',
      isDone: (json['isDone'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'isDone': isDone,
    };
  }
}
