# 아이폰 출시 인계

2026-12-29 기준입니다. 빌드 방법의 요약은 README의 "아이폰 빌드"에, 스토어 문안은 `store/app-store-ko.md`에 있습니다. 이 저장소는 공개되어 있으므로 계정 이메일, 팀 ID, 연락처, 키는 적지 않습니다.

## 지금 상태

| 항목 | 상태 |
| --- | --- |
| 번들 ID | `com.interest.whophone` (확정) |
| App Store Connect 앱 | 만들어짐. Apple ID `6853355164`, SKU `whophone` |
| TestFlight | 1.0 (4)가 내부 그룹 "내부 테스트"에 연결됨 |
| 빌드 4가 담은 코드 | 커밋 `0308058`. 객실 614와 제품명을 뺀 화면이 들어 있음 |
| 다음 빌드 번호 | 5. 프리셋의 `application/version`은 아직 4입니다 |
| 스토어 버전 | 프리셋의 `application/short_version`은 1.0입니다. App Store Connect의 버전 1.0과 맞습니다 |
| 심사 제출 | 하지 않음 |

빌드 3과 4의 시작 속도는 실제 아이폰에서 아직 확인되지 않았습니다.

## 시작할 때 검은 화면

빌드 1은 켠 뒤 오래 검은 화면이라 멈춘 것처럼 보였습니다. 실제 로딩은 Linux와 맥에서 1초 안팎입니다.

추정 원인은 `low_processor_mode`입니다. 이 설정이 켜져 있으면 움직임이 없는 첫 화면은 3초 동안 한 번만 그려집니다. Godot 4.8의 iOS OpenGL 화면은 이전 그림을 보관하지 않아서, 화면을 건드릴 때까지 검게 남을 수 있습니다. 소스와 프레임 수로 추정한 것이고 기기에서 증명하지는 못했습니다.

빌드 3에 넣은 수정:

- `project.godot`의 `run/low_processor_mode.ios=false`. 배터리를 더 쓰지만, 빌드 4 결과가 나오기 전에는 되돌리지 않습니다.
- 시작 화면 그림: `assets/boot.png`, `ios/launch@2x.png`, `ios/launch@3x.png`

확인 방법: TestFlight에서 빌드 4를 깔고, 화면을 건드리지 않은 채 사건 목록이 나올 때까지 몇 초인지 잽니다.

## 새 빌드 만들어 올리기

필요한 것: macOS, Xcode 26 이상(확인한 것은 27.2), Godot 4.8 stable, 4.8 iOS 내보내기 템플릿. Xcode에 배포 권한이 있는 Apple 계정이 로그인되어 있어야 합니다.

지금 쓰는 맥에는 이렇게 준비되어 있습니다.

- 저장소: `~/dev-build/who-phone` (`export_presets.cfg`에 팀 ID를 넣은 것만 저장소와 다름)
- Godot 4.8: `~/dev-build/tools/godot-4.8/Godot.app`. `/Applications/Godot.app`은 4.7.2이므로 이 프로젝트에 쓰지 않습니다.
- 이 맥에서는 Godot 4.8의 iOS 시뮬레이터 빌드가 링크에 실패합니다. 실제 아이폰으로 확인합니다.

순서:

1. `main`을 받습니다. iOS 프리셋의 `application/version`이 올릴 번호와 같은지 확인합니다. 지금 값은 4이고 이미 올렸으므로 다음에는 5로 올려 커밋합니다. 같은 번호는 다시 올릴 수 없습니다.
2. 맥에서만 `application/app_store_team_id`를 채웁니다. 커밋하지 않습니다.
3. Xcode 프로젝트를 만듭니다. 프리셋은 `export_project_only=true`라 여기까지만 합니다.

   ```bash
   mkdir -p build/ios
   touch build/.gdignore
   ~/dev-build/tools/godot-4.8/Godot.app/Contents/MacOS/Godot --headless --path . --import
   ~/dev-build/tools/godot-4.8/Godot.app/Contents/MacOS/Godot --headless --path . --export-release "iOS" build/ios/who-phone.ipa
   ```

   `build/.gdignore`가 없으면 Godot이 이전 빌드의 아이콘까지 읽으려다 오류를 냅니다.

4. `build/ios/who-phone.xcodeproj`를 Xcode로 열고 대상을 Any iOS Device로 둔 뒤 Product > Archive를 합니다. 서명은 자동 서명입니다.
5. Organizer에서 Distribute App > App Store Connect > Upload를 고릅니다.
6. App Store Connect에서 처리가 끝나면 TestFlight의 "내부 테스트" 그룹에 새 빌드를 직접 추가합니다. 자동 배포는 꺼져 있습니다.

## App Store Connect에 넣은 것

`store/app-store-ko.md`의 이름, 부제, 프로모션 텍스트, 설명, 키워드, 심사 메모, 게임 하위 카테고리(퍼즐, 어드벤처)와 `store/screenshots/`의 6.9형, 6.3형 여섯 장씩을 넣고 저장했습니다. "로그인 필요"는 꺼 두었습니다.

문안에 없지만 이미 채워져 있어 그대로 둔 것:

- 지원 URL, 마케팅 URL, 저작권: 같은 회사의 다른 서비스 값입니다. 이 게임에 맞는지 확인해야 합니다.
- 추가 카테고리: 엔터테인먼트
- 버전 1.0에 빌드 1이 선택되어 있습니다. 출시할 빌드로 바꿔야 합니다.

## 출시 전에 남은 일

1. 빌드 4의 시작 시간과 객실 614 확인
2. App Store Connect의 버전 1.0에서 출시할 빌드를 4로 바꾸기. 전에는 빌드 1이 선택되어 있었습니다.
3. App Store Connect에 고친 문안과 스크린샷을 다시 넣기. 저장소의 문안과 스크린샷은 제품명을 빼 두었습니다. Connect에 저장된 값은 아직 이전 문안일 수 있습니다.
4. 이 게임의 개인정보 처리방침 URL과 지원 URL. 문안은 `store/privacy-ko.md`, `store/support-ko.md`에 있고, 공개 주소는 아직 없습니다.
5. 연령 등급 설문. 답할 내용은 `store/app-store-ko.md`에 있습니다.
6. 앱 개인정보 라벨. 이용 통계는 웹 빌드에서만 동작하고 아이폰에서는 보내지 않습니다.
7. 가격과 출시 국가
8. 심사 제출은 jun의 확인을 받은 뒤에 합니다.

프리셋 버전은 1.0 (4)로 맞춰 두었습니다. 사건 목록에서 수신인은 무료이고, 나머지 사건은 ₩2,200, 남은 네 사건 묶음은 ₩5,500으로 표시됩니다.

App Store Connect에 비소모품으로 만들 상품입니다. 가격은 대한민국 기준입니다.

| 상품 ID | 내용 | 가격 |
| --- | --- | --- |
| `com.interest.whophone.lost` | 유실물 | ₩2,200 |
| `com.interest.whophone.room` | 객실 614 | ₩2,200 |
| `com.interest.whophone.dorm` | 기숙사 518 | ₩2,200 |
| `com.interest.whophone.taxi` | 야간 택시 | ₩2,200 |
| `com.interest.whophone.pack` | 남은 사건 모두 | ₩5,500 |

아이폰 빌드에 `IOSInAppPurchase` 플러그인이 들어가기 전에는 유료 사건이 열리지 않습니다. 플러그인을 넣은 뒤 샌드박스 계정으로 구입과 구입 항목 복원을 확인합니다. 제출 전에 남은 일 7번의 가격은 앱 무료, 앱 내 구입 있음으로 맞춥니다.

심사에서 남을 수 있는 점:

- 화면의 잠금 화면, 홈 화면, 문자 화면은 실제 휴대폰과 닮았습니다. 제품명 문구는 게임과 스토어 문안에서 빼 두었습니다.
