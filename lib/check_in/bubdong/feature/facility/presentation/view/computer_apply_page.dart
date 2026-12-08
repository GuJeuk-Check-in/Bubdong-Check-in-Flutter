import 'package:flutter/material.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/component/bubdong_component.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/network/api_client.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/network/api_error.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/theme/bubdong_theme.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/facility/data/remote_apply_repository.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/facility/domain/facility.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/facility/presentation/view/apply_flow.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/facility/presentation/widgets/notice_box.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/facility/presentation/widgets/seat_chips.dart';

/// 인터넷 좌석과 사용목적을 적는 신청서 (Figma 프레임 13)
class ComputerApplyPage extends StatefulWidget {
  const ComputerApplyPage({
    super.key,
    required this.remaining,
    required this.selected,
    this.logId,
    this.purposeIds = const {},
  });

  final List<Facility> remaining; // 이 신청서 다음에 쓸 신청서들
  final List<Facility> selected; // 고른 이용대장 전체 (완료 화면 제목에 넘김)
  final int? logId; // 서버 방문 기록 번호 (없으면 서버에 보내지 않음)
  final Map<Facility, int> purposeIds; // 다음 신청서로 넘겨줌

  @override
  State<ComputerApplyPage> createState() => _ComputerApplyPageState();
}

class _ComputerApplyPageState extends State<ComputerApplyPage> {
  static const _seatCount = 10;

  /// 고장 나서 쓸 수 없는 좌석 (15회 방문 회의, 고치면 여기서 빼고 shorebird patch)
  static const _brokenSeats = {5, 10};

  final _purposeController = TextEditingController();
  int? _seat;

  final _repository = RemoteApplyRepository(bubdongApiClient);
  bool _isSubmitting = false; // 신청 보내는 중
  String? _error; // 실패했을 때 보여줄 문구

  Future<void> _submit() async {
    final logId = widget.logId;
    if (logId != null) {
      setState(() {
        _isSubmitting = true;
        _error = null;
      });
      try {
        await _repository.applyComputer(
          logId: logId,
          seat: _seat!,
          usePurpose: _purposeController.text.trim(),
        );
        if (!mounted) return;
      } catch (error) {
        if (!mounted) return;
        // 400·404·409는 서버 문구(예: 좌석이 사용 중), 나머지는 공통 문구
        setState(() => _error = errorMessage(error));
        return;
      } finally {
        if (mounted) setState(() => _isSubmitting = false);
      }
    }
    if (!mounted) return;
    openNextApplication(
      context,
      widget.remaining,
      replace: true,
      selected: widget.selected,
      logId: logId,
      purposeIds: widget.purposeIds,
    );
  }

  // 좌석을 고르고 사용목적을 적어야 신청 가능
  bool get _isValid =>
      _seat != null && _purposeController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _purposeController.addListener(() => setState(() {})); // 입력할 때마다 버튼 상태 갱신
  }

  @override
  void dispose() {
    _purposeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BubdongBaseScaffold(
      showHomeButton: true,
      homeEnabled: !_isSubmitting, // 요청 중에는 나가지 않게
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BubdongPageHeader(
            title: '${Facility.internet.label} 이용 신청서',
            subtitle: '좌석과 사용 정보를 알려주세요',
          ),
          const SizedBox(height: BubdongLayout.applyHeaderToCardGap),
          BubdongContentCard(
            width: BubdongLayout.formCardWidth,
            height: BubdongLayout.applyCardHeight,
            padding: BubdongLayout.applyCardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 사용목적 칸 이름 줄 오른쪽에 "최대 40분" (Figma 순서: 사용목적 → 좌석번호)
                Stack(
                  children: [
                    BubdongInput(
                      label: '사용목적',
                      hintText: '사용 목적을 입력해줘',
                      controller: _purposeController,
                    ),
                    Positioned(
                      top: 0,
                      right: 0,
                      child: Text(
                        '최대 40분',
                        style: BubdongTypography.guide.copyWith(
                          color: BubdongColors.textGuide,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: BubdongLayout.seatGridToInputGap),
                Text(
                  '좌석번호',
                  style: BubdongTypography.sectionTitle.copyWith(
                    color: BubdongColors.textSectionTitle,
                  ),
                ),
                const SizedBox(height: BubdongSpacing.s28),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: BubdongLayout.seatGridInset,
                  ),
                  child: SeatChips(
                    seatCount: _seatCount,
                    selected: _seat,
                    blocked: _brokenSeats,
                    onSelect: (seat) => setState(() => _seat = seat),
                  ),
                ),
                const SizedBox(height: BubdongLayout.seatInputToNoticeGap),
                const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: BubdongLayout.seatGridInset,
                  ),
                  child: NoticeBox(),
                ),
              ],
            ),
          ),
          const SizedBox(height: BubdongLayout.applyCardToButtonGap),
          if (_error != null) ...[
            Text(
              _error!,
              style: BubdongTypography.bodySm.copyWith(
                color: BubdongColors.borderError,
              ),
            ),
            const SizedBox(height: BubdongSpacing.s12),
          ],
          BubdongActionRow(
            nextLabel: '컴퓨터 신청하기', // Figma 문구
            onPrevious: () => Navigator.of(context).pop(),
            onNext: _isValid
                ? _submit
                : null, // 좌석과 사용목적을 채워야 누를 수 있음
            isNextLoading: _isSubmitting,
          ),
        ],
      ),
    );
  }
}
