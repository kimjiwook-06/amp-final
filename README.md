# 어디 뒀지? v2

## 1. 앱 소개

**이름이 기억나지 않아도 색과 용도를 검색해 마지막으로 기록한 자리를 찾는 Flutter 앱.** 외출 준비나 방 정리 중에 자주 잊는 물건을 사진과 함께 등록합니다. 저장된 기록은 이름, 색, 용도, 위치로 찾을 수 있고, 상세에서 사진과 기록 시각을 확인할 수 있습니다. 자리가 바뀌면 위치를 수정하고, 찾았다면 그 시각도 남깁니다. 중간 프로젝트의 화면 흐름을 이어 받아 실제 서버 저장과 두 화면의 상태 공유를 연결했습니다.

| 특징 검색 | 물건 상세 | 사진 기록 |
|---|---|---|
| ![특징 검색](docs/final-evidence/search.png) | ![물건 상세](docs/final-evidence/detail.png) | ![사진 기록](docs/final-evidence/capture.png) |

## 2. 문제와 목적

**외출 직전, 이름이 잘 기억나지 않는 물건을 찾는 대학생이 색과 용도로 마지막 기록 위치를 확인하게 한다.** [중간 기획의 고객 여정](docs/기획상세.md) 중 나가기 직전 이어폰을 찾는 순간을 근거로 선정했다. 성공은 새 기록을 등록하고 검색해서 상세를 열고, 위치를 수정한 뒤 앱을 다시 실행해 같은 위치를 확인할 수 있는지로 판단한다. [목표 문서](docs/goal.md)

## 3. 사용 기술

| 기술 | 어디에 썼나 |
|---|---|
| Future, async/await | [ItemRepository](lib/data/item_repository.dart)의 HTTP 요청, [CaptureScreen](lib/screens/capture_screen.dart)의 사진 선택과 예시 후보 대기 |
| Stateless / Stateful | [ItemResult](lib/screens/c_result_sheet.dart)는 서버 결과를 표시. ItemForm은 입력, 오류, 전송 중 상태를 화면 안에서 관리 |
| Form / 검증 | [ItemForm](lib/screens/item_form.dart)에서 이름·위치 공백과 길이 확인. 오류 화면에서 입력 보존 |
| FutureBuilder | [FindHome](lib/screens/a_list_screen.dart)에서 GET 결과에 따라 로딩·오류·빈·데이터 표시 |
| Provider / ChangeNotifier | [ItemsModel](lib/viewmodels/items_model.dart)이 목록·상세 사이에 같은 기록 공유 |
| json-server | [로컬 서버](mock_server/server.cjs)가 GET /items, POST /items, PATCH /items/:id로 읽기·쓰기 |

## 4. 설계와 구현

[시스템 아키텍처 그림과 데이터 흐름](docs/architecture.md)에서 클래스와 코드 경로를 함께 확인할 수 있다. GET 응답은 JSON에서 Item으로 바꾸고, 목록과 상세에서 같은 데이터로 표시한다. 입력이 유효할 때 HTTP 쓰기 요청을 보내고, 응답으로 공유 상태를 갱신한다.

| 화면 | 하는 일 | 연결 |
|---|---|---|
| 물건 찾기 / 내 기록 | GET, 검색, 목록 | 사진 기록 또는 물건 상세 |
| 사진으로 기록 | 앨범 사진, Android 카메라, 예시 사진 선택 | 기록 확인 |
| 기록 확인 / 위치 수정 | Form 검증, POST 또는 PATCH | 기록 완료 |
| 기록 완료 | 서버 성공 응답, 체크 표시 | 물건 찾기와 새 기록 |
| 물건 상세 | 사진과 기록 시각, 위치 변경과 찾은 시각 저장 | 위치 수정 또는 기록 완료 |

저장에 성공한 순간을 알려 주기 위해 체크 표시가 짧게 커진다. 동작 줄이기 설정에서는 즉시 표시한다. [선택한 확장](docs/menu.md)

## 5. 검증과 고찰

- [검증 보고서](docs/verification.md)와 [30초 Android 데모](docs/final-evidence/android-demo-30s.mp4). USB 실기기가 연결되지 않아 Android Emulator에 APK를 설치하고 검증했다.
- [가상 스토어 페이지](docs/final-evidence/store-page.png)와 [다크패턴 비교](docs/verification.md#다크패턴-비교). 실험 화면에 미리 체크된 선택을 표시하고 정직한 버전에서 기본 해제와 비교한다.
- [동료 리뷰 기록지](docs/user-reviews.md)는 실제 응답 수집 대기. [11–15주 포트폴리오](docs/portfolio.md)는 현재 결과에 근거한 회고 자료다.
- 개인 시연용 앱이다. 로컬 서버가 필요하고 여러 사용자의 계정을 분리하지 않는다. 등록 예시의 AI 이름은 미리 준비한 후보이며 실제 사진은 기기의 선택 기능으로 가져온다. 음성 인식은 범위에 없다.

## 6. 실행 방법

Flutter stable, Node.js 18 이상과 npm이 필요하다. VS Code의 Run and Debug에서 **어디 뒀지? (Chrome + API)** 를 선택해 F5를 누르면 로컬 API가 준비된 뒤 Chrome이 열린다.

Windows에서 Start-Demo.cmd를 실행하거나 아래 두 터미널을 사용할 수도 있다.

```sh
cd mock_server
npm ci
npm run mock
```

```sh
flutter pub get
flutter run -d chrome
```

| 환경 | API 기본 주소 |
|---|---|
| Chrome | http://localhost:3000 |
| Android Emulator | http://10.0.2.2:3000 |
| Android USB 실기기 | adb reverse 후 --dart-define=API_BASE=http://127.0.0.1:3000 |

자세한 조작 흐름, LAN 주소 설정은 [실행 안내](실행안내.md). 예시 db.json은 시드이며 실행 변경값은 db.local.json에 남는다.

## 7. 참고 자료와 AI 사용 기록

- [기말 가이드](https://gai3008-final-a6099841.miri.dev), [수업용 기말 starter](https://github.com/hongsw/gai3008-final-starter), [중간 앱 저장소](https://github.com/kimjiwook-06/amp-midterm)
- [Flutter](https://docs.flutter.dev/), [provider](https://pub.dev/packages/provider), [image_picker](https://pub.dev/packages/image_picker), [json-server 0.17.4](https://github.com/typicode/json-server/tree/v0.17.4)
- [AI 사용 상세](docs/ai-final.md). Codex의 Repository/Provider 구조를 채택했고, 입력 검증과 AI 후보 확인 UX를 고쳤으며, 미리 정한 검색 응답과 가짜 저장을 버렸다. 예시 서랍 사진은 중간 앱에서 사용한 AI 생성 이미지다.
- 과정 기록은 [progress.md](docs/progress.md). 최종 제출 참조는 Git 태그 v2.0. 작성자 JIN ZHIXU.
