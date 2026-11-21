import 'package:flutter/material.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/theme/bubdong_theme.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/facility/domain/facility.dart';

/// 뺄 수 없는 이용대장을 다시 눌렀을 때 팝업 (Figma 휴식 취소 모달)
class LockedFacilityDialog extends StatelessWidget {
  const LockedFacilityDialog({super.key, required this.facility});

  final Facility facility;

  static Future<void> show(BuildContext context, Facility facility) {
    return showDialog<void>(
      context: context,
      barrierColor: BubdongColors.overlay,
      builder: (_) => LockedFacilityDialog(facility: facility),
    );
  }

  /// 휴식 → 휴식은, 동아리 → 동아리는 (받침에 따라)
  static String _withTopicParticle(String word) {
    final last = word.runes.last;
    final isHangul = last >= 0xAC00 && last <= 0xD7A3;
    final hasFinal = !isHangul || (last - 0xAC00) % 28 != 0;
    return '$word${hasFinal ? '은' : '는'}';
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: BubdongColors.bgSurface,
        borderRadius: BubdongRadius.r24All,
        child: Container(
          width: BubdongLayout.lockedDialogWidth,
          padding: const EdgeInsets.all(BubdongSpacing.s32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: BubdongLayout.lockedDialogIconSize,
                color: BubdongColors.lockedDialogAccent,
              ),
              const SizedBox(height: BubdongSpacing.s16),
              Text(
                '${_withTopicParticle(facility.label)} 취소할 수 없어',
                style: BubdongTypography.headingMd.copyWith(
                  color: BubdongColors.lockedDialogAccent,
                ),
              ),
              const SizedBox(height: BubdongSpacing.s8),
              Text(
                '다른 이용대장을 이용해줘',
                style: BubdongTypography.bodySm.copyWith(
                  color: BubdongColors.textSecondary,
                ),
              ),
              const SizedBox(height: BubdongSpacing.s24),
              SizedBox(
                width: BubdongLayout.lockedDialogButtonWidth,
                height: BubdongLayout.lockedDialogButtonHeight,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: BubdongColors.lockedDialogAccent,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BubdongRadius.r9999All,
                    ),
                  ),
                  child: Text(
                    '계속하기',
                    style: BubdongTypography.buttonSemibold.copyWith(
                      color: BubdongColors.textOnPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
