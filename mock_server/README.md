# 시연용 json-server

Node.js 18 이상. npm ci 후 npm run mock. 데이터 URL은 http://localhost:3000/items.

- db.json은 배포용 예시 데이터다. 실행 중 수정은 최초 실행 시 생성되는 git 제외 파일 db.local.json에 남는다.
- 항목은 GET /items로 읽고 POST /items로 등록한다. 위치·특징과 찾은 시각은 PATCH /items/:id로 수정한다.
- 동일한 등록 양식이 네트워크 오류로 재전송되면 요청 ID로 기존 저장 결과를 돌려준다.
- PORT, HOST, DB_PATH를 지정해 검증 작업을 격리할 수 있다. 기본 호스트는 127.0.0.1이다.
- 개인 학습용 서버다. 사진은 이 PC의 실행 DB에 저장된다. 개인 사진을 공유 Git 저장소나 공개 서버에 두지 않는다.
