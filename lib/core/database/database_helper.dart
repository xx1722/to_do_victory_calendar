import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../models/victory_goal.dart';
import '../../models/victory_record.dart';
import '../constants/app_constants.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'victory_calendar.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDatabase,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    // 승리 목표 테이블
    await db.execute('''
      CREATE TABLE ${AppConstants.goalTableName} (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        date TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,
        completed_at TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // 승리 기록 테이블
    await db.execute('''
      CREATE TABLE ${AppConstants.recordTableName} (
        id TEXT PRIMARY KEY,
        date TEXT UNIQUE NOT NULL,
        completed_goals INTEGER NOT NULL DEFAULT 0,
        is_full_victory INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    // 인덱스 생성
    await db.execute('CREATE INDEX idx_goals_date ON ${AppConstants.goalTableName}(date)');
    await db.execute('CREATE INDEX idx_records_date ON ${AppConstants.recordTableName}(date)');
  }

  // 목표 관련 메서드
  Future<List<VictoryGoal>> getGoalsForDate(DateTime date) async {
    final db = await database;
    final dateString = _dateToString(date);
    
    final List<Map<String, dynamic>> maps = await db.query(
      AppConstants.goalTableName,
      where: 'date = ?',
      whereArgs: [dateString],
      orderBy: 'created_at ASC',
    );

    return List.generate(maps.length, (i) {
      return VictoryGoal.fromMap(maps[i]);
    });
  }

  Future<String> insertGoal(VictoryGoal goal, DateTime date) async {
    final db = await database;
    final goalMap = goal.toMap();
    goalMap['date'] = _dateToString(date);
    
    await db.insert(
      AppConstants.goalTableName,
      goalMap,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    
    return goal.id;
  }

  Future<void> updateGoal(VictoryGoal goal, DateTime date) async {
    final db = await database;
    final goalMap = goal.toMap();
    goalMap['date'] = _dateToString(date);
    
    await db.update(
      AppConstants.goalTableName,
      goalMap,
      where: 'id = ?',
      whereArgs: [goal.id],
    );
  }

  Future<void> deleteGoal(String goalId) async {
    final db = await database;
    await db.delete(
      AppConstants.goalTableName,
      where: 'id = ?',
      whereArgs: [goalId],
    );
  }

  Future<void> deleteGoalsForDate(DateTime date) async {
    final db = await database;
    final dateString = _dateToString(date);
    
    await db.delete(
      AppConstants.goalTableName,
      where: 'date = ?',
      whereArgs: [dateString],
    );
  }

  // 승리 기록 관련 메서드
  Future<VictoryRecord?> getRecordForDate(DateTime date) async {
    final goals = await getGoalsForDate(date);
    if (goals.isEmpty) return null;

    return VictoryRecord(
      date: date,
      goals: goals,
    );
  }

  Future<List<VictoryRecord>> getRecordsForMonth(DateTime month) async {
    final db = await database;
    final startDate = DateTime(month.year, month.month, 1);
    final endDate = DateTime(month.year, month.month + 1, 0);
    
    final List<Map<String, dynamic>> maps = await db.query(
      AppConstants.goalTableName,
      where: 'date BETWEEN ? AND ?',
      whereArgs: [_dateToString(startDate), _dateToString(endDate)],
      orderBy: 'date ASC',
    );

    // 날짜별로 그룹화
    final Map<String, List<VictoryGoal>> groupedGoals = {};
    for (final map in maps) {
      final date = map['date'];
      final goal = VictoryGoal.fromMap(map);
      
      if (groupedGoals[date] == null) {
        groupedGoals[date] = [];
      }
      groupedGoals[date]!.add(goal);
    }

    // VictoryRecord 리스트 생성
    final records = <VictoryRecord>[];
    for (final entry in groupedGoals.entries) {
      final date = _stringToDate(entry.key);
      final goals = entry.value;
      
      records.add(VictoryRecord(
        date: date,
        goals: goals,
      ));
    }

    return records;
  }

  Future<List<VictoryRecord>> getAllRecords() async {
    final db = await database;
    
    final List<Map<String, dynamic>> maps = await db.query(
      AppConstants.goalTableName,
      orderBy: 'date DESC, created_at ASC',
    );

    // 날짜별로 그룹화
    final Map<String, List<VictoryGoal>> groupedGoals = {};
    for (final map in maps) {
      final date = map['date'];
      final goal = VictoryGoal.fromMap(map);
      
      if (groupedGoals[date] == null) {
        groupedGoals[date] = [];
      }
      groupedGoals[date]!.add(goal);
    }

    // VictoryRecord 리스트 생성
    final records = <VictoryRecord>[];
    for (final entry in groupedGoals.entries) {
      final date = _stringToDate(entry.key);
      final goals = entry.value;
      
      records.add(VictoryRecord(
        date: date,
        goals: goals,
      ));
    }

    // 날짜 역순으로 정렬
    records.sort((a, b) => b.date.compareTo(a.date));
    
    return records;
  }

  // 스트릭 계산
  Future<int> getCurrentStreak() async {
    final records = await getAllRecords();
    if (records.isEmpty) return 0;

    int streak = 0;
    DateTime currentDate = DateTime.now();
    
    // 오늘부터 역순으로 연속 승리 계산
    for (int i = 0; i < records.length; i++) {
      final expectedDate = DateTime(
        currentDate.year,
        currentDate.month,
        currentDate.day - i,
      );
      
      final record = records.firstWhere(
        (r) => _isSameDate(r.date, expectedDate),
        orElse: () => VictoryRecord(date: expectedDate, goals: []),
      );
      
      if (record.isFullVictory) {
        streak++;
      } else {
        break;
      }
    }
    
    return streak;
  }

  // 이번 달 승리 통계
  Future<Map<String, int>> getMonthlyStats(DateTime month) async {
    final records = await getRecordsForMonth(month);
    
    int fullVictories = 0;
    int partialVictories = 0;
    int totalDays = 0;
    
    for (final record in records) {
      totalDays++;
      if (record.isFullVictory) {
        fullVictories++;
      } else if (record.completedGoals > 0) {
        partialVictories++;
      }
    }
    
    return {
      'fullVictories': fullVictories,
      'partialVictories': partialVictories,
      'totalDays': totalDays,
    };
  }

  // 유틸리티 메서드
  String _dateToString(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  DateTime _stringToDate(String dateString) {
    final parts = dateString.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  bool _isSameDate(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  // 데이터베이스 닫기
  Future<void> close() async {
    final db = await database;
    await db.close();
  }

  // 데이터베이스 초기화 (개발용)
  Future<void> deleteDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'victory_calendar.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}
