import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/theme/bubdong_theme.dart';

/// 화면을 Figma 크기(1920×1080) 기준으로 그린 뒤 기기 화면에 맞게 줄이거나 늘림
/// 화면 코드는 Figma 숫자를 그대로 쓰면 되고, 기기(베이직탭 2000×1200 등)에서도 비율이 같게 보임
/// 기기 비율이 16:9보다 세로로 길면 남는 세로 공간은 캔버스 높이로 씀 (위아래 빈 띠 없음)
class BubdongScreenScale extends StatelessWidget {
  const BubdongScreenScale({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = math.min(
          constraints.maxWidth / BubdongLayout.designWidth,
          constraints.maxHeight / BubdongLayout.designHeight,
        );
        final canvas = Size(
          constraints.maxWidth / scale,
          constraints.maxHeight / scale,
        );
        final media = MediaQuery.of(context);

        return FittedBox(
          fit: BoxFit.contain,
          alignment: Alignment.topLeft,
          child: SizedBox.fromSize(
            size: canvas,
            // 캔버스 안에서는 크기·여백·키보드 높이도 캔버스 기준으로 보이게 함
            child: MediaQuery(
              data: media.copyWith(
                size: canvas,
                padding: media.padding / scale,
                viewPadding: media.viewPadding / scale,
                viewInsets: media.viewInsets / scale,
                textScaler: const _SmallTextScaler(),
              ),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// 작은 글자(본문·안내·버튼)만 키우고 제목은 Figma 크기 그대로 둠
class _SmallTextScaler extends TextScaler {
  const _SmallTextScaler();

  @override
  double scale(double fontSize) => fontSize <= BubdongLayout.smallTextMaxSize
      ? fontSize * BubdongLayout.smallTextScale
      : fontSize;

  @override
  // ignore: deprecated_member_use
  double get textScaleFactor => BubdongLayout.smallTextScale;
}
