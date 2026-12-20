# 금연핏 (GeumyeonFit) — GAI3008 기말 프로젝트

기존 중간고사 앱을 실제로 동작하는 기록 앱으로 확장한 개인 프로젝트. 사용자가 하루 흡연량을 간편하게 기록하고 목표와 최근 7일의 변화를 확인한다.

## 기능
- 오늘: 빠른 기록 BottomSheet → 서버 저장 → 수치 애니메이션
- 기록: 날짜별 추가, 수정, 삭제, 입력 검증
- 추세: 최근 7일 기록, 평균, 목표 달성, FutureBuilder 4상태
- 계획: 일일 목표와 규칙 기반 감량 제안
- 설정: 목표 저장, 시스템 동작 줄이기 상태, 앱 정보

Provider/ChangeNotifier, HTTP, json-server, Form, FutureBuilder 사용. 실제 AI API, Firebase, 로그인 없음. 기록은 서버의 db.json에 저장되며 서버가 실행되어야 한다. 기존 10월 기록은 수업용 샘플이며 현재 7일 그래프에 표시되지 않는다. 오늘 기록을 추가하여 확인한다.

## 실행 (Windows / VS Code)
이 저장소의 Flutter 프로젝트 루트에서 실행한다. 기존 db.json에 개인 기록이 있으면 먼저 백업한다. 수업 시연에는 실제 민감 정보 대신 테스트 데이터를 사용한다.

터미널 1 (서버):
```cmd
cd mock_server
npm install
npm run mock
```
터미널 2 (프로젝트 루트):
```cmd
flutter pub get
flutter analyze lib test/final_project_test.dart
flutter test test/final_project_test.dart
flutter run -d chrome
```
API: http://localhost:3000/records 및 /settings/1. 서버 주소는 `--dart-define=API_BASE=...`로 변경 가능.

## Android USB 실기기 (Debug)
Android SDK 및 프로젝트에서 요구하는 NDK를 설치한다. 스마트폰의 개발자 옵션 및 USB 디버깅을 허용하고 USB로 PC에 연결한다. 먼저 위 서버를 실행한 상태에서 다음 명령을 실행한다.

```cmd
flutter devices
adb devices
adb reverse tcp:3000 tcp:3000
flutter run -d DEVICE_ID --dart-define=API_BASE=http://127.0.0.1:3000
```

DEVICE_ID는 실제 기기 ID로 바꾼다. adb 명령을 찾지 못하면 Windows에서 `"%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"`를 사용한다. adb reverse와 PC의 mock 서버가 동작하는 동안 안드로이드 기기에서 위 API 주소에 연결할 수 있다. 로컬 HTTP는 수업용이며 공개 배포 시 HTTPS 및 별도의 보안 구성이 필요하다.

## 검증 및 제출
2026-12-21 기준, Windows Chrome에서 주요 기능 수동 검증, Flutter 자동 테스트 3개 통과, Web 빌드 성공, Samsung Galaxy S24 Ultra (SM-S9280, Android 16) 실기기의 Debug 앱 실행 및 주요 화면 동작을 확인했다. 실기기 스크린샷 8장은 [docs/verification.md](docs/verification.md)에서 확인할 수 있다.

Profile 성능 측정, Release APK 설치 검증, 실제 다인 사용자 테스트는 아직 결과를 기록하지 않았다. 검증한 항목과 미검증 항목은 분리하여 기록했다.

설계 및 구현 문서: [아키텍처](docs/architecture.md) · [데이터 흐름](docs/data-flow.md) · [최종 디자인 가이드](docs/design-guide-final.md) · [AI 활용 기록](docs/prompt-log.md). 최종 빌드 확인 후 해당 커밋에 v2.0 태그를 붙인다. 중간 프로젝트 문서는 설계 이력으로 보존한다.
