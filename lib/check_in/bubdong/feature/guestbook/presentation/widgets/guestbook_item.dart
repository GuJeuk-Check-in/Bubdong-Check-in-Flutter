import 'package:flutter/material.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/theme/bubdong_theme.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/facility/domain/facility.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/guestbook/domain/used_time_text.dart';

/// 방명록 리스트의 사람 한 명 카드
class GuestbookItem extends StatelessWidget {
  const GuestbookItem({
    super.key,
    required this.name,
    required this.usedTime,
    required this.onTap,
    required this.facilities,
  });

  final String name; // 어른은 '성인'
  final Duration usedTime;
  final VoidCallback onTap;
  final List<Facility> facilities;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque, // 카드 빈 곳을 눌러도 동작
      child: Container(
        // 시설이 많으면 칩이 여러 줄이 되어 카드가 늘어남
        constraints: const BoxConstraints(minHeight: BubdongLayout.guestbookCardHeight),
        padding: BubdongLayout.guestbookCardPadding,
        decoration: BoxDecoration(
          color: BubdongColors.bgSurface,
          borderRadius: BubdongRadius.r30All,
          border: Border.all(color: BubdongColors.borderGuestbookCard, width: 1),
        ),
        child: Row(
          children: [
            // 왼쪽: 이름
            // 칸 너비를 맞춰 이름이 짧아도 칩이 같은 자리에서 시작 (긴 이름은 칸보다 넓어짐)
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: BubdongLayout.guestbookNameWidth),
              child: Text(
                name,
                textAlign: TextAlign.center,
                style: BubdongTypography.guestName.copyWith(color: BubdongColors.textGuestName),
              ),
            ),
            const SizedBox(width: BubdongSpacing.s40),

            // 가운데: 선택한 이용대장 (남은 공간을 쓰고, 넘치면 다음 줄로)
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '선택한 이용대장',
                    style: BubdongTypography.captionSm.copyWith(color: BubdongColors.textCaption),
                  ),
                  const SizedBox(height: BubdongSpacing.s8),
                  Wrap(
                    spacing: BubdongSpacing.s12,
                    runSpacing: BubdongSpacing.s8,
                    children: [
                      for (final facility in facilities) _FacilityTag(label: facility.label),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: BubdongSpacing.s20),

            // 오른쪽: 남은 시간
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '남은 시간',
                  style: BubdongTypography.captionSm.copyWith(color: BubdongColors.textCaption),
                ),
                Text(
                  usedTime.usedTimeText, // 규칙은 used_time_text.dart
                  style: BubdongTypography.valueLg.copyWith(color: BubdongColors.textAccentDark),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 이용대장 이름 칩
class _FacilityTag extends StatelessWidget {
  const _FacilityTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: BubdongLayout.guestbookTagPadding,
      decoration: BoxDecoration(
        color: BubdongColors.brandSubtle,
        borderRadius: BubdongRadius.r30All,
      ),
      child: Text(
        label,
        style: BubdongTypography.tagLabel.copyWith(color: BubdongColors.textAccentDark),
      ),
    );
  }
}