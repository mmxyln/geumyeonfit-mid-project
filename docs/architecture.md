# 시스템 아키텍처 (기말 구현 초안)

```mermaid
flowchart TD
  A[오늘 / 기록 / 추세 / 계획 / 설정] --> B[SmokingProvider / ChangeNotifier]
  B --> C[ApiService / HTTP]
  C --> D[json-server :3000]
  D --> E[(db.json: records, settings)]
  E --> D --> C --> B --> A
```

| 구성 | 코드 | 역할 |
|---|---|---|
| UI | lib/main.dart, lib/screens/ | 사용자 입력 및 화면 표시 |
| 상태 관리 | lib/smoking_provider.dart | 기록과 목표 공유, notifyListeners |
| 모델 | lib/models.dart | JSON 변환, 입력 범위 검증 |
| 통신 | lib/api.dart | GET, POST, PATCH, DELETE 및 오류 처리 |
| 저장 | mock_server/db.json | 날짜별 기록과 기본 목표 유지 |

중간 프로젝트에서는 화면마다 임시 상태를 관리했다. 기말에는 단일 Provider를 두어 기록 변경이 다른 화면에도 반영되도록 설계했다. 실제 실행과 코드 대조는 검증 단계에서 확인한다.
