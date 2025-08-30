import 'package:flutter/material.dart';

class AppColors {
  // 메인 컬러 (활기와 에너지를 주는 컬러)
  static const Color primary = Color(0xFFFF6B35);       // 주황색
  static const Color primaryLight = Color(0xFFFF8A5B);  // 밝은 주황색
  static const Color primaryDark = Color(0xFFE55A2B);   // 어두운 주황색
  
  // 보조 컬러
  static const Color secondary = Color(0xFFFFC107);      // 노란색
  static const Color secondaryLight = Color(0xFFFFD54F); // 밝은 노란색
  static const Color accent = Color(0xFF4ECDC4);         // 민트색
  
  // 승리 관련 컬러
  static const Color victoryGold = Color(0xFFFFD700);    // 금색
  static const Color victoryTrophy = Color(0xFFFF6B35);  // 트로피 색상
  static const Color streakFire = Color(0xFFFF4444);     // 스트릭 불꽃 색상
  
  // 기본 컬러
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey = Color(0xFF9E9E9E);
  static const Color lightGrey = Color(0xFFF5F5F5);
  static const Color darkGrey = Color(0xFF424242);
  
  // 상태 컬러
  static const Color success = Color(0xFF4CAF50);        // 완료된 목표
  static const Color pending = Color(0xFFE0E0E0);        // 미완료 목표
  static const Color warning = Color(0xFFFF9800);        // 경고
  static const Color error = Color(0xFFE57373);          // 에러
  
  // 체크박스 컬러
  static const Color checkboxActive = Color(0xFF4CAF50);
  static const Color checkboxInactive = Color(0xFFE0E0E0);
  
  // 캘린더 컬러
  static const Color calendarToday = Color(0xFFFF6B35);
  static const Color calendarSelected = Color(0xFFFF8A5B);
  static const Color calendarWeekend = Color(0xFF757575);
  
  // 그라데이션
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFFF6B35), Color(0xFFFFC107)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient victoryGradient = LinearGradient(
    colors: [Color(0xFFFFD700), Color(0xFFFF6B35)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  // 그림자 컬러
  static const Color shadowLight = Color(0x1A000000);
  static const Color shadowMedium = Color(0x33000000);
  static const Color shadowDark = Color(0x4D000000);
}
