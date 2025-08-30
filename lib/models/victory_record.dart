import 'package:uuid/uuid.dart';
import 'victory_goal.dart';

class VictoryRecord {
  final String id;
  final DateTime date;
  final List<VictoryGoal> goals;
  final int completedGoals;
  final bool isFullVictory;
  final DateTime createdAt;

  VictoryRecord({
    String? id,
    required this.date,
    required this.goals,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        completedGoals = goals.where((goal) => goal.isCompleted).length,
        isFullVictory = goals.length == 3 && goals.every((goal) => goal.isCompleted),
        createdAt = createdAt ?? DateTime.now();

  // 승리 상태 계산
  VictoryStatus get victoryStatus {
    if (goals.isEmpty) return VictoryStatus.none;
    if (completedGoals == 0) return VictoryStatus.none;
    if (completedGoals == goals.length && goals.length == 3) return VictoryStatus.full;
    return VictoryStatus.partial;
  }

  // 승리 아이콘 반환
  String get victoryIcon {
    switch (victoryStatus) {
      case VictoryStatus.full:
        return '🏆';
      case VictoryStatus.partial:
        return '✅';
      case VictoryStatus.none:
        return '⚪';
    }
  }

  // 승리 퍼센티지 계산
  double get completionPercentage {
    if (goals.isEmpty) return 0.0;
    return completedGoals / goals.length;
  }

  // copyWith 메서드
  VictoryRecord copyWith({
    String? id,
    DateTime? date,
    List<VictoryGoal>? goals,
    DateTime? createdAt,
  }) {
    return VictoryRecord(
      id: id ?? this.id,
      date: date ?? this.date,
      goals: goals ?? this.goals,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // JSON 변환
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': _dateToString(date),
      'goals': goals.map((goal) => goal.toJson()).toList(),
      'completed_goals': completedGoals,
      'is_full_victory': isFullVictory ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory VictoryRecord.fromJson(Map<String, dynamic> json) {
    return VictoryRecord(
      id: json['id'],
      date: _stringToDate(json['date']),
      goals: (json['goals'] as List)
          .map((goalJson) => VictoryGoal.fromJson(goalJson))
          .toList(),
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  // 데이터베이스용 Map 변환 (goals는 별도 테이블로 관리)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': _dateToString(date),
      'completed_goals': completedGoals,
      'is_full_victory': isFullVictory ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory VictoryRecord.fromMap(Map<String, dynamic> map, List<VictoryGoal> goals) {
    return VictoryRecord(
      id: map['id'],
      date: _stringToDate(map['date']),
      goals: goals,
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  // 날짜를 문자열로 변환 (YYYY-MM-DD 형식)
  static String _dateToString(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // 문자열을 날짜로 변환
  static DateTime _stringToDate(String dateString) {
    final parts = dateString.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  // 오늘 날짜 문자열 반환
  static String todayString() {
    return _dateToString(DateTime.now());
  }

  // 날짜 문자열이 오늘인지 확인
  bool get isToday {
    final today = DateTime.now();
    return date.year == today.year &&
        date.month == today.month &&
        date.day == today.day;
  }

  @override
  String toString() {
    return 'VictoryRecord{id: $id, date: $date, goals: ${goals.length}, completedGoals: $completedGoals, isFullVictory: $isFullVictory}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VictoryRecord &&
        other.id == id &&
        other.date == date &&
        other.goals.length == goals.length &&
        other.completedGoals == completedGoals &&
        other.isFullVictory == isFullVictory;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        date.hashCode ^
        goals.length.hashCode ^
        completedGoals.hashCode ^
        isFullVictory.hashCode;
  }
}

// 승리 상태 열거형
enum VictoryStatus {
  none,     // 달성한 목표 없음
  partial,  // 일부 목표 달성
  full,     // 모든 목표 달성 (3개 완료)
}
