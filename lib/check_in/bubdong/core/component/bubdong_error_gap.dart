import 'package:flutter/material.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/theme/bubdong_theme.dart';

/// 빈칸 안에 에러 문구를 띄움 (문구가 나와도 칸 높이는 그대로라 아래 버튼이 움직이지 않음)
class BubdongErrorGap extends StatelessWidget {
  const BubdongErrorGap({
    super.key,
    required this.height,
    this.message,
    this.alignTop = false,
  });

  /// Figma 빈칸 높이
  final double height;

  /// 없으면 빈칸만
  final String? message;

  /// true면 칸 위쪽(입력칸 바로 아래), false면 칸 아래쪽(버튼 바로 위)
  final bool alignTop;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    return SizedBox(
      height: height,
      child: message == null
          ? null
          : Align(
              alignment: alignTop ? Alignment.topLeft : Alignment.bottomCenter,
              child: Padding(
                padding: alignTop
                    ? const EdgeInsets.only(top: BubdongSpacing.s12)
                    : const EdgeInsets.only(bottom: BubdongSpacing.s12),
                child: Text(
                  message,
                  style: BubdongTypography.bodySm.copyWith(
                    color: BubdongColors.borderError,
                  ),
                ),
              ),
            ),
    );
  }
}
