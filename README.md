# Yoots

Flutter로 만든 윷놀이 프로토타입입니다.  
로컬 멀티플레이와 `User vs COM` 모드를 지원하며, 윷 던지기부터 말 이동, 업기, 잡기, 지름길, 승패 판정까지 한 사이클을 플레이할 수 있습니다.

## Features

- `User vs User`, `User vs COM` 두 가지 게임 모드
- 윷/모 추가 턴 처리
- 같은 팀 말 업기
- 상대 말 잡기 및 추가 턴 처리
- 코너 및 중앙 지름길 이동 규칙 반영
- 진행 로그 확인
- Flutter 테스트 포함

## Tech Stack

- Flutter
- Dart
- Material 3

## Project Structure

```text
lib/
  app/                    앱 진입점과 테마
  core/models/            공통 모델
  features/game/logic/    윷 결과 계산, 말판 경로 규칙
  features/game/models/   게임 상태와 말 데이터
  features/game/state/    게임 진행 제어
  presentation/screens/   홈, 게임, 결과 화면
  presentation/widgets/   말판, 윷 UI, 모드 선택 UI

test/
  features/game/logic/    말판 이동 규칙 테스트
  features/game/state/    업기/잡기/추가 턴 테스트
```

## Getting Started

### Requirements

- Flutter SDK 3.24.4 / Dart SDK 3.5.4 (자동 배포에서 사용하는 버전)

### Install

```bash
flutter pub get
```

### Run

```bash
flutter run
```

웹으로 실행하려면:

```bash
flutter run -d chrome
```

macOS로 실행하려면:

```bash
flutter run -d macos
```

## Test

```bash
flutter test
```

## Game Flow

1. 홈 화면에서 게임 모드를 선택합니다.
2. 게임 시작 후 현재 턴 플레이어가 윷을 던집니다.
3. 이동 가능한 말이 있으면 선택해서 이동합니다.
4. 업기, 잡기, 추가 턴 규칙이 자동 처리됩니다.
5. 0번 칸에 정확히 도착한 말은 판 위에 남습니다. 다음 이동으로 0번 칸을 넘어가면 완주하며, 말 4개가 모두 완주하면 승리합니다.

현재 차례는 안내 카드와 버튼에 플레이어 1은 빨강, 플레이어 2(COM)는 파랑으로 표시됩니다.

## Current Scope

현재 프로젝트는 윷놀이 핵심 규칙과 기본 UI에 집중한 프로토타입입니다.

- 온라인 멀티플레이는 없습니다.
- 저장/불러오기는 없습니다.
- COM은 규칙 기반 선택 로직을 사용합니다.
- Android, macOS, Web 구조가 포함되어 있습니다.

## Repository

개발 원본: https://github.com/RealHogoo/-yoots

공개 배포판·APK·CMS 연결: https://github.com/jaemision-lab/yoots

## CMS 등록과 자동 배포

js 홈페이지의 **게임 관리 → 링크 연결**, 또는 **개별 화면 → ＋ 게임**에
`https://github.com/jaemision-lab/yoots`를 입력합니다. 게임 정보와 배포 파일을 자동으로 가져옵니다.
게임 블록을 추가한 뒤 개별 화면을 저장합니다.

상세 설정을 직접 조절할 때는 아래 값을 사용합니다.

| 항목 | 값 |
|---|---|
| 게임 이름 | Yoots · 윷놀이 |
| GitHub 저장소 주소 | `https://github.com/jaemision-lab/yoots` |
| 가져올 빌드 | 정식 배포 · Releases |
| 동기화할 자료 | 전체 · 웹 게임 / 설치 파일 / 설명 / README |
| 새 빌드 자동 동기화 | 켜기 |

공개 Releases를 읽으므로 CMS에 GitHub 토큰을 입력하지 않습니다.
**홈페이지에 공개**를 켜고 **GitHub에서 동기화하고 저장**을 누릅니다.
이후 **개별 화면 → 블록 추가 → 게임**에 같은 저장소 주소를 입력해 저장·게시합니다.
표시 순서는 **소개 → 웹 게임 → Android 설치 파일 다운로드 → README**입니다.

main에 push하면 GitHub Actions가 테스트 후 웹 게임과 서명 APK를 빌드하고
`cms-game-bundle` 산출물을 보관합니다. 정식 배포는 `pubspec.yaml`의 버전과 빌드 번호를
함께 올린 후 같은 버전의 태그를 push합니다. 예를 들어 `0.1.3+4`의 태그는 `v0.1.3`입니다.
태그 빌드가 성공하면 `jaemision-lab/yoots` Releases에 아래 파일을 공개하고 CMS가 통상5분 이내 확인합니다.

- `cms-game-bundle.zip`: 소개·웹 게임·서명 APK·README를 포함하는 CMS 동기화 묶음
- `Yoots-<버전>+<빌드 번호>.apk`: Android 설치 파일
- APK의 `.sha256` 파일과 `release.json`: 체크섬·버전·소스 커밋 정보

웹 게임은 CMS의 분리된 iframe에서 실행하며 서비스 워커를 등록하지 않습니다.
게임 연산은 방문자의 기기에서 수행합니다. 두 사람이 하는 모드는 한 기기에서 번갈아
플레이하는 방식이며, 네트워크 대전 기능은 없습니다.

### 배포 인증과 로컬 빌드

Android 배포는 전용 키로 서명합니다. 저장소의 Actions secrets에
`ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_PASSWORD`,
`ANDROID_KEY_ALIAS`를 설정합니다. 인증서 SHA-256은 `docs/release-certificate.sha256`으로
확인하며 CI가 APK 서명과 일치하는지 검증합니다. 키와 비밀번호는 Git에 올리지 않습니다.
키를 바꾸면 기존 설치본을 같은 서명으로 갱신할 수 없으므로 배포 키를 보관해야 합니다.

공개 배포 대상은 Actions variable `PUBLIC_RELEASE_REPOSITORY=jaemision-lab/yoots`로 설정합니다.
Actions secret `PUBLIC_RELEASE_TOKEN`에는 해당 공개 배포 저장소의 Releases에 게시할 인증을
저장합니다. CMS에는 이 인증을 넣지 않습니다. 정식 배포 파일은 공개 배포 저장소에 게시합니다.

로컬 Android 빌드에는 `android/key.properties`의 `storeFile`, `storePassword`,
`keyAlias`, `keyPassword`가 필요합니다. 이 파일과 키 저장소는 Git에서 제외합니다.

```sh
flutter build apk --release
flutter build web --release --web-renderer html --base-href / --pwa-strategy=none --no-web-resources-cdn
python3 tool/package_cms_release.py
```

생성된 `build/releases/cms-game-bundle.zip`을 Releases에 첨부하거나 압축 안의
`web/` 내용과 APK를 CMS에 각각 직접 올릴 수도 있습니다. APK만으로 웹 플레이를 제공하지는 않습니다.
