// 회원가입 입력 검사 규칙

/// 휴대폰 번호 (010 + 8자리, 숫자만. 011·016~019는 서비스가 끝나 지금은 010만 씀)
final _phonePattern = RegExp(r'^010\d{8}$');

/// 이름 (완성형 한글 또는 영문 2~20자, 자음·모음만 있거나 숫자가 섞이면 안 됨)
final _namePattern = RegExp(r'^[가-힣a-zA-Z]{2,20}$');

const phoneMaxLength = 11;

bool isValidPhone(String phone) => _phonePattern.hasMatch(phone.trim());

/// 적는 중에도 틀린 게 확실한 번호 (010으로 시작하지 않거나, 11자리를 다 적었는데 형식이 틀림)
bool isWrongPhone(String phone) {
  final p = phone.trim();
  if (p.length >= 3 && !p.startsWith('010')) return true;
  return p.length >= phoneMaxLength && !isValidPhone(p);
}

bool isValidName(String name) => _namePattern.hasMatch(name.trim());

final _jamoPattern = RegExp(r'[ㄱ-ㅎㅏ-ㅣ]');
final _notNameCharPattern = RegExp(r'[^가-힣a-zA-Z]');

/// 이름이 왜 틀렸는지 알려주는 문구 (맞으면 null)
String? nameError(String name) {
  final n = name.trim();
  if (_jamoPattern.hasMatch(n)) return '자음이나 모음만 따로 쓸 수 없어';
  if (_notNameCharPattern.hasMatch(n)) return '이름은 한글이나 영어로만 적어줘';
  if (n.length < 2) return '이름은 2글자 이상 적어줘';
  if (n.length > 20) return '이름은 20글자까지 적을 수 있어';
  return null;
}

/// 생년월일이 오늘보다 늦지 않은지
bool isPastOrToday(DateTime date) {
  final now = DateTime.now();
  return !date.isAfter(DateTime(now.year, now.month, now.day));
}
