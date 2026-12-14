import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/component/bubdong_component.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/network/api_client.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/network/api_error.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/storage/recent_visit_store.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/theme/bubdong_theme.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/auth/data/remote_user_repository.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/auth/domain/check_in_result.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/auth/domain/gender.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/auth/domain/sign_up_request.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/facility/data/remote_purpose_repository.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/facility/domain/facility.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/facility/domain/purpose_repository.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/facility/domain/visitor_type.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/facility/presentation/view/apply_flow.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/facility/presentation/widgets/auto_save_toast.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/facility/presentation/widgets/facility_card_color.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/facility/presentation/widgets/locked_facility_dialog.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/guestbook/data/remote_guestbook_repository.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/guestbook/domain/guestbook_entry.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/guestbook/domain/guestbook_repository.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/guestbook/domain/used_time_text.dart';

/// 오늘 사용할 이용대장 고르기 (여러 개 선택 가능)
class FacilitySelectPage extends StatefulWidget {
  const FacilitySelectPage({
    super.key,
    this.visitorType = VisitorType.child,
    this.guest,
    this.userId,
    this.phone,
    this.signUpRequest,
    this.adultGender,
  });

  final VisitorType visitorType; // 아이·어른에 따라 이용대장 개수와 신청서 여부가 다름
  final GuestbookEntry? guest; // 방명록에서 누른 사람 (없으면 새로 고르는 흐름)
  final int? userId; // 다시 온 친구 (1단계 전화번호 조회 결과, 방명록 작성에 씀)
  final String? phone; // 다시 온 친구 전화번호 (이용 시간 안에 또 기록하지 않게 저장)
  final SignUpRequest? signUpRequest; // 처음 온 친구 (고른 뒤 회원가입 요청)
  final Gender? adultGender; // 어른 (앞 화면에서 고른 성별, 방명록 작성에 씀)

  @override
  State<FacilitySelectPage> createState() => _FacilitySelectPageState();
}

class _FacilitySelectPageState extends State<FacilitySelectPage>
    with SingleTickerProviderStateMixin {
  static const _autoSaveDelay = Duration(seconds: 3); // Figma "3초"

  // 방명록에서 들어왔을 때 고른 뒤 3초가 지나면 자동 저장
  late final AnimationController _autoSave;
  AutoSaveStatus? _autoSaveStatus; // null이면 토스트 없음
  Set<Facility> _savedSelection = {}; // 마지막으로 서버에 저장한 추가 선택

  final _purposeRepository = RemotePurposeRepository(bubdongApiClient);

  Map<Facility, int> _purposeIds = {}; // 서버에 있는 이용대장과 그 id
  Set<Facility> _locked = {}; // 처음부터 골라져 있고 뺄 수 없는 이용대장 (휴식)
  bool _isLoading = true; // 이용대장 불러오는 중
  String? _error; // 실패했을 때 보여줄 문구

  final _guestbookRepository = RemoteGuestbookRepository(bubdongApiClient);
  GuestbookDetail? _detail; // 방명록에서 들어왔을 때 그 기록의 상세

  final _userRepository = RemoteUserRepository(bubdongApiClient);
  bool _isSubmitting = false; // 회원가입·방명록 작성 요청 중
  String? _submitError; // 요청 실패 문구

  // 이미 만든 방문 기록 (신청서에서 이전으로 돌아와 다음을 다시 눌러도 또 만들지 않게)
  int? _createdLogId;

  /// 다음: 처음 온 친구는 회원가입, 다시 온 친구는 방명록 작성 후 신청서로
  void _next() {
    final request = widget.signUpRequest;
    final userId = widget.userId;
    final guest = widget.guest;
    if (guest != null) {
      _nextFromGuestbook(guest);
    } else if (request != null) {
      _submit((purposeIds) => _userRepository.signUp(request, purposeIds));
    } else if (userId != null) {
      _submit((purposeIds) => _userRepository.checkIn(userId, purposeIds));
    } else {
      _submitAdult();
    }
  }

  /// 어른: 성별·이용대장으로 방명록 작성 후 바로 완료 (신청서 없음)
  Future<void> _submitAdult() async {
    final selected = _selected.toList();
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });
    try {
      await _userRepository.checkInAdult(widget.adultGender!, [
        for (final facility in selected) _purposeIds[facility]!,
      ]);
      if (!mounted) return;
      openNextApplication(
        context,
        const [],
        selected: selected,
        visitorType: widget.visitorType,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _submitError = errorMessage(error));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  /// 방문 기록을 만들고, 서버가 알려준 신청서만 이어서 씀
  Future<void> _submit(
    Future<CheckInResult> Function(List<int> purposeIds) send,
  ) async {
    final selected = _selected.toList();
    final purposeIds = [
      for (final facility in selected) _purposeIds[facility]!,
    ];
    final createdLogId = _createdLogId;
    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });
    try {
      final List<Facility> queue;
      final int logId;
      if (createdLogId == null) {
        // 처음: 방문 기록을 만들고, 서버가 true로 준 신청서만 이어서 씀
        final result = await send(purposeIds);
        // 화면을 나갔어도 기록은 만들어졌으니 먼저 저장 (같은 회원이 이용 시간 안에 또 기록하지 않게)
        final phone = widget.phone ?? widget.signUpRequest?.phone;
        if (phone != null) await RecentVisitStore.save(phone);
        if (!mounted) return;
        _createdLogId = result.logId;
        logId = result.logId;
        queue = _queueFrom(result, selected);
      } else {
        logId = createdLogId;
        final forms = await _guestbookRepository.updatePurposes(
          logId,
          purposeIds,
        );
        if (!mounted) return;
        final result = _resultFrom(logId, forms);
        queue = _queueFrom(result, selected); // 요청 시점의 선택 기준
      }
      openNextApplication(
        context,
        queue,
        selected: selected,
        logId: logId,
        purposeIds: _purposeIds,
        visitorType: widget.visitorType,
      );
    } catch (error) {
      if (!mounted) return;
      // 400·409는 서버 문구(예: 이미 등록된 전화번호입니다.), 나머지는 공통 문구
      setState(() => _submitError = errorMessage(error));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  /// 이용대장 수정 응답 → 써야 할 신청서 (골랐고 아직 안 쓴 것)
  CheckInResult _resultFrom(int logId, List<ApplyFormStatus> forms) {
    bool needs(ApplyForm form) => forms.any(
      (f) => f.form == form && f.selected && f.state == ApplyFormState.none,
    );
    return CheckInResult(
      logId: logId,
      pcForm: needs(ApplyForm.pc),
      singForm: needs(ApplyForm.sing),
      pingForm: needs(ApplyForm.ping),
    );
  }

  /// 고른 이용대장 중 서버가 true로 준 신청서만 (어른은 신청서 없음)
  List<Facility> _queueFrom(CheckInResult result, List<Facility> selected) {
    if (!widget.visitorType.writesApplication) return const [];
    return selected
        .where(
          (facility) => switch (facility) {
            Facility.internet => result.pcForm,
            Facility.karaoke => result.singForm,
            Facility.tableTennis => result.pingForm,
            _ => false,
          },
        )
        .toList();
  }

  /// 서버에서 이용대장 목록(방명록이면 상세도 같이)을 받아 앱 이용대장과 짝지음
  Future<void> _loadPurposes() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final guest = widget.guest;
      final results = await Future.wait([
        _purposeRepository.fetchAll(),
        if (guest != null) _guestbookRepository.fetchDetail(guest.id),
      ]);
      if (!mounted) return; // 기다리는 동안 화면을 나갔으면 멈춤
      final purposes = results[0] as List<Purpose>;
      setState(() {
        if (guest != null) _detail = results[1] as GuestbookDetail;
        _purposeIds = {
          for (final purpose in purposes)
            ?Facility.byName(purpose.name): purpose.id, // 앱에 없는 이름은 뺌
        };
        // 휴식은 항상 기본으로 골라져 있고 뺄 수 없음 (Figma 기준, 서버 locked 값과 상관없이)
        _locked = {
          if (_purposeIds.containsKey(Facility.rest)) Facility.rest,
        };
        // 새로 고르는 흐름은 뺄 수 없는 이용대장을 미리 골라 둠 (방명록은 이미 기록에 있음)
        if (guest == null) {
          _selected.addAll(_locked.where(_facilities.contains));
        }
      });
    } catch (error) {
      if (!mounted) return;
      // 400은 서버 문구(예: 존재하지 않는 방명록 입니다!), 나머지는 공통 문구
      setState(() => _error = errorMessage(error));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadPurposes();
    // dispose에서 처음 만들어지지 않게 화면이 생길 때 바로 만듦
    _autoSave = AnimationController(vsync: this, duration: _autoSaveDelay)
      ..addListener(() => setState(() {}))
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _save();
      });
  }

  @override
  void dispose() {
    _autoSave.dispose();
    super.dispose();
  }

  // 고를 때마다 3초를 처음부터 다시 셈
  void _restartAutoSave() {
    if (widget.guest == null) return;
    // 다 지웠고 저장한 추가 선택도 없으면 저장할 것이 없음
    // (저장한 뒤 지웠으면 원래 기록으로 되돌리도록 저장함 — PATCH는 목록을 통째로 바꿈)
    if (_selected.isEmpty && _savedSelection.isEmpty) {
      _autoSave.stop();
      _autoSaveStatus = null;
      return;
    }
    _autoSaveStatus = AutoSaveStatus.counting;
    _autoSave.forward(from: 0);
  }

  /// 원래 기록에 고른 이용대장을 더해 서버에 저장한 뒤 "저장됨" 표시 (성공하면 true)
  Future<bool> _save() async {
    final guest = widget.guest!;
    final saving = {..._selected}; // 요청 보낼 때의 선택
    setState(() => _submitError = null);
    try {
      // 바꾼 뒤 전체 목록을 보냄
      await _guestbookRepository.updatePurposes(guest.id, [
        for (final facility in {...guest.facilities, ...saving}) // 겹치면 한 번만
          ?_purposeIds[facility],
      ]);
      if (!mounted) return false;
      // 기다리는 동안 선택이 바뀌었으면 저장된 게 아님 (바뀐 선택은 다시 3초 뒤 저장)
      if (!setEquals(saving, _selected)) return false;
      _savedSelection = saving;
      setState(() => _autoSaveStatus = AutoSaveStatus.saved);
      return true;
    } catch (error) {
      if (!mounted) return false;
      // 400은 서버 문구(예: 이용대장을 다시 선택 해주세요!), 나머지는 공통 문구
      setState(() {
        _autoSaveStatus = null; // 저장 못 했으니 토스트 숨김
        _submitError = errorMessage(error);
      });
      return false;
    }
  }

  /// 방명록 흐름의 다음: 저장 전이면 먼저 저장하고 신청서로 (logId = 방명록 id)
  Future<void> _nextFromGuestbook(GuestbookEntry guest) async {
    if (_autoSaveStatus != AutoSaveStatus.saved) {
      _autoSave.stop(); // 3초를 기다리지 않고 바로 저장
      setState(() => _isSubmitting = true);
      final saved = await _save();
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      if (!saved) return;
    }
    openNextApplication(
      context,
      _applicationQueue,
      selected: _selected.toList(),
      logId: guest.id,
      purposeIds: _purposeIds,
      visitorType: widget.visitorType,
    );
  }

  int get _secondsLeft =>
      (_autoSaveDelay.inSeconds * (1 - _autoSave.value)).ceil();

  static const _columnCount = 4;

  // TODO: API 연결 시 교체 (자리 없는 이용대장과 남은 시간)
  static const Map<Facility, int> _unavailable = {};

  String? get _visitorName {
    final guest = widget.guest;
    if (guest != null) {
      return guest.visitorType == VisitorType.child ? guest.name : null;
    }
    return widget.signUpRequest?.name;
  }

  final _selected = <Facility>{}; // 고른 순서대로 들어감

  // 아이·어른 목록 중 서버에 있는 이용대장만 (순서는 Figma 순서 유지)
  List<Facility> get _facilities =>
      widget.visitorType.facilities.where(_purposeIds.containsKey).toList();

  // 써야 할 신청서 목록 (어른은 신청서 없이 바로 완료)
  List<Facility> get _applicationQueue => widget.visitorType.writesApplication
      ? _selected.where((f) => f.needsApplication).toList()
      : const [];

  /// 마지막 글자에 받침이 있는지 (과/와, 은/는 고르기)
  static bool _hasBatchim(String word) {
    final code = word.codeUnitAt(word.length - 1) - 0xAC00;
    return code >= 0 && code < 11172 && code % 28 != 0;
  }

  void _toggle(Facility facility) {
    if (_isSubmitting) return; // 요청 중에는 선택을 바꾸지 않음 (보낸 선택과 신청서가 어긋나지 않게)
    if (_locked.contains(facility) && _selected.contains(facility)) {
      LockedFacilityDialog.show(context, facility);
      return;
    }
    // 신청서 있는 이용대장(인터넷·탁구·노래방)은 한 번에 하나만 (서버가 이용 중인 회원의 두 번째 신청을 409로 막음)
    // 방명록에서 들어왔으면 이미 고른 채 아직 안 끝난 신청서도 같이 봄
    final conflict =
        widget.visitorType.writesApplication &&
            facility.needsApplication &&
            !_selected.contains(facility)
        ? Facility.values.where(
            (f) =>
                f != facility &&
                f.needsApplication &&
                (_selected.contains(f) || _hasOpenForm(f)),
          )
        : const <Facility>[];
    if (conflict.isNotEmpty) {
      final a = conflict.first.label;
      final b = facility.label;
      setState(
        () => _submitError =
            '$a${_hasBatchim(a) ? '과' : '와'} $b${_hasBatchim(b) ? '은' : '는'} 한 번에 하나만 고를 수 있어',
      );
      return;
    }
    setState(() {
      _submitError = null;
      if (!_selected.remove(facility)) _selected.add(facility);
      _restartAutoSave();
    });
  }

  // 방명록에서 들어왔을 때 이미 고른 이용대장 상태 (이용 완료·이용 중)
  BubdongCardStatus? _guestStatusOf(Facility facility) {
    final guest = widget.guest;
    if (guest == null) return null;

    // 신청서가 있는 이용대장(인터넷·탁구·노래방)은 상세조회 상태를 따름
    final formStatus = _formStatusOf(facility);
    if (formStatus != null) {
      return switch (formStatus.state) {
        ApplyFormState.success => BubdongCardStatus.completed,
        ApplyFormState.pending => BubdongCardStatus.inUse,
        ApplyFormState.none => null, // 고를 수 있음
      };
    }

    // 그 밖은 목록에서 받은 이용대장으로 (모두 이용 중)
    if (!guest.facilities.contains(facility)) return null;
    return guest.completedFacilities.contains(facility)
        ? BubdongCardStatus.completed
        : BubdongCardStatus.inUse;
  }

  /// 방명록에 이미 고른 신청서가 아직 끝나지 않았는지 (이용 중이거나 아직 신청 전)
  bool _hasOpenForm(Facility facility) {
    final form = _formStatusOf(facility);
    return form != null &&
        form.selected &&
        form.state != ApplyFormState.success;
  }

  /// 상세조회에서 받은 그 이용대장의 신청서 상태 (신청서 없는 이용대장이면 null)
  ApplyFormStatus? _formStatusOf(Facility facility) {
    final form = switch (facility) {
      Facility.internet => ApplyForm.pc,
      Facility.tableTennis => ApplyForm.ping,
      Facility.karaoke => ApplyForm.sing,
      _ => null,
    };
    return _detail?.forms.where((f) => f.form == form).firstOrNull;
  }

  /// 카드에 보여줄 남은 시간 (자리 없음, 또는 신청서 있는 시설을 이용 중일 때)
  int? _remainingMinutesOf(Facility facility) {
    if (_statusOf(facility) == BubdongCardStatus.inUse) {
      return _formStatusOf(facility)?.remainMinutes;
    }
    return _unavailable[facility];
  }

  BubdongCardStatus _statusOf(Facility facility) {
    final guestStatus = _guestStatusOf(facility);
    if (guestStatus != null) return guestStatus;
    if (_unavailable.containsKey(facility)) {
      return BubdongCardStatus.unavailable;
    }
    return _selected.contains(facility)
        ? BubdongCardStatus.selected
        : BubdongCardStatus.normal;
  }

  @override
  Widget build(BuildContext context) {
    final rows = [
      for (var i = 0; i < _facilities.length; i += _columnCount)
        _facilities.skip(i).take(_columnCount).toList(),
    ];

    final autoSaveStatus = _autoSaveStatus;

    return PopScope(
      canPop:
          _createdLogId == null && !_isSubmitting, // 기록을 만들었거나 요청 중이면 뒤로 못 감
      child: BubdongBaseScaffold(
        showHomeButton: true,
        homeEnabled: !_isSubmitting, // 요청 중에는 나가지 않게
        topRight: autoSaveStatus == null
            ? null
            : AutoSaveToast(
                status: autoSaveStatus,
                secondsLeft: _secondsLeft,
                progress: 1 - _autoSave.value,
              ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BubdongPageHeader(
              title: '오늘 어떤 이용대장을 사용하시나요?',
              // 이름을 아는 흐름(방명록 아이·회원가입)만 부제. 다시 온 친구는 조회 응답에 이름이 없음
              subtitle: _visitorName == null
                  ? null
                  : '$_visitorName 님, 이용할 이용대장을 모두 선택해주세요',
            ),
            const SizedBox(height: BubdongSpacing.s40),
            _buildGrid(rows),
            // 어른(카드 3줄)은 간격을 줄여 패드 한 화면에 버튼까지 들어가게 함
            SizedBox(
              height: rows.length > 2
                  ? BubdongLayout.facilityGridToSummaryGapCompact
                  : BubdongLayout.facilityGridToSummaryGap,
            ),
            // 고르면 선택 요약, 고르기 전에는 방명록이면 남은 시간 (자리는 유지)
            Stack(
              alignment: Alignment.center,
              children: [
                Visibility(
                  visible: _selected.isNotEmpty,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  child: Text(
                    '선택한 이용대장 ${_selected.length}개 · '
                    // 고른 순서가 아니라 카드 순서 (Figma: 인터넷, 탁구, 휴식)
                    '${_facilities.where(_selected.contains).map((f) => f.label).join(', ')}',
                    style: BubdongTypography.selectionSummary.copyWith(
                      color: BubdongColors.textAccentDark, // Figma #9B4D00
                    ),
                  ),
                ),
                if (widget.guest != null)
                  Visibility(
                    visible: _selected.isEmpty,
                    maintainSize: true,
                    maintainAnimation: true,
                    maintainState: true,
                    child: _UsedTimeRow(
                      // 상세를 받았으면 최신 값, 아니면 목록에서 받은 값
                      usedTime: _detail == null
                          ? widget.guest!.usedTime
                          : Duration(minutes: _detail!.organRemainTime),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: BubdongLayout.facilitySummaryToButtonGap),
            if (_submitError != null) ...[
              Text(
                _submitError!,
                style: BubdongTypography.bodySm.copyWith(
                  color: BubdongColors.borderError,
                ),
              ),
              const SizedBox(height: BubdongSpacing.s12),
            ],
            BubdongActionRow(
              onPrevious: () => Navigator.of(context).maybePop(),
              onNext: _selected.isEmpty
                  ? null // 하나도 안 고르면 다음 비활성
                  : _next,
              isNextLoading: _isSubmitting,
            ),
          ],
        ),
      ),
    );
  }

  /// 카드 자리: 불러오는 중 / 실패 / 고를 것 없음 / 카드 목록
  Widget _buildGrid(List<List<Facility>> rows) {
    if (_isLoading) {
      return const CircularProgressIndicator(color: BubdongColors.brandPrimary);
    }
    final error = _error;
    if (error != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            error,
            style: BubdongTypography.bodySm.copyWith(
              color: BubdongColors.textSecondary,
            ),
          ),
          const SizedBox(height: BubdongSpacing.s24),
          BubdongButton(
            label: '다시 시도',
            onPressed: _loadPurposes,
            variant: BubdongButtonVariant.outlineSmall,
            width: 240,
          ),
        ],
      );
    }
    if (rows.isEmpty) {
      return Text(
        '지금 고를 수 있는 이용대장이 없어요',
        style: BubdongTypography.bodySm.copyWith(
          color: BubdongColors.textSecondary,
        ),
      );
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: BubdongLayout.facilityGridWidth,
      ),
      child: Column(
        spacing: BubdongLayout.facilityGridRowGap,
        children: [for (final row in rows) _buildRow(row)],
      ),
    );
  }

  // 카드 한 줄 (마지막 줄이 4장보다 적으면 빈칸으로 너비 맞춤)
  Widget _buildRow(List<Facility> row) {
    return Row(
      spacing: BubdongSpacing.s40,
      children: [
        for (final facility in row)
          Expanded(
            child: BubdongFacilityCard(
              title: facility.label,
              // 어른은 신청서를 쓰지 않으니 표시하지 않음
              subtitle:
                  widget.visitorType.writesApplication &&
                      facility.needsApplication
                  ? '신청서 작성'
                  : null,
              color: facility.cardColor,
              status: _statusOf(facility),
              remainingMinutes: _remainingMinutesOf(facility),
              onTap: _guestStatusOf(facility) == null
                  ? () => _toggle(facility)
                  : () {},
            ),
          ),
        for (var i = row.length; i < _columnCount; i++)
          const Expanded(child: SizedBox.shrink()),
      ],
    );
  }
}

class _UsedTimeRow extends StatelessWidget {
  const _UsedTimeRow({required this.usedTime});

  final Duration usedTime;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic, // 크기가 다른 두 글자의 바닥선 맞춤
      spacing: BubdongSpacing.s8, // Figma 두 글자 사이
      children: [
        Text(
          '남은 시간 :',
          style: BubdongTypography.h4.copyWith(
            color: BubdongColors.textCaption,
          ),
        ),
        Text(
          usedTime.usedTimeText,
          style: BubdongTypography.h2.copyWith(
            color: BubdongColors.textAccentDark,
          ),
        ),
      ],
    );
  }
}
