import 'package:flutter/painting.dart';

/// Figma 화면 배치용 크기·간격 (한 화면에서만 쓰는 값)
abstract final class BubdongLayout {
  // Figma 화면 크기 (앱 전체를 이 크기로 그린 뒤 기기에 맞게 줄임)
  static const double designWidth = 1920;
  static const double designHeight = 1080;

  // 화면 맨 위와 "법동 청소년 문화센터" 사이 (Figma 제목 있는 화면 모두 y=40)
  static const double pageTop = 40;

  // 작은 글자만 Figma보다 조금 크게 (패드에서 글자가 작다는 QA 의견)
  // 제목·카드 글자는 Figma 그대로 둬서 화면 배치는 Figma와 같게 유지
  static const double smallTextScale = 1.2; // 법동 피드백으로 1.1 → 1.2
  static const double smallTextMaxSize = 24; // 이 크기 이하 글자만 키움 (본문·안내·버튼)

  // 이용대장 선택 화면 (Figma 사이트 흐름 10장 카드 화면)
  static const double facilityGridWidth = 1340; // 카드 4장 줄 너비
  static const double facilityGridRowGap = 60; // 카드 줄 사이
  static const double facilityGridToSummaryGap = 168; // 카드 목록과 선택 요약 글자 사이
  static const double facilityGridToSummaryGapCompact = 100; // 카드가 3줄일 때 (어른)
  static const double facilitySummaryToButtonGap = 56; // 선택 요약 글자와 버튼 줄 사이

  // 시설 카드 (Figma 305×188, 너비는 부모를 채움)
  static const double facilityCardHeight = 188;
  static const double facilityCardIconSize = 128; // 체크·손 그림

  // 입력칸·드롭다운 질문 글자와 칸 사이 (Figma Name Field)
  static const double fieldLabelGap = 10;
  static const double fieldHeight = 60; // 입력칸·드롭다운 박스 높이 (Figma Name Field Input)

  // 드롭다운 목록 구분선 길이
  static const double dropdownDividerWidth = 100;

  // 학교 검색 팝업 너비 (Figma A15)
  static const double schoolSearchDialogWidth = 700;
  static const double schoolSearchDialogHeight = 600; // 결과가 많으면 목록만 스크롤
  static const double schoolSearchFieldHeight = 66; // 검색칸
  static const double schoolSearchFieldPaddingX = 33; // 검색칸 좌우 여백
  static const double schoolResultHeight = 100; // 결과 한 줄
  static const double schoolSearchCloseSize = 24; // 닫기 아이콘

  // 취소할 수 없는 이용대장 팝업
  static const double lockedDialogWidth = 460;
  static const double lockedDialogIconSize = 40;
  static const double lockedDialogButtonWidth = 180;
  static const double lockedDialogButtonHeight = 48;
  static const schoolResultPadding = EdgeInsets.symmetric(horizontal: 32, vertical: 12);

  // 버튼 줄이 차지하는 최대 너비
  static const double actionRowWidth = 680; // 이전/다음 버튼 줄

  // 홈
  static const double homeLogoGap = 109; // 로고와 안내 글자 사이
  static const double homeMenuRowWidth = 1228; // 카드 3장 줄 너비 (Figma)
  static const double homeMenuGap = 36; // 카드 사이
  // 카드 너비 비율 (Figma 384 : 388 : 384, 아이들 카드는 문구가 길어 4px 넓음)
  static const int homeMenuCardFlex = 96;
  static const int homeMenuChildCardFlex = 97;
  static const double homeMenuImageWidth = 296; // 카드 그림
  static const double homeMenuImageHeight = 269;

  // 방명록 리스트
  static const double guestbookListWidth = 1200; // 카드 너비
  static const double guestbookCardGap = 24; // 카드 사이
  static const double guestbookCardHeight = 128;
  static const double guestbookNameWidth = 89; // 이름 칸 (Figma '김하늘' 너비, 짧은 이름은 가운데)
  static const guestbookCardPadding = EdgeInsets.only(left: 40, right: 60); // 카드 좌우 여백
  static const guestbookTagPadding = EdgeInsets.symmetric(horizontal: 36, vertical: 9); // 이용대장 칩 여백

  // 자동 저장 토스트 (Figma)
  static const double toastHeight = 100;
  static const double autoSaveToastWidth = 458;
  static const double savedToastWidth = 420;
  static const toastPadding = EdgeInsets.symmetric(horizontal: 24, vertical: 7);
  static const double toastProgressTop = 72; // 남은 시간 줄 위치 (Figma Y 72)
  static const double toastProgressHeight = 3;
  static const double toastMargin = 40; // 화면 오른쪽·위 여백

  // 가운데 흰 카드 너비
  static const double formCardWidth = 1080; // 회원가입 2·3단계, 신청서
  static const double signupBasicCardWidth = 1232; // 회원가입 1단계

  // 신청서 화면 (Figma 프레임 13~15)
  static const double applyCardHeight = 600; // 카드 높이
  static const double applyHeaderToCardGap = 35; // 제목 묶음과 카드 사이
  static const double applyCardToButtonGap = 86; // 카드와 버튼 줄 사이
  static const double applyInputToNoticeGap = 66; // 인원 입력칸과 안내 박스 사이 (탁구·노래방)
  static const applyCardPadding = EdgeInsets.fromLTRB(60, 40, 60, 40); // 카드 안쪽 여백

  // 신청 완료 화면
  static const double applyDoneCardWidth = 1232; // 카드 너비 (Figma)
  static const double applyDoneIconSize = 72; // 체크 아이콘
  static const double applyDoneButtonGap = 80; // 제목 묶음과 다했어요 버튼 사이

  // 인터넷 신청서 (Figma 프레임 13)
  static const double seatGridInset = 10; // 좌석 버튼·안내 박스 좌우 들여쓰기
  static const double seatGridToInputGap = 35; // 좌석 버튼과 사용목적 칸 사이
  static const double seatInputToNoticeGap = 31; // 사용목적 칸과 안내 박스 사이

  // 회원가입 공통
  static const double signupStepGap = 111; // 단계 표시끼리 사이
  static const double signupStepLabelGap = 13; // 단계 번호와 단계 이름 사이
  static const signupCardPadding = EdgeInsets.fromLTRB(60, 40, 60, 180); // 추가정보 카드 안쪽 여백
  static const signupConsentCardPadding = EdgeInsets.fromLTRB(60, 40, 60, 40); // 동의 카드 안쪽 여백 (패드에 맞게 아래 80 → 40)

  // 동의 화면 (Figma 프레임 9)
  static const double consentContentHeight = 296; // 펼친 조항 내용 영역 높이
  // 동의서 글자·버튼 (패드에서 작다는 법동 피드백으로 Figma보다 키움)
  static const double consentTitleSize = 26; // 조항 제목, 동의함/동의안함, 모두 동의합니다
  static const double consentBodySize = 22; // 조항 내용, 전체 동의 설명
  static const double consentRadioSize = 32; // 동의함/동의안함 동그라미
  static const double consentCheckSize = 32; // 모두 동의 체크 상자

  // 회원가입 1단계 (기본 정보)
  static const double signupBasicHeaderGap = 37; // 헤더와 카드 사이
  static const double signupBasicButtonGap = 100; // 입력칸과 다음 버튼 사이

  // 회원가입 2단계 두 번째 화면
  static const double signupSchoolGradeGap = 66; // 학교 검색 버튼과 학년 칸 사이
  static const double signupAddressGap = 54; // 주소 칸과 방문 경로 사이
}
