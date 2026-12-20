# GAI3008 기말 프로젝트 작업 규칙

- 기존 앱의 사용자 문제와 접근 가능한 화면 흐름을 유지한다.
- 화면 → Provider / ChangeNotifier → ItemRepository → json-server 경계를 지킨다.
- 목록의 로딩·오류·빈·데이터 상태와 POST·PATCH 결과를 확인한다.
- 화면에 민감 정보와 비밀 키를 넣지 않는다. 서버는 시연용으로만 사용한다.
- AI 생성 예시 사진과 미리 준비한 AI 답을 화면에서 밝힌다. 다크패턴은 별도 학습 화면에서만 비교한다.
- 움직임은 MediaQuery.disableAnimations를 따른다.
- flutter analyze, flutter test, flutter build web이 통과한 뒤 작은 단위로 커밋한다. docs/progress.md에 한 줄을 남긴다.
- 커밋 마지막 줄에 AI: 도구 / 받아들임 / 고침 / 버림을 기록한다.
- 강제 푸시, rebase, reset --hard, 커밋 amend를 사용하지 않는다.
