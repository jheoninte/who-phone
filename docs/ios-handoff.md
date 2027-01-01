# 아이폰 출시 인계

2026-12-31 기준입니다. 이 문서와 저장소만으로 다른 사람이나 코덱스가 이어받을 수 있게 적었습니다. 빌드 방법의 요약은 README의 "아이폰 빌드"에, 스토어 문안은 `store/app-store-ko.md`에 있습니다. 이 저장소는 공개되어 있으므로 계정 이메일, 팀 ID, 연락처, 키는 적지 않습니다.

## 지금 상태

| 항목 | 상태 |
| --- | --- |
| 번들 ID | `com.interest.whophone` (확정) |
| App Store Connect 앱 | Apple ID `6853355164`, SKU `whophone` |
| 심사 | 버전 1.0 (빌드 5)과 인앱 상품 5개를 2026-12-29에 제출함. 2026-12-30에 Guideline 2.1 "Information Needed"로 통과하지 못함. 실제 아이폰의 화면 녹화와 질문 여섯 개의 답을 보내야 함. 답장 초안과 찍을 순서는 `store/review-reply-1.0.md`. 아직 보내지 않음 |
| TestFlight | 1.1 (16)까지 업로드. (15)까지는 내부 그룹 "내부 테스트"에 있음, (16)은 그룹 확인 필요 |
| 다음 빌드 번호 | 17. 프리셋의 `application/version`에 들어 있음. 같은 번호는 다시 올릴 수 없음 |
| 스토어 버전 | 프리셋의 `application/short_version`은 1.1. App Store Connect에 버전 1.1은 아직 만들지 않음 |
| 인앱 결제 | 실제 아이폰에서 구입은 확인됨. 구입 항목 복원은 확인 기록이 없음 |

빌드와 커밋:

| 빌드 | 커밋 | 올린 때 (일본 시각) | 처음 들어간 것 |
| --- | --- | --- | --- |
| 1.0 (5) | `aff61c5` | 12-29 | 사건 다섯 개, 인트로, 인앱 결제 |
| 1.1 (6) | `a0ab354` | 12-29 | 버전 번호만 바꿈 |
| 1.1 (7) | `d9876b2` | 12-29 20:40 | 실제 AdMob 광고, 추적 허용 팝업. 실제 아이폰에서 확인함 |
| 1.1 (8) | `b92e763` | 12-30 06:50 | |
| 1.1 (9) | `8f7da50` | 12-30 17:40 | |
| 1.1 (10) | `0da03c0` | 12-30 20:02 | 충전 연동, 기록 카드 공유 |
| 1.1 (11) | `db793ab` | 12-30 23:02 | 첫 사건의 결말을 폰으로 겪는 장면 |
| 1.1 (12) | `db4f34e` | 12-31 07:38 | 메일과 뉴스 목록의 광고, 새로 만든 두 번째 사건 |
| 1.1 (13) | `1210b23` | 12-31 10:04 | 두 사건의 모순 수정, 스마트홈 앱, 결말 자막, 새 효과음, 작품 목록 진행도 |
| 1.1 (14) | `2f31816` | 12-31 12:34 | 세 번째 사건 「아직 방에 계세요」 |
| 1.1 (15) | `668a510` | 12-31 16:17 | 네 번째, 다섯 번째 사건, 새 시작 영상 |
| 1.1 (16) | `704817f` | 01-01 08:58 | 한국판·일본판, 설정 화면, Firebase 분석 (코덱스) |

실제 아이폰에서 아직 확인하지 않은 것:

- 목록 광고의 모양과 스크롤 (아래 "광고 플러그인"의 볼 것)
- 충전기를 꽂았을 때 게임 속 폰도 충전되는지
- 기록 카드의 공유와 "이미지 저장"
- 첫 사건의 결말 "수신인"에서 이름 칸이 키보드에 가리지 않는지
- 노크, 문, 사이렌 소리
- 앱을 켤 때 첫 그림이 나오기까지의 시간, 구입 항목 복원

## 저장소에 없는 것

공개 저장소라 일부러 넣지 않았습니다. 코드를 고치고 시험하는 데는 필요 없고, 아이폰 빌드를 올릴 때만 필요합니다.

| 필요한 것 | 어디에 있나 |
| --- | --- |
| Apple 계정 | 업로드 권한이 있는 계정을 맥의 Xcode에 로그인해 둠 (Settings > Accounts). 지금 쓰는 맥에는 되어 있음 |
| 팀 ID | developer.apple.com의 Membership에 나옴. 지금 쓰는 맥에서는 `~/dev-build/who-phone/export_presets.cfg`의 `application/app_store_team_id`에만 있음 |
| 인증서와 프로파일 | Xcode 자동 서명이 만들고 관리함. 맥의 키체인에 있음. 따로 옮길 파일은 없음 |
| App Store Connect API 키 | 쓰지 않음 |
| App Store Connect와 AdMob | 웹에서 jun이 로그인함 |
| 이전 빌드의 아카이브 | 맥의 `~/dev-build/who-phone/build/*.xcarchive`. 충돌 기록을 읽는 dSYM이 들어 있으니 지우지 않음. 이어서 개발하는 데는 필요 없음 |

맥의 프로젝트 폴더에는 저장소에 없는 게임 코드, 그림, 소리가 없습니다 (2026-12-31에 확인).

## 시작할 때 검은 화면

빌드 1은 켠 뒤 오래 검은 화면이라 멈춘 것처럼 보였습니다. 실제 로딩은 Linux와 맥에서 1초 안팎입니다.

추정 원인은 `low_processor_mode`입니다. 이 설정이 켜져 있으면 움직임이 없는 첫 화면은 3초 동안 한 번만 그려집니다. Godot 4.8의 iOS OpenGL 화면은 이전 그림을 보관하지 않아서, 화면을 건드릴 때까지 검게 남을 수 있습니다. 소스와 프레임 수로 추정한 것이고 기기에서 증명하지는 못했습니다.

빌드 3에 넣은 수정:

- `project.godot`의 `run/low_processor_mode.ios=false`. 배터리를 더 쓰지만, 실제 아이폰 결과가 나오기 전에는 되돌리지 않습니다.
- 시작 화면 그림: `assets/boot.png`, `ios/launch@2x.png`, `ios/launch@3x.png`

확인 방법: TestFlight의 새 빌드에서, 화면을 건드리지 않은 채 첫 그림이 나올 때까지 몇 초인지 잽니다. 빌드 5부터는 사건 목록 앞에 인트로가 나옵니다.

## 새 빌드 만들어 올리기

맥에서만 됩니다. TestFlight 업로드와 심사 제출은 jun이 그때 직접 말했을 때만 합니다.

### 처음 한 번 준비하기

지금 쓰는 맥은 준비가 끝나 있습니다. 저장소는 `~/dev-build/who-phone`, Godot은 `~/dev-build/tools/godot-4.8/Godot.app`입니다. `/Applications/Godot.app`은 4.7.2라 이 프로젝트에 쓰지 않습니다.

빌드 12를 만든 도구: macOS 27.2.1, Xcode 27.2 (iOS SDK 27.2), Godot 4.8.stable.official.6b1d9928d. Xcode는 26 이상이어야 합니다. 플러그인을 다시 빌드할 때만 SCons(`brew install scons`, 4.11.1로 확인)가 필요합니다.

새 맥이라면:

1. [Godot 4.8-stable](https://github.com/godotengine/godot/releases/tag/4.8-stable)에서 `Godot_v4.8-stable_macos.arm64.zip`과 `Godot_v4.8-stable_export_templates.tpz`를 받습니다.
2. 템플릿의 `ios.zip`과 `version.txt`를 `~/Library/Application Support/Godot/export_templates/4.8.stable/`에 둡니다. Godot의 Editor > Manage Export Templates에서 설치해도 됩니다.
3. Xcode에 Apple 계정을 로그인합니다.

이 맥에서는 Godot 4.8의 iOS 시뮬레이터 빌드가 링크에 실패합니다. 실제 아이폰으로 확인합니다.

### 빌드할 때마다

1. 올릴 커밋을 받고, iOS 프리셋의 `application/version`을 새 번호로 올려 커밋합니다.
2. 플레이 시험을 돌립니다 (`tools/test/all.sh`).
3. 맥에서 실행합니다. 팀 ID는 `export_presets.cfg`에 이미 있으면 적지 않아도 됩니다.

   ```bash
   TEAM_ID=팀ID tools/ios/build.sh              # 내보내기, 아카이브, 확인
   TEAM_ID=팀ID tools/ios/build.sh --release     # 한·일 출시 검증 통과 후 로컬 아카이브
   TEAM_ID=팀ID tools/ios/build.sh --validate   # 애플 검증까지
   TEAM_ID=팀ID tools/ios/build.sh --upload     # 검증하고 TestFlight에 올리기
   ```

   iOS 분석용 플리스트와 Mac 빌드 준비는 [플레이 분석 인계](analytics.md)에 있습니다.

   같은 커밋으로 만든 아카이브가 있으면 `--validate`와 `--upload`는 그것을 씁니다. 다른 커밋의 아카이브가 있으면 멈춥니다. 스크립트는 번들 ID, 버전, AdMob 앱 ID, 추적 안내 문구, SKAdNetwork 50개, 두 플러그인, 서명을 확인합니다. 업로드 설정은 `tools/ios/ExportOptions.plist`에 있습니다.

4. Google의 두 framework에 dSYM이 없다는 경고는 이전부터 나오던 것이고 업로드를 막지 않습니다. 다른 경고가 나오면 봅니다.
5. App Store Connect의 처리는 보통 20분 안에 끝납니다. TestFlight에서 새 빌드의 그룹에 "내부 테스트"가 있는지 봅니다. 빌드 11과 12는 저절로 들어갔습니다. 없으면 그 줄의 "그룹 추가"로 넣습니다.

손으로 할 때는 `build/ios-번호/who-phone.xcodeproj`를 Xcode로 열어 Product > Archive를 하고, Organizer에서 Distribute App > App Store Connect > Upload를 고릅니다. 프리셋이 `export_project_only=true`라 Godot은 Xcode 프로젝트까지만 만듭니다. `build/.gdignore`가 없으면 Godot이 이전 빌드의 아이콘까지 읽으려다 오류를 냅니다.

## 플러그인

빌드한 두 플러그인이 `ios/plugins/`에 들어 있습니다. 둘 다 MIT 라이선스이고 `LICENSE`를 함께 두었습니다. 실제 아이폰용(`ios-arm64`)만 있습니다. 그대로 쓰면 되고, `addons/admob_ios/*.patch`나 플러그인 버전, Godot 버전을 바꿨을 때만 다시 빌드합니다.

```bash
tools/ios/build_plugins.sh          # 둘 다
tools/ios/build_plugins.sh admob    # 광고만
```

소스의 주소와 커밋, 빌드 순서는 그 스크립트에 있습니다. 결과물은 `ios/plugins/`를 바꾸므로 함께 커밋합니다. 다시 빌드한 파일은 내용이 같아도 해시가 달라질 수 있습니다.

2026-12-31에 새로 받은 폴더에서 두 스크립트를 돌려 확인했습니다. `build.sh --validate`는 빌드 13에서 애플 검증까지 통과했습니다. 빌드 14는 `build.sh --validate` 뒤에 `build.sh --upload`로 올렸고, 이미 만든 아카이브를 다시 쓰는 것까지 확인했습니다. 나중에 `build_plugins.sh`에 내려받은 소스의 해시와 Google 패키지의 커밋을 확인하는 줄을 더했고, 이 줄은 맥에서 돌려 보지 않았습니다.

## 인앱 결제 플러그인

StoreKit 2를 쓰는 [godot_ios_plugin_iap](https://github.com/hrk4649/godot_ios_plugin_iap)(MIT) v0.5.0입니다. 커밋 `ce7c83759824a160afd61463c3718e8c138c46c0`의 소스를 읽고, 미리 빌드된 파일 대신 소스에서 빌드했습니다. 애플의 StoreKit 말고 다른 서버와 통신하는 코드는 없습니다.

- 프리셋의 `plugins/IOSInAppPurchase=true`로 켭니다.
- 내보낸 뒤 Xcode 프로젝트의 링크 목록에 `ios-in-app-purchase.xcframework`와 `StoreKit.framework`가 있는지 봅니다.

플러그인은 다른 스레드에서 답합니다. `CaseStore.attach()`가 답을 메인 스레드로 넘기므로, 응답을 받는 코드는 이 연결을 그대로 씁니다. 환불되면 사건이 다시 잠깁니다. `store` 플레이 경로가 가짜 응답으로 구입, 취소, 승인 대기, 환불, 복원을 확인합니다.

## 광고 플러그인

암호 화면의 AD는 Google AdMob 보상형 광고입니다. [godot-admob-plugin](https://github.com/poingstudios/godot-admob-plugin)(MIT) 커밋 `3f02e560213a1adc507d00050d03519c19825962`의 iOS 부분(`platforms/ios`, `ads`만)을 소스에서 빌드합니다. 그 플러그인의 Godot 애드온은 쓰지 않습니다. 화면 없이 Godot을 돌릴 때마다 빌드된 파일을 저절로 내려받기 때문입니다.

- `ios/plugins/admob/`에는 `addons/admob_ios/admob.gdip`과 `poing-godot-admob-ads.debug.xcframework`, `poing-godot-admob-ads.release.xcframework`를 둡니다. 저장소에 들어 있습니다.
- `addons/admob_ios/export.gd`가 내보낼 때 Google Mobile Ads 13.13.0, User Messaging Platform 3.1.0을 Swift 패키지로 더하고, `Info.plist`에 앱 ID와 SKAdNetwork 목록을 넣습니다. 플러그인을 다시 빌드할 때는 버전을 같이 맞춥니다.
- Xcode가 처음 빌드할 때 GitHub에서 두 패키지를 받습니다.
- 앱 ID와 광고 유닛 ID는 `project.godot`의 `[ads]`에 있습니다. 2026-12-29에 AdMob에 만든 iOS 앱 "수신인: 남의 폰"과 보상형 유닛 `passcode_rewarded_ios`의 실제 ID입니다. Google 테스트 ID로 바꿔 출시용으로 내보내면 경고가 나옵니다.
- 디버그 빌드는 언제나 테스트 광고를 씁니다. 실제 ID가 든 TestFlight 빌드에서는 자기 광고를 누르지 않습니다. AdMob 계정이 제한될 수 있습니다.
- 추적 허용(ATT) 팝업은 AD를 처음 누를 때, 동의 화면 다음에 나옵니다. 답하기 전에는 보상형 광고를 받지 않습니다. 플러그인에 이 기능이 없어 `addons/admob_ios/tracking.patch`로 더했습니다. 플러그인을 빌드하기 전에 `git apply`로 넣습니다. 팝업의 문구는 `export.gd`의 `TRACKING`입니다.
- 같은 패치에 실제 충전 상태를 읽는 `get_charging`과 기록 카드를 공유하는 `share_image`를 2026-12-30에 더했습니다. 빌드 10에서 맥 컴파일을 확인했습니다. 실제 아이폰에서 충전기를 꽂았을 때, 카드 공유와 "이미지 저장"을 확인합니다.
- 1~5편의 메일, 뉴스, 음악 목록은 AdMob 네이티브 광고를 사용합니다. `addons/admob_ios/native_cell.patch`의 `PoingGodotAdMobNativeCell`이 스크롤에 맞춰 광고의 위치와 잘리는 영역을 조절합니다. `tracking.patch` 다음에 적용합니다. 일본어 광고 표기까지 포함하려면 Mac에서 `tools/ios/build_plugins.sh admob`로 플러그인을 다시 빌드한 뒤 내보냅니다.
  - 앱마다 한 칸을 둡니다. 메일은 세 번째 편지 뒤에 배치하며 받은편지함이 짧으면 마지막 편지 아래에 둡니다. 뉴스는 주요 탭이나 기본 기사 목록에, 음악은 재생목록 아래에 표시합니다. 동의 상태가 허용하고 광고가 준비된 경우에만 목록에 자리를 만들며, 읽는 중에 광고가 도착하면 목록을 다시 열 때 반영합니다.
  - 세 앱이 `list_native_ios` 유닛을 공유합니다. ID는 `project.godot`의 `ios/native_unit`에 있습니다. 비어 있으면 출시용 빌드에는 목록 광고가 없고, 디버그 빌드는 Google 테스트 유닛을 씁니다.
  - 목록 광고는 추적 허용 팝업을 띄우지 않습니다. 동의 상태가 광고 요청을 허용하면 폰 잠금 해제나 앱 진입 때 메일과 뉴스 광고를 미리 받습니다. 음악 광고는 음악 앱을 열 때 요청합니다. 추적을 허용하기 전에는 iOS가 광고 식별자를 주지 않습니다.
  - 정책 때문에 지키는 것: "광고" 표시, 가려지지 않는 AdChoices(오른쪽 위 여백), 배경은 눌리지 않음, 영상 광고의 최소 크기 120pt, 게임 화면이 광고를 덮지 않음. 근거: https://support.google.com/admob/answer/6329638, https://developers.google.com/admob/ios/native/advanced
  - 2026-12-30에 `2479c9d`의 두 패치로 맥에서 release와 debug를 오류 없이 컴파일했습니다. 실제 아이폰 확인이 남아 있습니다. 볼 것: 광고 위에서 손가락을 밀어도 목록이 움직이는지, 스크롤할 때 광고가 어긋나지 않는지, 메일을 열고 닫을 때와 알림이 내려올 때 광고가 남지 않는지. 광고 화면은 Godot의 `GDTView`를 이름으로 찾아 그 안에 넣습니다. Godot 4.8의 `drivers/apple_embedded/godot_view_apple_embedded.h`에 그 클래스가 있습니다. 못 찾으면 루트 화면에 넣습니다.
- 유럽 등 동의가 필요한 지역의 선택 화면은 AdMob의 "개인정보 보호 및 메시지"에서 이 앱에 맞춰 게시해야 나옵니다. 아직 게시하지 않았습니다. 이 게임의 처리방침 주소가 먼저 있어야 합니다.

`ads`는 보상형 광고의 동의와 응답을 확인합니다. `list_ads`, `lost_ads`, `room_ads`, `dorm_ads`, `taxi_ads`는 가짜 브리지로 목록 광고의 로딩, 배치와 화면 전환을 확인합니다.

## App Store Connect에 넣은 것

`store/app-store-ko.md`의 이름, 부제, 프로모션 텍스트, 설명, 키워드, 심사 메모, 게임 하위 카테고리(퍼즐, 어드벤처)와 `store/screenshots/`의 6.9형, 6.3형 여섯 장씩을 넣고 저장했습니다. 미리보기 동영상(`store/previews/who-phone-preview.mp4`)은 한국어 페이지의 6.3형 칸에 들어 있습니다. 6.9형 칸은 확인하지 않았습니다. 영어(미국) 페이지에는 `store/app-store-en.md`의 설명과 키워드를 넣었습니다. "로그인 필요"는 꺼 두었습니다.

문안에 없지만 이미 채워져 있어 그대로 둔 것:

- 지원 URL, 마케팅 URL, 저작권: 같은 회사의 다른 서비스 값입니다. 이 게임에 맞는지 확인해야 합니다.
- 추가 카테고리: 엔터테인먼트

## 남은 일

1. 개인정보 처리방침 URL 바꾸기. 지금 들어 있는 `https://www.comino.app/privacy-p-kr`은 같은 회사의 커플 다이어리 앱용이고, 이메일, 사진, 광고 식별자를 수집한다고 적혀 있습니다. 이 게임의 "데이터가 수집되지 않음" 라벨과 맞지 않아 심사에서 거절될 수 있습니다. `store/privacy-ko.md`를 공개 페이지로 올린 뒤 그 주소로 바꿉니다.
2. 지원 URL과 마케팅 URL 확인. 지원 URL은 comino의 문의 페이지입니다. 마케팅 URL은 한국어가 `app-ads.txt`, 영어가 `ads.txt` 파일 주소라 소개 페이지가 아닙니다. 지원 문안은 `store/support-ko.md`에 있습니다.
3. 1.0 심사 답장. 실제 아이폰에서 1.0 (5)를 녹화하고 `store/review-reply-1.0.md`의 답장과 함께 App Store Connect에서 보냅니다. 보내기 전에 jun의 확인을 받습니다. 심사 대기 중에 빌드를 바꾸려면 먼저 이 버전을 심사에서 빼야 합니다.
4. 아이폰에서 시작 시간과 구입 항목 복원 확인
5. 1.0에 들어간 빌드 5에는 예전 임시 가격(₩2,200, ₩5,500)이 들어 있어, App Store 가격이 도착하기 전에 잠깐 보일 수 있습니다. 빌드 6부터는 새 가격입니다.
6. 앱이 출시되면 AdMob에서 App Store 앱과 연결해 승인을 받기. 그 전에는 광고가 제한되어 나오지 않을 수 있습니다.
7. 광고가 든 버전을 심사에 낼 때 같이 고칠 것. 1.0에는 광고 SDK가 없으므로 그 전에는 고치지 않습니다.
   - 개인정보 라벨: 대략적인 위치, 기기 ID, 제품 상호 작용, 광고 데이터, 충돌 데이터, 성능 데이터, 기타 진단 데이터. 용도는 [Google의 안내](https://developers.google.com/admob/ios/privacy/data-disclosure)와 SDK의 `PrivacyInfo.xcprivacy`를 따름. 기기 ID는 추적에도 쓴다고 표시함
   - 연령 등급 설문의 광고 항목
   - 공개한 개인정보 처리방침 (`store/privacy-ko.md`)

App Store Connect에 넣은 출시 조건:

- 앱 가격은 무료이고, 중국 본토를 뺀 174개 국가와 지역에 출시합니다. 홍콩, 마카오, 대만은 들어 있습니다.
- 연령 등급은 설문 결과 16+이고, 대한민국은 15+, 브라질은 18세입니다. 공포 주제와 성인 주제(스토킹, 실종, 불륜)는 "빈번", 술은 "드문", 나머지는 "없음"으로 답했습니다. 사건 내용이 바뀌면 설문도 다시 봅니다.
- 개인정보 라벨은 "데이터가 수집되지 않음"으로 게시했습니다. 이용 통계는 웹 빌드에서만 동작합니다. 아이폰 앱에 통계나 광고를 넣으면 라벨부터 고칩니다.
- 콘텐츠 권한은 "타사 콘텐츠를 포함하지 않음"으로 되어 있습니다.

사건 목록에서 수신인은 무료이고, 나머지 사건은 ₩5,500, 남은 네 사건 묶음은 ₩11,000으로 표시됩니다.

App Store Connect에 비소모품으로 등록한 상품입니다. 기준 가격은 대한민국이고, 다른 나라는 애플이 환산한 값입니다. 중국 본토를 뺀 174개 국가와 지역에서 살 수 있게 했고 가족 공유는 꺼 두었습니다. 한국어 이름과 설명, 심사용 스크린샷(`store/iap-review/`, 묶음은 `lost.png`)을 넣었습니다. 2026-12-29에 버전 1.0과 함께 제출했습니다.

| 상품 ID | 내용 | 가격 |
| --- | --- | --- |
| `com.interest.whophone.lost` | 콩이 나이를 물어보세요 | ₩5,500 |
| `com.interest.whophone.room` | 객실 614 | ₩5,500 |
| `com.interest.whophone.dorm` | 기숙사 518 | ₩5,500 |
| `com.interest.whophone.taxi` | 야간 택시 | ₩5,500 |
| `com.interest.whophone.pack` | 남은 사건 모두 | ₩11,000 |

게임에 나오는 가격은 App Store가 알려 준 값입니다. 답이 오기 전에는 위 표의 값을 보여 줍니다. 가격을 바꿀 때는 App Store Connect와 `scripts/case_shelf.gd`를 같이 고칩니다.

구입 확인은 TestFlight 빌드에서 합니다. TestFlight의 구입은 청구되지 않습니다. 한 사건을 사고, 앱을 지웠다 다시 깔아 구입 항목 복원을 눌러 봅니다.

심사에서 남을 수 있는 점:

- 화면의 잠금 화면, 홈 화면, 문자 화면은 실제 휴대폰과 닮았습니다. 제품명 문구는 게임과 스토어 문안에서 빼 두었습니다.
