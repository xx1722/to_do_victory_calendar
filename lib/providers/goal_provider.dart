import 'package:flutter/foundation.dart';
import '../models/victory_goal.dart';
import '../models/victory_record.dart';
import '../core/database/database_helper.dart';
import '../core/constants/app_constants.dart';

class GoalProvider extends ChangeNotifier {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  
  List<VictoryGoal> _todayGoals = [];
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<VictoryGoal> get todayGoals => _todayGoals;
  DateTime get selectedDate => _selectedDate;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  int get completedGoalsCount => _todayGoals.where((goal) => goal.isCompleted).length;
  bool get canAddMoreGoals => _todayGoals.length < AppConstants.maxGoalsPerDay;
  bool get isAllCompleted => _todayGoals.isNotEmpty && _todayGoals.every((goal) => goal.isCompleted);
  
  // 승리 상태 계산
  VictoryStatus get todayVictoryStatus {
    if (_todayGoals.isEmpty) return VictoryStatus.none;
    final completedCount = completedGoalsCount;
    if (completedCount == 0) return VictoryStatus.none;
    if (completedCount == _todayGoals.length && _todayGoals.length == AppConstants.maxGoalsPerDay) {
      return VictoryStatus.full;
    }
    return VictoryStatus.partial;
  }

  // 승리 메시지 가져오기
  String get victoryMessage {
    switch (completedGoalsCount) {
      case 1:
        return AppConstants.victoryMessages[0];
      case 2:
        return AppConstants.victoryMessages[1];
      case 3:
        return AppConstants.victoryMessages[2];
      default:
        return '';
    }
  }

  // 초기화
  Future<void> initialize() async {
    await loadTodayGoals();
  }

  // 오늘의 목표 로드
  Future<void> loadTodayGoals() async {
    await _loadGoalsForDate(_selectedDate);
  }

  // 특정 날짜의 목표 로드
  Future<void> loadGoalsForDate(DateTime date) async {
    _selectedDate = date;
    await _loadGoalsForDate(date);
  }

  Future<void> _loadGoalsForDate(DateTime date) async {
    try {
      _setLoading(true);
      _clearError();
      
      final goals = await _databaseHelper.getGoalsForDate(date);
      _todayGoals = goals;
      
      notifyListeners();
    } catch (e) {
      _setError('목표를 불러오는데 실패했습니다: $e');
    } finally {
      _setLoading(false);
    }
  }

  // 목표 추가
  Future<bool> addGoal(String title) async {
    if (title.trim().isEmpty) {
      _setError('목표를 입력해주세요');
      return false;
    }

    if (!canAddMoreGoals) {
      _setError('하루 최대 ${AppConstants.maxGoalsPerDay}개의 목표만 설정할 수 있어요');
      return false;
    }

    try {
      _clearError();
      
      final goal = VictoryGoal(title: title.trim());
      await _databaseHelper.insertGoal(goal, _selectedDate);
      
      // 로컬 리스트에 추가
      _todayGoals.add(goal);
      notifyListeners();
      
      return true;
    } catch (e) {
      _setError('목표 추가에 실패했습니다: $e');
      return false;
    }
  }

  // 목표 완료/미완료 토글
  Future<bool> toggleGoalCompletion(String goalId) async {
    try {
      _clearError();
      
      final goalIndex = _todayGoals.indexWhere((goal) => goal.id == goalId);
      if (goalIndex == -1) {
        _setError('목표를 찾을 수 없습니다');
        return false;
      }

      final goal = _todayGoals[goalIndex];
      final updatedGoal = goal.copyWith(
        isCompleted: !goal.isCompleted,
        completedAt: !goal.isCompleted ? DateTime.now() : null,
      );

      await _databaseHelper.updateGoal(updatedGoal, _selectedDate);
      
      // 로컬 리스트 업데이트
      _todayGoals[goalIndex] = updatedGoal;
      notifyListeners();
      
      return true;
    } catch (e) {
      _setError('목표 상태 변경에 실패했습니다: $e');
      return false;
    }
  }

  // 목표 수정
  Future<bool> updateGoal(String goalId, String newTitle) async {
    if (newTitle.trim().isEmpty) {
      _setError('목표를 입력해주세요');
      return false;
    }

    try {
      _clearError();
      
      final goalIndex = _todayGoals.indexWhere((goal) => goal.id == goalId);
      if (goalIndex == -1) {
        _setError('목표를 찾을 수 없습니다');
        return false;
      }

      final goal = _todayGoals[goalIndex];
      final updatedGoal = goal.copyWith(title: newTitle.trim());

      await _databaseHelper.updateGoal(updatedGoal, _selectedDate);
      
      // 로컬 리스트 업데이트
      _todayGoals[goalIndex] = updatedGoal;
      notifyListeners();
      
      return true;
    } catch (e) {
      _setError('목표 수정에 실패했습니다: $e');
      return false;
    }
  }

  // 목표 삭제
  Future<bool> deleteGoal(String goalId) async {
    try {
      _clearError();
      
      await _databaseHelper.deleteGoal(goalId);
      
      // 로컬 리스트에서 제거
      _todayGoals.removeWhere((goal) => goal.id == goalId);
      notifyListeners();
      
      return true;
    } catch (e) {
      _setError('목표 삭제에 실패했습니다: $e');
      return false;
    }
  }

  // 특정 날짜의 모든 목표 삭제
  Future<bool> deleteAllGoalsForDate(DateTime date) async {
    try {
      _clearError();
      
      await _databaseHelper.deleteGoalsForDate(date);
      
      // 선택된 날짜가 삭제 대상이면 로컬 리스트도 클리어
      if (_isSameDate(date, _selectedDate)) {
        _todayGoals.clear();
        notifyListeners();
      }
      
      return true;
    } catch (e) {
      _setError('목표 삭제에 실패했습니다: $e');
      return false;
    }
  }

  // 오늘 날짜로 이동
  void goToToday() {
    final today = DateTime.now();
    if (!_isSameDate(_selectedDate, today)) {
      loadGoalsForDate(today);
    }
  }

  // 날짜가 오늘인지 확인
  bool get isSelectedDateToday {
    final today = DateTime.now();
    return _isSameDate(_selectedDate, today);
  }

  // 과거 날짜인지 확인 (수정 불가능)
  bool get isSelectedDateInPast {
    final today = DateTime.now();
    return _selectedDate.isBefore(DateTime(today.year, today.month, today.day));
  }

  // 유틸리티 메서드
  bool _isSameDate(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  // 에러 메시지 클리어
  void clearError() {
    _clearError();
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
