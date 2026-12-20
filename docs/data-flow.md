# 데이터 흐름 뷰

```mermaid
sequenceDiagram
  actor U as 사용자
  participant UI as HomeScreen
  participant P as SmokingProvider
  participant A as ApiService
  participant S as json-server/db.json
  U->>UI: 빠른 기록 +1 확인
  UI->>P: quickAdd()
  P->>A: createRecord 또는 updateRecord
  A->>S: POST /records 또는 PATCH /records/id
  S-->>A: 저장된 JSON
  A-->>P: SmokingRecord
  P->>P: 기록 갱신, notifyListeners()
  P-->>UI: 오늘 수치 / 추세 / 기록 갱신
```

앱 최초 실행 시 GET /records 와 GET /settings/1을 호출한다. 실패 시 오류와 재시도를 표시한다. 저장 성공 후에만 화면 상태를 바꾼다. 목표는 PATCH /settings/1로 저장한다. 기존 기록의 당시 목표를 보존한다. 한 날짜당 기록 하나이며 중복 날짜 입력 시 수정을 안내한다. 최근 7일 평균은 실제 기록이 있는 날짜만 포함한다.
