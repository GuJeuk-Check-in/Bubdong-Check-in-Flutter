import 'package:flutter/material.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/component/bubdong_component.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/theme/bubdong_theme.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/auth/domain/gender.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/facility/domain/visitor_type.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/facility/presentation/view/facility_select_page.dart';

/// 어른 방문 기록 첫 화면: 성별 고르기 (성인 방명록 작성에 성별이 필요함)
// TODO(bubdong): Figma에 없는 화면이라 디자이너 확인 필요 (회원가입 성별 카드를 재사용)
class AdultGenderPage extends StatefulWidget {
  const AdultGenderPage({super.key});

  @override
  State<AdultGenderPage> createState() => _AdultGenderPageState();
}

class _AdultGenderPageState extends State<AdultGenderPage> {
  Gender? _gender;

  void _next() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FacilitySelectPage(
          visitorType: VisitorType.adult,
          adultGender: _gender,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BubdongBaseScaffold(
      showHomeButton: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BubdongPageHeader(
            title: '어서 오세요!',
            subtitle: '성별을 선택해주세요',
          ),
          const SizedBox(height: BubdongSpacing.s40),
          BubdongContentCard(
            width: BubdongLayout.formCardWidth,
            padding: const EdgeInsets.all(BubdongSpacing.s40),
            child: Row(
              children: [
                Expanded(
                  child: BubdongSelectCard(
                    label: Gender.male.label,
                    icon: Icons.male,
                    color: BubdongCardColor.mint,
                    selected: _gender == Gender.male,
                    onTap: () => setState(() => _gender = Gender.male),
                  ),
                ),
                const SizedBox(width: BubdongSpacing.s20),
                Expanded(
                  child: BubdongSelectCard(
                    label: Gender.female.label,
                    icon: Icons.female,
                    color: BubdongCardColor.pink,
                    selected: _gender == Gender.female,
                    onTap: () => setState(() => _gender = Gender.female),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: BubdongSpacing.s40),
          BubdongActionRow(
            onPrevious: () => Navigator.of(context).pop(),
            onNext: _gender == null ? null : _next, // 골라야 다음
          ),
        ],
      ),
    );
  }
}
