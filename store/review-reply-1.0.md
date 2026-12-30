# 1.0 심사 답장 초안

아직 보내지 않았습니다. 녹화 영상이 준비되면 영어 부분을 App Store Connect의 "앱 심사에 회신"에 넣고, 심사 메모에도 같은 내용을 넣습니다. 6번의 저작권 문장은 jun이 사실인지 확인해야 합니다.

## 녹화할 내용 (실제 아이폰, 최신 iOS)

TestFlight에서 심사에 낸 1.0 (5)를 깔고 화면 기록을 켠 뒤 한 번에 찍습니다.

1. 홈 화면에서 앱을 켭니다.
2. 사건 목록에서 수신인의 폰을 엽니다.
3. 잠금 화면을 위로 쓸고 "긴급, 의료 정보"에서 생일을 본 뒤 0308로 잠금을 풉니다.
4. 전화가 오면 받거나 거절하고, 메시지와 사진을 몇 개 엽니다.
5. 사건 목록으로 돌아와 유료 사건을 구입하고, 그 사건이 열리는 것까지 찍습니다. TestFlight 구입은 청구되지 않습니다.
6. "구입 항목 복원"도 한 번 누릅니다.

## 답장 (영어)

Hello,

Thank you for reviewing our app. Here is the information you asked for.

1. Screen recording
The attached recording was captured on a physical iPhone. It starts with launching the app and shows the typical flow: choosing a case, unlocking the fictional phone, reading messages and photos, and buying and opening a paid case. The app has no account registration, login or account deletion, and no user-generated content.

2. Purpose and audience
This is a single-player mystery game in Korean. The player operates a fictional phone that belongs to a stranger, reads its messages, photos and notes, and decides what happened and who should get the phone back. It is entertainment for older teens and adults who enjoy detective stories and puzzles. All people, phone numbers and events are fictional.

3. How to access the main features
No login or sample files are needed.
- On the case list, open the first case, 수신인 (free). The prologue can be skipped.
- Swipe up on the lock screen and open 긴급, 의료 정보 (emergency medical information).
- The birthday is March 8, so enter 0308 to unlock the phone.
- A call arrives shortly after. Answer or decline it, then open Messages.
- Paid cases are unlocked from the case list. Restore Purchases (구입 항목 복원) is on the same screen.

4. External services
Version 1.0 uses only Apple's In-App Purchase (StoreKit). It has no other payment processor, authentication service, data provider or AI service, and no advertising or analytics SDK. Progress is saved only on the device. The game does not access real calls, messages, contacts or location.

5. Regional differences
The app works the same way in every region where it is available. The content is in Korean. Prices follow the App Store price of each region.

6. Regulated industry and third-party material
The app is not in a regulated industry. It does not include protected third-party material.

7. In-App Purchases
All products are non-consumable and unlock story cases permanently:
- 유실물 (com.interest.whophone.lost)
- 객실 614 (com.interest.whophone.room)
- 기숙사 518 (com.interest.whophone.dorm)
- 야간 택시 (com.interest.whophone.taxi)
- 남은 사건 모두, all remaining cases (com.interest.whophone.pack)

Best regards,
