import 'package:uuid/uuid.dart';

class VictoryGoal {
  final String id;
  final String title;
  final DateTime createdAt;
  final bool isCompleted;
  final DateTime? completedAt;

  VictoryGoal({
    String? id,
    required this.title,
    DateTime? createdAt,
    this.isCompleted = false,
    this.completedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  // copyWith 메서드
  VictoryGoal copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    bool? isCompleted,
    DateTime? completedAt,
  }) {
    return VictoryGoal(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
    );
  }

  // JSON 변환
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'created_at': createdAt.toIso8601String(),
      'is_completed': isCompleted ? 1 : 0,
      'completed_at': completedAt?.toIso8601String(),
    };
  }

  factory VictoryGoal.fromJson(Map<String, dynamic> json) {
    return VictoryGoal(
      id: json['id'],
      title: json['title'],
      createdAt: DateTime.parse(json['created_at']),
      isCompleted: json['is_completed'] == 1,
      completedAt: json['completed_at'] != null 
          ? DateTime.parse(json['completed_at']) 
          : null,
    );
  }

  // 데이터베이스용 Map 변환
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'created_at': createdAt.toIso8601String(),
      'is_completed': isCompleted ? 1 : 0,
      'completed_at': completedAt?.toIso8601String(),
    };
  }

  factory VictoryGoal.fromMap(Map<String, dynamic> map) {
    return VictoryGoal(
      id: map['id'],
      title: map['title'],
      createdAt: DateTime.parse(map['created_at']),
      isCompleted: map['is_completed'] == 1,
      completedAt: map['completed_at'] != null 
          ? DateTime.parse(map['completed_at']) 
          : null,
    );
  }

  @override
  String toString() {
    return 'VictoryGoal{id: $id, title: $title, createdAt: $createdAt, isCompleted: $isCompleted, completedAt: $completedAt}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VictoryGoal &&
        other.id == id &&
        other.title == title &&
        other.createdAt == createdAt &&
        other.isCompleted == isCompleted &&
        other.completedAt == completedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        createdAt.hashCode ^
        isCompleted.hashCode ^
        completedAt.hashCode;
  }
}
