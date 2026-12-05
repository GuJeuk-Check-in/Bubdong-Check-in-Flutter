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

/// 생년월일이 오늘보다 늦지 않은지
bool isPastOrToday(DateTime date) {
  final now = DateTime.now();
  return !date.isAfter(DateTime(now.year, now.month, now.day));
}
