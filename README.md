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
원래 Flutter 프로젝트의 루트에 이 패키지의 **내용물**을 덮어쓴다. `.git`, `android`, `web`, `windows` 폴더는 보존한다. 기존 db.json에 개인 기록이 있으면 먼저 백업한다.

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

## Android USB 실기기
개발자 옵션 및 USB 디버깅 허용 후 `flutter devices`, `adb devices`로 연결 확인.
`android/app/src/main/AndroidManifest.xml`에서 `<manifest>`의 직접 자식으로 `<uses-permission android:name="android.permission.INTERNET" />` 추가(이미 있으면 생략). `<application>`에 `android:usesCleartextTraffic="true"` 추가(로컬 수업용 HTTP만; 공개 배포 시 HTTPS 사용).
```cmd
adb reverse tcp:3000 tcp:3000
flutter run -d DEVICE_ID --dart-define=API_BASE=http://127.0.0.1:3000
flutter run -d DEVICE_ID --profile --dart-define=API_BASE=http://127.0.0.1:3000
flutter build apk --release --dart-define=API_BASE=http://127.0.0.1:3000
adb install -r build\app\outputs\flutter-apk\app-release.apk
```
DEVICE_ID는 `flutter devices` 출력의 실제 ID로 교체한다. 명령은 순서대로 실행하며 `flutter run` 종료 후 다음 모드를 실행한다. adb reverse와 서버가 실행 중일 때만 위 주소가 동작한다. 무선/LAN 연결 시 PC IP를 사용한다. 학교 Wi-Fi가 기기 간 통신을 막으면 USB를 권장한다.

## 검증 및 제출
`docs/architecture.md`, `docs/data-flow.md`, `docs/verification.md`, `docs/prompt-log.md` 참고. 현재 패키지는 AI 초안으로 Flutter 빌드 및 실기기 검증은 아직 수행하지 않았다. 실제 성공한 빌드만 커밋하고 최종 커밋에 v2.0 태그를 붙인다. 중간 프로젝트의 기존 문서는 설계 이력이며 기말 변경 내용은 최신 문서 참조.
