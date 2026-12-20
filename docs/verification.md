# 금연핏 기말 프로젝트 — 실행 검증 기록

- 검증 정리일: 2026-12-21
- 구현 기준 커밋: `87a10c8` (Implement and verify GeumyeonFit final project)
- 검증 범위: Chrome Web, Flutter 자동 테스트, Android USB 실기기 Debug 실행
- 데이터: 수업용 테스트 및 샘플 기록. 실제 개인 흡연 정보로 해석하지 않는다.

## 1. 테스트 환경

| 항목 | 환경 |
|---|---|
| PC | Windows 11 26H2 (빌드 26300.10251) |
| Flutter / Dart | Flutter 3.47.5 stable / Dart 3.13.4 |
| Web | Chrome |
| Android 실기기 | Samsung Galaxy S24 Ultra (SM-S9280), Android 16 (API 36), ARM64 |
| Android SDK | Android toolchain 정상 확인, Build-tools 36.0.0 |
| 테스트 서버 | PC의 json-server, 포트 3000 |
| Android 연결 | USB 디버깅 및 adb reverse (tcp:3000 → tcp:3000) |
| 앱 실행 모드 | Debug (Android) |

## 2. 실제 실행 결과

| 검증 항목 | 결과 | 확인 방법 / 관찰 결과 |
|---|---|---|
| Flutter 의존성 및 정적 분석 | 일부 확인 | 앱 빌드 및 테스트 실행 성공. 별도 `flutter analyze` 출력은 미확인 |
| Flutter 자동 테스트 | 통과 (3/3) | `flutter test test/final_project_test.dart` — All tests passed! |
| Web 빌드 | 성공 | `flutter build web` — Built build\web |
| 오늘 빠른 기록 | 통과 | Web 수동 확인, Android에서 1개비 기록 후 당일 기록 2개비 확인 |
| 기록 추가, 수정, 삭제 | Web 통과 | 학생이 Web에서 직접 수동 확인. Android의 수정·삭제 버튼 표시 확인, 별도 동작 검증 미확인 |
| 목표 변경 및 화면 동기화 | Web 통과 | Web 수동 확인. Android에서는 홈·계획·설정의 현재 목표 20개비 일치 확인 |
| 새로고침 후 데이터 유지 | Web 통과 | 학생이 Web 새로고침 후 저장 데이터 유지 확인 |
| 앱 재시작 후 기록·목표 유지 | 일부 확인 | 자동 테스트에서 Provider 재생성 후 FakeApi에 저장된 기록과 목표 유지 확인. Android 앱 종료·재실행은 미확인 |
| 잘못된 숫자 입력 | 자동 테스트 통과 | 빈 문자열, 음수, 소수, 문자, 범위 초과 거부 및 0 허용. 실제 입력 화면의 오류 안내는 별도 미확인 |
| 최근 7일 기록 없음 | Web 통과 | Web에서 빈 상태 안내 화면 표시 확인 |
| 최근 7일 기록 및 평균 | 통과 | Web 수동 확인. Android에서 12월 21일 2개비 및 기록된 1일의 평균 2.0개비 표시 |
| 목표 달성 표시 | Android 표시 확인 | 12월 21일 2개비 / 당시 목표 10개비, 달성 표시 |
| 계획 및 감량 제안 | Android 표시 확인 | 7일 계획, 현재 목표 20개비, 규칙 기반 다음 목표 19개비 표시. 제안 적용 버튼 동작은 별도 미확인 |
| Android 실기기 실행 | 성공 | USB 연결, 앱 설치 및 5개 탭 표시·이동 확인 |
| 서버 중지 후 새로고침 | 미검증 | 오류 및 재시도 화면의 실제 동작 확인 필요 |
| Android 동작 줄이기 / 글자 크기 | 미검증 | 설정 화면의 시스템 동작 줄이기 상태 표시는 확인. OS 설정 변경 후 동작 비교 미실행 |
| Profile 모드 성능 | 미측정 | UI/Raster 프레임 및 메모리 수치 없음 |
| Release APK 설치·실행 | 미검증 | 확인된 실기기 실행은 Debug 모드 |
| 사용자 테스트 (3명, 30초 내 기록) | 미실행 | 외부 사용자 관찰 및 시간 측정 자료 없음 |

## 3. 자동 테스트 및 Web 빌드 증거

학생이 공유한 실제 터미널 결과의 핵심 출력:

```text
flutter test test/final_project_test.dart
00:29 +3: All tests passed!

flutter build web
√ Built build\web
```

자동 테스트는 입력 검증, 문자열/정수 ID 파싱, FakeApi를 이용한 빠른 기록·목표 저장·Provider 재생성·삭제를 확인한다. Mock API를 직접 사용하는 실제 Web/Android 동작 확인과는 구분한다.

Web 빌드 과정에서 Wasm 관련 안내 및 아이콘 폰트 경고가 출력되었지만 빌드가 성공했다.

## 4. Android 실행 방법 및 확인 결과

```cmd
flutter devices
adb reverse tcp:3000 tcp:3000
flutter run -d DEVICE_ID --dart-define=API_BASE=http://127.0.0.1:3000
```

- 실제 기기는 flutter devices에서 SM S9280 (mobile), Android 16 (API 36)로 인식되었다.
- 초기 빌드에서 NDK 28.2.13676358 설치 문제가 발생했으나 이후 실기기 앱 실행 및 서버 데이터 표시를 확인했다.
- USB reverse를 통해 실행 중인 PC mock 서버에 접근했다.
- 2026-12-21 촬영된 실제 앱 화면에서 오늘, 기록, 추세, 계획, 설정을 확인했다.

## 5. Android 실기기 스크린샷

스마트폰에서 캡처한 원본 화면이다. 모든 수치는 테스트 데이터이다. 기록 당시 목표와 현재 설정 목표는 서로 다른 값으로 저장·표시된다.

| 화면 | 증거 |
|---|---|
| 오늘 | [01-home.webp](screenshots/01-home.webp) — 1/20개비, 최근 평균 1.0개비 |
| 빠른 기록 | [02-quick-record.webp](screenshots/02-quick-record.webp) — 1개비 추가 BottomSheet |
| 흡연 기록 | [03-records.webp](screenshots/03-records.webp) — 12월 21일 2개비 기록 |
| 흡연 추세 | [04-trends.webp](screenshots/04-trends.webp) — 최근 7일 및 평균 2.0개비 |
| 목표 달성 | [05-trends-goal.webp](screenshots/05-trends-goal.webp) — 기록 없음과 0개비 구분, 당시 목표 10개비 달성 |
| 감량 계획 | [06-plan.webp](screenshots/06-plan.webp) — 현재 목표와 7일 계획 |
| 기록 기반 제안 | [07-plan-suggestion.webp](screenshots/07-plan-suggestion.webp) — 외부 AI API가 아닌 단순 규칙 기반 참고값 |
| 설정 | [08-settings.webp](screenshots/08-settings.webp) — 목표, 접근성 상태, 버전 2.0 및 로컬 서버 주소 |

### 주요 화면 미리보기

| 오늘 | 기록 | 추세 |
|---|---|---|
| ![오늘](screenshots/01-home.webp) | ![기록](screenshots/03-records.webp) | ![추세](screenshots/04-trends.webp) |

| 빠른 기록 | 계획 | 설정 |
|---|---|---|
| ![빠른 기록](screenshots/02-quick-record.webp) | ![계획](screenshots/06-plan.webp) | ![설정](screenshots/08-settings.webp) |

## 6. 결론과 한계

Chrome Web의 주요 기능, 자동 테스트 3개, Web 빌드, Android 실기기 Debug 실행 및 주요 화면을 확인했다. 성능 측정과 Release 설치, 접근성 설정 변경 검증, 다인 사용자 테스트 등 증거가 없는 항목은 완료로 간주하지 않는다. PC mock 서버 연결이 필요한 수업용 앱으로, 독립적인 배포용 서비스가 아니다.
