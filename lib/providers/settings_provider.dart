import 'package:flutter/foundation.dart';

class SettingsProvider extends ChangeNotifier {
  bool _isLoading = false;
  String _appVersion = '1.0.0';
  
  // Getters
  bool get isLoading => _isLoading;
  String get appVersion => _appVersion;

  // 초기화
  Future<void> initialize() async {
    try {
      _setLoading(true);
      
      // 기본 설정 로드
      await _loadSettings();
      
    } catch (e) {
      debugPrint('설정 초기화 실패: $e');
    } finally {
      _setLoading(false);
    }
  }

  // 설정 로드
  Future<void> _loadSettings() async {
    // 향후 필요시 설정값 로드
    await Future.delayed(const Duration(milliseconds: 100));
    notifyListeners();
  }

  // 앱 버전 설정
  void setAppVersion(String version) {
    _appVersion = version;
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
