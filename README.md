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

- Flutter SDK 3.3+
- Dart SDK 3.3+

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
5. 한 플레이어의 말 4개가 모두 도착하면 승리합니다.

## Current Scope

현재 프로젝트는 윷놀이 핵심 규칙과 기본 UI에 집중한 프로토타입입니다.

- 온라인 멀티플레이는 없습니다.
- 저장/불러오기는 없습니다.
- COM은 규칙 기반 선택 로직을 사용합니다.
- Android, macOS, Web 구조가 포함되어 있습니다.

## Repository

GitHub: https://github.com/RealHogoo/-yoots
