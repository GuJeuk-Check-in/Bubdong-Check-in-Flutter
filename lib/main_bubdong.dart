import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/bubdong_app.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/network/api_client.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/storage/recent_visit_store.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 가로 키오스크 전용이라 기기 자동 회전이 켜져 있어도 가로로 둠
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  // 상태바·내비게이션 바를 숨김 (가장자리를 쓸어 잠깐 꺼내도 다시 숨음)
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  await dotenv.load(fileName: '.env.bubdong');
  ensureBaseUrl();
  await RecentVisitStore.init();
  runApp(const BubdongApp());
}
