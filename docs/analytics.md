# 수신인 플레이 분석

출시용 GA4 속성은 `susinin-68a10`입니다. 웹 스트림의 태그와 iOS 앱 `com.interest.whophone`이 이 속성을 사용합니다. 개발용 웹 측정 ID는 README에 있습니다.

[플레이어별 진행과 해금 탐색](https://analytics.google.com/analytics/web/?authuser=0&hl=ko#/analysis/a192123763p571831659/edit/Xo-Vn3wDTQqn5h4IsmdBQA)

탐색에서 유효 사용자 ID를 열면 브라우저나 앱 설치 단위로 수집한 이벤트와 매개변수를 볼 수 있습니다. 같은 사람의 다른 기기나 재설치는 별도 기록입니다. 여러 플레이어를 비교할 때는 자유 형식에서 이벤트 이름으로 필터하고 `case_id`, `edition`, `progress_stage`, `access_state`, `access_source`, `ending_type`을 사용합니다. 사건의 정렬 순서는 `addressee`, `lost`, `room`, `dorm`, `taxi`입니다.

| 이벤트 | 기록하는 내용 |
| --- | --- |
| `case_progress` | 사건별 가장 멀리 도달한 단계. 잠금, 첫 통화, 밤·아침 추리, 선택, 결말을 구분합니다. 최초 실행 시 기존 저장에서도 읽어 옵니다. |
| `case_ending_seen` | 결말을 실제로 봤을 때 결말 ID와 진엔딩 여부를 보냅니다. 기존 결말 기록은 `record_source=saved`로 구분합니다. |
| `case_access` | 작품별 `free`, `locked`, `single`, `pack` 중 현재 상태. 최초 실행과 상태 변경 시 기록합니다. |
| `case_unlocked` | 결제·복원·스토어 동기화로 잠긴 작품이 처음 열릴 때 발생합니다. 묶음으로 여러 편이 열리면 작품마다 한 건입니다. |
| 기존 사건 이벤트 | `case_open`, `deduction`, `case_complete` 등의 이벤트는 유지하며 에디션을 함께 보냅니다. |

`access_source`는 `snapshot`, `purchase`, `restore`, `store_sync`, `refund`입니다. 합계 대신 설치별 최신 `case_access` 상태를 보면 환불과 복원이 반영됩니다. 시작할 때 이전 저장의 최대 도달 단계와 현재 접근 상태는 복원할 수 있습니다. 과거에 기록하지 않은 구매 시각이나 중간 진행 이벤트를 재구성할 수는 없습니다. 앱은 문패 이름, 연락처, 암호, 문자 본문, 영수증 또는 직접 정의한 사용자 ID를 보내지 않습니다.

## Mac에서 iOS 데이터 연결

1. Firebase 콘솔에서 `수신인 iOS`의 `GoogleService-Info.plist`를 Mac의 `ios/firebase/`에 두거나 `FIREBASE_PLIST`로 경로를 지정합니다. 이 파일은 git에서 제외합니다.
2. `gem install --user-install xcodeproj -v 1.27.0`으로 Xcode 프로젝트 편집 도구를 설치하고 `tools/ios/build_plugins.sh admob`으로 Godot 브리지를 다시 빌드합니다.
3. 기존 `tools/ios/build.sh`로 기기 테스트용 빌드를 만듭니다. 플리스트가 있으면 스크립트가 Apple SDK의 `FirebaseAnalyticsCore`를 연결합니다. `--release`, `--validate`, `--upload` 경로에는 설정 파일과 브리지가 필요합니다.
4. 기기에 설치하고 Xcode 실행 인자 `-FIRDebugEnabled`로 실행한 뒤 Firebase DebugView에서 `case_access`와 `case_progress`를 확인합니다. StoreKit Sandbox에서 구매·복원 후 `case_unlocked`를 확인합니다. 정식 출시 전 개인정보 처리방침과 App Store 개인정보 답변에도 앱 내 분석 수집을 반영합니다.

`tools/test/play.sh analytics_progress`는 실제 데이터를 보내지 않고 게임에서 만들어지는 진행·해금·복원 이벤트를 검사합니다. 웹판 데이터는 새 Godot 웹 내보내기를 배포한 뒤 GA4 실시간에서 확인합니다.
