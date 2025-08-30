class AppStrings {
  // 앱 이름 및 기본 문구
  static const String appName = 'Daily3';
  static const String appSlogan = '오늘에 집중하세요. 하루하루 승리하세요.';
  
  // 탭 제목
  static const String todayTab = '오늘';
  static const String calendarTab = '캘린더';
  static const String historyTab = '히스토리';
  static const String settingsTab = '설정';
  
  // 메인 화면
  static const String todayGoals = '오늘의 승리 목표';
  static const String addGoal = '목표 추가';
  static const String goalHint = '오늘 달성할 목표를 입력하세요';
  static const String maxGoalsReached = '하루 최대 3개의 목표만 설정할 수 있어요';
  static const String emptyGoalMessage = '목표를 입력해주세요';
  static const String goalCompleted = '목표 달성!';
  
  // 승리 메시지
  static const String firstVictory = '🎉 첫 번째 승리! 멋져요!';
  static const String secondVictory = '🔥 두 번째 승리! 계속 달려보세요!';
  static const String thirdVictory = '🏆 완벽한 승리! 오늘도 성공했어요!';
  static const String allCompleted = '🌟 오늘도 완벽한 하루였어요!';
  
  // 캘린더 화면
  static const String calendarTitle = '승리 캘린더';
  static const String streakTitle = '연속 승리';
  static const String streakDays = '일 연속';
  static const String noStreakMessage = '첫 승리를 시작해보세요!';
  static const String todayStatus = '오늘 상태';
  static const String fullVictory = '완전 승리';
  static const String partialVictory = '부분 승리';
  static const String noVictory = '목표 미달성';
  
  // 히스토리 화면
  static const String historyTitle = '승리 기록';
  static const String noHistoryMessage = '아직 기록이 없어요.\n첫 번째 승리를 시작해보세요!';
  static const String goalsCompletedFormat = '개 달성';
  static const String viewDetails = '자세히 보기';
  
  // 설정 화면
  static const String settingsTitle = '설정';
  static const String appInfo = '앱 정보';
  static const String version = '버전';
  static const String developer = '개발자';
  
  // 버튼 텍스트
  static const String save = '저장';
  static const String cancel = '취소';
  static const String delete = '삭제';
  static const String edit = '수정';
  static const String confirm = '확인';
  static const String back = '뒤로';
  static const String close = '닫기';
  static const String retry = '다시 시도';
  
  // 오류 메시지
  static const String errorGeneral = '오류가 발생했습니다';
  static const String errorNetwork = '네트워크 연결을 확인해주세요';
  static const String errorSave = '저장에 실패했습니다';
  static const String errorLoad = '데이터를 불러오는데 실패했습니다';
  static const String errorPermission = '권한이 필요합니다';
  
  // 성공 메시지
  static const String saveSuccess = '저장되었습니다';
  static const String deleteSuccess = '삭제되었습니다';
  static const String updateSuccess = '업데이트되었습니다';
  
  // 확인 메시지
  static const String deleteConfirm = '정말 삭제하시겠습니까?';
  static const String clearAllConfirm = '모든 데이터를 삭제하시겠습니까?';
  
  // 날짜 형식
  static const String dateFormat = 'yyyy년 M월 d일';
  static const String timeFormat = 'HH:mm';
  static const String fullDateTimeFormat = 'yyyy년 M월 d일 HH:mm';
  
  // 월 이름
  static const List<String> monthNames = [
    '1월', '2월', '3월', '4월', '5월', '6월',
    '7월', '8월', '9월', '10월', '11월', '12월'
  ];
  
  // 요일 이름
  static const List<String> weekdayNames = [
    '월', '화', '수', '목', '금', '토', '일'
  ];
  
  // 온보딩 메시지
  static const String welcomeTitle = 'Daily3에\n오신 것을 환영합니다!';
  static const String welcomeSubtitle = '매일 3개의 목표를 달성하며\n작은 승리를 쌓아보세요';
  static const String getStarted = '시작하기';
}
