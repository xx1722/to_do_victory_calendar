class AppConstants {
  // 앱 정보
  static const String appName = 'Daily3';
  static const String appVersion = '1.0.0';
  
  // 목표 관련 상수
  static const int maxGoalsPerDay = 3;
  static const String goalTableName = 'victory_goals';
  static const String recordTableName = 'victory_records';
  
  // 기본 애니메이션 지속 시간 (밀리초)
  static const int victoryAnimationDuration = 1000;
  static const int checkAnimationDuration = 300;
  
  // 승리 메시지
  static const List<String> victoryMessages = [
    '🎉 첫 번째 승리! 멋져요!',
    '🔥 두 번째 승리! 계속 달려보세요!',
    '🏆 완벽한 승리! 오늘도 성공했어요!',
  ];
  
  static const List<String> completeMessages = [
    '🌟 오늘도 완벽한 하루였어요!',
    '🎯 3승 달성! 당신은 진정한 승리자입니다!',
    '⭐ 모든 목표를 달성했어요! 축하합니다!',
  ];
  
  static const List<String> streakMessages = [
    '🔥 연속 승리 중! 대단해요!',
    '💪 승리 스트릭이 계속되고 있어요!',
    '🚀 멈출 수 없는 승리의 기세!',
  ];
}
