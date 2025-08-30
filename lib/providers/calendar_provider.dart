import 'package:flutter/foundation.dart';
import '../models/victory_record.dart';
import '../core/database/database_helper.dart';

class CalendarProvider extends ChangeNotifier {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  
  List<VictoryRecord> _records = [];
  DateTime _selectedMonth = DateTime.now();
  DateTime _selectedDate = DateTime.now();
  int _currentStreak = 0;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<VictoryRecord> get records => _records;
  DateTime get selectedMonth => _selectedMonth;
  DateTime get selectedDate => _selectedDate;
  int get currentStreak => _currentStreak;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // 선택된 날짜의 기록 가져오기
  VictoryRecord? get selectedDateRecord {
    return _records.firstWhere(
      (record) => _isSameDate(record.date, _selectedDate),
      orElse: () => VictoryRecord(date: _selectedDate, goals: []),
    );
  }

  // 월별 통계
  Map<String, int> get monthlyStats {
    int fullVictories = 0;
    int partialVictories = 0;
    int totalDays = 0;

    for (final record in _records) {
      if (record.goals.isNotEmpty) {
        totalDays++;
        if (record.isFullVictory) {
          fullVictories++;
        } else if (record.completedGoals > 0) {
          partialVictories++;
        }
      }
    }

    return {
      'fullVictories': fullVictories,
      'partialVictories': partialVictories,
      'totalDays': totalDays,
      'successRate': totalDays > 0 ? ((fullVictories / totalDays) * 100).round() : 0,
    };
  }

  // 초기화
  Future<void> initialize() async {
    await loadMonthlyRecords(_selectedMonth);
    await loadCurrentStreak();
  }

  // 월 변경
  void changeMonth(DateTime month) {
    if (_selectedMonth.year != month.year || _selectedMonth.month != month.month) {
      _selectedMonth = month;
      loadMonthlyRecords(month);
    }
  }

  // 날짜 선택
  void selectDate(DateTime date) {
    _selectedDate = date;
    
    // 다른 월을 선택한 경우 해당 월 로드
    if (_selectedMonth.year != date.year || _selectedMonth.month != date.month) {
      changeMonth(date);
    } else {
      notifyListeners();
    }
  }

  // 월별 기록 로드
  Future<void> loadMonthlyRecords(DateTime month) async {
    try {
      _setLoading(true);
      _clearError();
      
      final records = await _databaseHelper.getRecordsForMonth(month);
      _records = records;
      
      notifyListeners();
    } catch (e) {
      _setError('캘린더 데이터를 불러오는데 실패했습니다: $e');
    } finally {
      _setLoading(false);
    }
  }

  // 현재 스트릭 로드
  Future<void> loadCurrentStreak() async {
    try {
      _clearError();
      
      final streak = await _databaseHelper.getCurrentStreak();
      _currentStreak = streak;
      
      notifyListeners();
    } catch (e) {
      _setError('스트릭 데이터를 불러오는데 실패했습니다: $e');
    }
  }

  // 특정 날짜의 기록 가져오기
  VictoryRecord? getRecordForDate(DateTime date) {
    try {
      return _records.firstWhere(
        (record) => _isSameDate(record.date, date),
      );
    } catch (e) {
      return null;
    }
  }

  // 날짜에 대한 승리 아이콘 반환
  String getVictoryIconForDate(DateTime date) {
    final record = getRecordForDate(date);
    if (record == null || record.goals.isEmpty) return '';
    
    return record.victoryIcon;
  }

  // 날짜에 대한 승리 상태 반환
  VictoryStatus getVictoryStatusForDate(DateTime date) {
    final record = getRecordForDate(date);
    if (record == null || record.goals.isEmpty) return VictoryStatus.none;
    
    return record.victoryStatus;
  }

  // 오늘로 이동
  void goToToday() {
    final today = DateTime.now();
    selectDate(today);
    changeMonth(today);
  }

  // 이전 달로 이동
  void goToPreviousMonth() {
    final previousMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    changeMonth(previousMonth);
  }

  // 다음 달로 이동
  void goToNextMonth() {
    final nextMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    changeMonth(nextMonth);
  }

  // 데이터 새로고침 (다른 화면에서 데이터가 변경되었을 때)
  Future<void> refresh() async {
    await loadMonthlyRecords(_selectedMonth);
    await loadCurrentStreak();
  }

  // 특정 날짜가 오늘인지 확인
  bool isToday(DateTime date) {
    final today = DateTime.now();
    return _isSameDate(date, today);
  }

  // 특정 날짜가 선택된 날짜인지 확인
  bool isSelectedDate(DateTime date) {
    return _isSameDate(date, _selectedDate);
  }

  // 특정 날짜가 이번 달에 속하는지 확인
  bool isInCurrentMonth(DateTime date) {
    return date.year == _selectedMonth.year && date.month == _selectedMonth.month;
  }

  // 월 이름 반환
  String get monthName {
    const monthNames = [
      '1월', '2월', '3월', '4월', '5월', '6월',
      '7월', '8월', '9월', '10월', '11월', '12월'
    ];
    return monthNames[_selectedMonth.month - 1];
  }

  // 연도와 월 반환
  String get yearAndMonth {
    return '${_selectedMonth.year}년 $monthName';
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
