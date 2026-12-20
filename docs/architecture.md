# 시스템 아키텍처와 데이터 흐름

## 시스템 아키텍처

```mermaid
flowchart TB
  A["화면 · FindHome / ItemDetail / ItemForm"] -->|"사용자 입력 · context.read"| B["ItemsModel · ChangeNotifier"]
  B -->|"notifyListeners · context.watch"| A
  B --> C["ItemRepository / JsonItemRepository"]
  C -->|"HTTP GET · POST · PATCH"| D["json-server · 런타임 JSON"]
  D -->|"상태 코드 · JSON"| C
```

| 구조 | 결정과 확인 | 코드 위치 |
|---|---|---|
| 화면 | 목록과 상세는 같은 Item을 ID로 읽는다. 입력 중인 초안은 Form 화면에만 둔다. | lib/screens/a_list_screen.dart, b_detail_screen.dart, item_form.dart |
| 상태 | ChangeNotifier가 저장 응답을 목록에 반영하고 다시 읽는다. 목록은 FutureBuilder로 요청 단계를 표시한다. | lib/viewmodels/items_model.dart |
| 데이터 | Repository만 HTTP를 호출한다. ItemDraft는 입력, Item은 서버 기록이다. | lib/data/item_repository.dart, lib/models.dart |
| 저장 | 쓰기 요청은 개인용 로컬 DB에 기록된다. 예시 DB와 실행 DB를 나눴다. | mock_server/server.cjs, db.json |

## 데이터 흐름

```mermaid
flowchart LR
  Get["가져오기 · GET /items"] --> Parse["정리 · UTF-8 JSON → Item"]
  Parse --> View["보여 주기 · 목록과 상세"]
  View --> Filter["가공 · 특징 검색 / Form 검증"]
  Filter --> Write["쓰기 · POST 새 기록 / PATCH 위치"]
  Write --> Share["공유 · 응답 반영 → 목록과 상세 갱신"]
  Share --> View
```

- 검색은 현재 목록의 이름, 색, 용도, 위치에서 공백으로 나눈 검색어를 모두 찾는다.
- 서버 응답이 성공했을 때만 완료 화면을 연다. 오류에서는 입력값을 유지하고 다시 시도할 수 있다. 등록 응답 유실 시 같은 요청 ID로 기존 기록을 돌려준다.
- 예시 사진의 사각형은 예시 값이다. 위치는 텍스트와 기록 시각으로 읽는다. 사용자 사진은 서버가 별도로 분석하지 않는다.
