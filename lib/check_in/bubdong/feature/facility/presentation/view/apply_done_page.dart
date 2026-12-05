import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/component/bubdong_component.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/theme/bubdong_theme.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/facility/domain/facility.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/facility/domain/visitor_type.dart';

/// 시설 이용 신청을 마친 뒤 보여주는 화면 (Figma 신청 완료)
class ApplyDonePage extends StatelessWidget {
  const ApplyDonePage({
    super.key,
    required this.facilities,
    this.visitorType = VisitorType.child,
  });

  final List<Facility> facilities; // 이번에 신청한 이용대장 (고른 순서)
  final VisitorType visitorType; // 어른이면 Figma 존댓말 문구

  // 신청서를 쓴 이용대장만 제목에 (휴식처럼 신청서 없는 것·어른은 빼고, 없으면 "시설")
  String get _title {
    final applied = visitorType.writesApplication
        ? facilities.where((f) => f.needsApplication).map((f) => f.label)
        : const <String>[];
    return '${applied.isEmpty ? '시설' : applied.join(', ')} 이용 신청서';
  }

  @override
  Widget build(BuildContext context) {
    return BubdongBaseScaffold(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BubdongPageHeader(
            // 디자이너 확인: OOO = 내가 신청하는 이용대장 이름 (여러 개면 쉼표로 이음)
            title: _title,
          ),
          // TODO: Figma 간격 확인 전이라 다른 신청서와 같은 값 사용
          const SizedBox(height: BubdongLayout.applyHeaderToCardGap),
          BubdongContentCard(
            width: BubdongLayout.applyDoneCardWidth,
            padding: const EdgeInsets.all(BubdongSpacing.s64),
            borderRadius: BubdongRadius.r48All,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.asset(
                  'assets/icons/bubdong/icon_circle_check.svg', // 색은 SVG 파일 안에 들어 있음 (MainColor)
                  width: BubdongLayout.applyDoneIconSize,
                  height: BubdongLayout.applyDoneIconSize,
                ),
                const SizedBox(height: BubdongSpacing.s20),
                Text(
                  visitorType == VisitorType.adult
                      ? '시설 이용 신청이 끝났습니다'
                      : '시설 이용 신청이 끝났어',
                  style: BubdongTypography.titleLg.copyWith(
                    color: BubdongColors.textAccent,
                  ),
                ),
                const SizedBox(height: BubdongSpacing.s8),
                Text(
                  visitorType == VisitorType.adult
                      ? '우리 시설을 바로 이용하실 수 있어요'
                      : '우리 시설을 바로 이용해도 좋아~!',
                  style: BubdongTypography.headingMd.copyWith(
                    color: BubdongColors.textSecondary,
                  ),
                ),
                const SizedBox(height: BubdongLayout.applyDoneButtonGap),
                BubdongButton(
                  label: '다했어요!',
                  variant: BubdongButtonVariant.primaryLarge,
                  // 홈(진입 화면)으로 돌아감
                  onPressed: () =>
                      Navigator.of(context).popUntil((route) => route.isFirst),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
