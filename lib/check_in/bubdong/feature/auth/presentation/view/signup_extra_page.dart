import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/component/bubdong_component.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/network/api_client.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/network/api_error.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/auth/data/remote_user_repository.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/auth/domain/input_rules.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/core/theme/bubdong_theme.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/auth/domain/gender.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/auth/domain/sign_up_request.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/auth/presentation/view/signup_extra_second_page.dart';
import 'package:gujeuk_check_in_flutter_v2/check_in/bubdong/feature/auth/presentation/widgets/signup_header.dart';

class SignupExtraPage extends StatefulWidget {
  const SignupExtraPage({super.key, required this.request});

  final SignUpRequest request; // 1단계에서 넘어온 전화번호

  @override
  State<SignupExtraPage> createState() => _SignupExtraPageState();
}

class _SignupExtraPageState extends State<SignupExtraPage> {
  Gender? _gender;
  String? _year;
  String? _month;
  String? _day;

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _repository = RemoteUserRepository(bubdongApiClient);
  bool _isChecking = false; // 바꾼 전화번호가 가입된 번호인지 확인 중
  String? _error; // 확인 실패·이미 가입된 번호 문구

  // 이름·생년월일·성별·전화번호를 올바르게 채워야 다음
  bool get _isValid =>
      isValidName(_nameController.text) &&
      _year != null &&
      _month != null &&
      _day != null &&
      _gender != null &&
      isValidPhone(_phoneController.text);

  // 칸 아래 안내 (적었는데 형식이 틀렸을 때)
  String? get _guide {
    final name = _nameController.text.trim();
    if (name.isNotEmpty && !isValidName(name)) {
      return '이름은 한글이나 영어로 2글자 이상 적어줘';
    }
    final phone = _phoneController.text.trim();
    if (phone.length >= phoneMaxLength - 1 && !isValidPhone(phone)) {
      return '전화번호를 다시 확인해줘';
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _phoneController.text = widget.request.phone; // 1단계에서 적은 번호를 미리 채움
    // 입력할 때마다 버튼 상태 갱신
    _nameController.addListener(() => setState(() {}));
    _phoneController.addListener(() => setState(() => _error = null));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // 고를 수 있는 생년월일: 청소년(연 나이 19세가 되는 해 전까지)부터 오늘까지 (미래 날짜는 못 고름)
  static DateTime get _today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  // 올해 19세가 되는 해에 태어난 사람은 제외 (2026년이면 2008년 1월 1일부터)
  static DateTime get _earliest => DateTime(_today.year - 18);

  int? get _pickedYear => int.tryParse(_year ?? '');
  int? get _pickedMonth => int.tryParse(_month ?? '');

  /// 고를 수 있는 연도 (최근 연도부터)
  List<int> get _years => [
    for (var y = _today.year; y >= _earliest.year; y--) y,
  ];

  /// 고른 연도에서 고를 수 있는 월 범위
  int get _minMonth => _pickedYear == _earliest.year ? _earliest.month : 1;
  int get _maxMonth => _pickedYear == _today.year ? _today.month : 12;

  /// 고른 연도·월에서 고를 수 있는 일 범위 (안 골랐으면 1~31)
  int get _minDay =>
      _pickedYear == _earliest.year && _pickedMonth == _earliest.month
      ? _earliest.day
      : 1;
  int get _maxDay {
    final year = _pickedYear;
    final month = _pickedMonth;
    if (year == null || month == null) return 31;
    if (year == _today.year && month == _today.month) return _today.day;
    return DateTime(year, month + 1, 0).day; // 다음 달 0일 = 이번 달 마지막 날
  }

  List<String> _range(int from, int to) => [
    for (var i = from; i <= to; i++) '$i',
  ];

  /// 연도·월을 바꿨을 때, 고른 월·일이 범위 밖이면 지우기
  void _clearDayIfInvalid() {
    final month = _pickedMonth;
    if (month != null && (month < _minMonth || month > _maxMonth)) {
      _month = null;
    }
    final day = int.tryParse(_day ?? '');
    if (day != null && (day < _minDay || day > _maxDay)) _day = null;
  }

  /// 전화번호를 바꿨으면 가입된 번호인지 확인하고 다음 화면으로
  Future<void> _next() async {
    final phone = _phoneController.text.trim();
    if (phone != widget.request.phone) {
      setState(() {
        _isChecking = true;
        _error = null;
      });
      try {
        final userId = await _repository.findUserId(phone);
        if (!mounted) return;
        if (userId != null) {
          setState(() => _error = '이미 가입된 전화번호야. 처음 화면에서 다시 적어줘');
          return;
        }
      } catch (error) {
        if (!mounted) return;
        setState(() => _error = errorMessage(error));
        return;
      } finally {
        if (mounted) setState(() => _isChecking = false);
      }
    }
    _goNext();
  }

  /// 이 화면에서 적은 값을 요청에 담아 다음 화면으로
  void _goNext() {
    final request = widget.request.copyWith(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      gender: _gender,
      birthDate: DateTime(
        int.parse(_year!),
        int.parse(_month!),
        int.parse(_day!),
      ),
    );
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SignupExtraSecondPage(request: request),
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
          const SignupHeader(title: '처음 방문하셨나요?', currentStep: 2),
          const SizedBox(height: BubdongSpacing.s40),
          BubdongContentCard(
            width: BubdongLayout.formCardWidth,
            padding: BubdongLayout.signupCardPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 첫 줄: 이름 | 생년월일
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: BubdongInput(
                        label: '이름이 뭐야?',
                        hintText: '친구의 이름을 알려줘',
                        controller: _nameController,
                      ),
                    ),
                    const SizedBox(width: BubdongSpacing.s40),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '생년월일이 뭐야?',
                            style: BubdongTypography.fieldLabel,
                          ),
                          const SizedBox(height: BubdongLayout.fieldLabelGap),
                          Row(
                            children: [
                              Expanded(
                                flex: 4,
                                child: BubdongDropdown(
                                  hintText: '연도',
                                  items: [for (final y in _years) '$y'],
                                  value: _year,
                                  onChanged: (value) => setState(() {
                                    _year = value;
                                    _clearDayIfInvalid();
                                  }),
                                ),
                              ),
                              const SizedBox(width: BubdongSpacing.s20),
                              Expanded(
                                flex: 3,
                                child: BubdongDropdown(
                                  hintText: '월',
                                  items: _range(_minMonth, _maxMonth),
                                  value: _month,
                                  onChanged: (value) => setState(() {
                                    _month = value;
                                    _clearDayIfInvalid();
                                  }),
                                ),
                              ),
                              const SizedBox(width: BubdongSpacing.s20),
                              Expanded(
                                flex: 3,
                                child: BubdongDropdown(
                                  hintText: '일',
                                  items: _range(_minDay, _maxDay),
                                  value: _day,
                                  onChanged: (value) =>
                                      setState(() => _day = value),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: BubdongSpacing.s40),

                // 둘째 줄: 성별 | 전화번호
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('성별', style: BubdongTypography.fieldLabel),
                          const SizedBox(height: BubdongSpacing.s4),
                          Row(
                            children: [
                              Expanded(
                                child: BubdongSelectCard(
                                  label: Gender.male.label,
                                  icon: Icons.male,
                                  color: BubdongCardColor.mint,
                                  selected: _gender == Gender.male,
                                  onTap: () =>
                                      setState(() => _gender = Gender.male),
                                ),
                              ),
                              const SizedBox(width: BubdongSpacing.s20),
                              Expanded(
                                child: BubdongSelectCard(
                                  label: Gender.female.label,
                                  icon: Icons.female,
                                  color: BubdongCardColor.pink,
                                  selected: _gender == Gender.female,
                                  onTap: () =>
                                      setState(() => _gender = Gender.female),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: BubdongSpacing.s40),
                    Expanded(
                      child: BubdongInput(
                        label: '전화번호',
                        hintText: '친구의 전화번호를 알려줘',
                        controller: _phoneController,
                        // 1단계 전화번호 칸과 같게 숫자만
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(phoneMaxLength),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: BubdongSpacing.s64),
          if ((_error ?? _guide) != null) ...[
            Text(
              (_error ?? _guide)!,
              style: BubdongTypography.bodySm.copyWith(
                color: BubdongColors.borderError,
              ),
            ),
            const SizedBox(height: BubdongSpacing.s12),
          ],
          BubdongActionRow(
            onPrevious: () => Navigator.of(context).pop(),
            onNext: _isValid ? _next : null, // 다 채워야 누를 수 있음
            isNextLoading: _isChecking,
          ),
        ],
      ),
    );
  }
}
