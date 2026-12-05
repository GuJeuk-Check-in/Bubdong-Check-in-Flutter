// 회원가입 입력 검사 규칙

/// 휴대폰 번호 (010·011·016·017·018·019 + 7~8자리, 숫자만)
final _phonePattern = RegExp(r'^01[016789]\d{7,8}$');

/// 이름 (완성형 한글 또는 영문 2~20자, 자음·모음만 있거나 숫자가 섞이면 안 됨)
final _namePattern = RegExp(r'^[가-힣a-zA-Z]{2,20}$');

const phoneMaxLength = 11;

bool isValidPhone(String phone) => _phonePattern.hasMatch(phone.trim());

bool isValidName(String name) => _namePattern.hasMatch(name.trim());

/// 생년월일이 오늘보다 늦지 않은지
bool isPastOrToday(DateTime date) {
  final now = DateTime.now();
  return !date.isAfter(DateTime(now.year, now.month, now.day));
}
