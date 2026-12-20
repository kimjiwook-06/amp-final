# 기말 검증 결과

## 빌드와 테스트

Flutter 3.47.5 / Dart 3.13.4, Windows 11. flutter analyze, flutter test(7건), flutter build web, flutter build apk --debug 성공. 테스트는 GET 오류와 재시도, 빈 목록, Form 공백 검증, 수정 후 공유 상태 반영, 기존 JSON 호환, 검색, 동작 줄이기 설정으로 구성했다.

## 목록의 네 상태

| 상태 | 재현 조건 | 캡처 |
|---|---|---|
| 로딩 | 브라우저에서 GET 응답을 지연 | [로딩](final-evidence/state-loading.png) |
| 오류 | 브라우저에서 요청 연결 차단 | [오류](final-evidence/state-error.png) |
| 빈 기록 | 분리한 DB에서 빈 목록 GET | [빈 기록](final-evidence/state-empty.png) |
| 데이터 | 예시 DB에서 GET 성공 | [데이터](final-evidence/state-data.png) |

## 쓰기와 재시도

- 이름과 위치는 Form으로 검증한다. [위치 누락 메시지](final-evidence/validation.png)
- Chrome에서 테스트 등록 POST 201, 위치 변경 PATCH 200. [등록 완료](final-evidence/post-complete.png), [수정 완료](final-evidence/patch-complete.png), [목록 갱신](final-evidence/after-patch-list.png)
- 수정값 ‘가방 안쪽 칸’은 API, 디스크 JSON과 브라우저 다시 열기에서 확인. [요청과 응답 기록](final-evidence/http-verification.json). Chrome에서 앨범 JPEG 선택과 서버 이미지 바이트 저장도 확인했다.

## Android 설치와 조작

작업 환경에 USB 실기기가 연결되지 않아 Android Emulator(API 37.0, x86_64)로 대체했다. APK 설치 후 예시 사진 → 필수 입력 확인 → Pocket note 등록 → 검색 → 상세 → Study bag으로 위치 수정 → 목록을 검증했다. [설치 실행 화면](final-evidence/android-installed.png), [30초 Android 데모](final-evidence/android-demo-30s.mp4), [서버 기록](final-evidence/android-server-record.json), [앱을 다시 연 뒤의 목록](final-evidence/android-after-restart.png)

## 애니메이션

ItemResult의 체크가 서버 응답을 받은 직후 420ms 동안 커진다. 사용자가 언제 저장이 끝났는지 알아차릴 수 있다. MediaQuery.disableAnimations가 참이면 같은 결과를 0ms로 표시한다. [코드](../lib/screens/c_result_sheet.dart)

## 다크패턴 비교

학습 메뉴에서 **다크패턴 예시**를 열고 **정직한 버전으로 보기**를 켜서 비교한다. 미리 체크된 선택은 기본 선택을 사용자의 동의처럼 보이게 한다. 정직한 버전은 기본 체크를 끈다. 예시에서는 알림을 등록하거나 개인정보를 저장하지 않는다.

| 미리 체크된 선택 | 정직한 버전 |
|---|---|
| ![미리 체크된 선택](final-evidence/pattern-prechecked.png) | ![정직한 버전](final-evidence/pattern-honest.png) |

## 남은 확인

실제 동료 응답은 [리뷰 기록지](user-reviews.md)에 수집한다. Android 검증은 에뮬레이터 기준이며 카메라는 실제 기기에서 추가 확인이 필요하다.
