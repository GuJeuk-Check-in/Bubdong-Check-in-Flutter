import 'package:hive_ce_flutter/hive_ce_flutter.dart';

/// 이 패드에서 방문 기록을 만든 전화번호와 시각 (같은 회원이 이용 시간 안에 또 기록하지 않게)
// TODO(bubdong): 서버가 같은 회원의 중복 방문 기록을 막아주면 지우기 (지금은 패드 한 대 기준)
class RecentVisitStore {
  RecentVisitStore._();

  static const _boxName = 'recent_visits';

  /// 방문 기록 하나의 이용 시간 (서버 organRemainTime 180분)
  static const usageTime = Duration(hours: 3);

  static Box<int> get _box => Hive.box<int>(_boxName);

  /// 앱 시작할 때 한 번 (main에서)
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<int>(_boxName);
  }

  /// 방문 기록을 만든 직후 저장
  static Future<void> save(String phone) =>
      _box.put(phone, DateTime.now().millisecondsSinceEpoch);

  /// 이 번호로 만든 방문 기록의 이용 시간이 아직 남았는지
  static bool isInUse(String phone) {
    final savedAt = _box.get(phone);
    if (savedAt == null) return false;
    final elapsed = DateTime.now().difference(
      DateTime.fromMillisecondsSinceEpoch(savedAt),
    );
    return elapsed < usageTime;
  }
}
