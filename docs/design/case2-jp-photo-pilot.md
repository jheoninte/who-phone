# 사건 2 일본판 사진과 문서 검수

사진은 사용자가 첨부한 Gemini 생성 JPEG에서 가져왔다. 일본판 별도 에셋은 모두 864×1152이고, `data/story/jp/lost.json`에서 기존 장면 키에 대응한다.

| 기존 장면 | 일본판 파일 | 원본 식별자 | 확인 또는 보정 |
| --- | --- | --- | --- |
| `lost_sindang` | `jp_c2_kanda.jpg` | `287ec45cd464ce37` | 상가 복도와 4층 표시 |
| `lost_dentist` | `jp_c2_dentist.jpg` | `1d45238388209c74` | 시계 문자판과 바늘을 09:58로 맞춤. (1) 파일은 동일 원본 |
| `lost_gift` | `jp_c2_gift.jpg` | `ba45870734b4a5a6` | 高円寺工房, チャイム不要 및 동봉 안내문을 판독 가능하게 보정 |
| `lost_porridge` | `jp_c2_porridge.jpg` | `ec36fd58d9bc43de` | 사은품 사진과 같은 계열의 문, 잠금장치, 타일 |
| `lost_doorlock` | `jp_c2_doorlock.jpg` | `ff666290ce4706f9` | 같은 검은 숫자 키패드와 빨간 경고등 |
| `lost_ticket` | `jp_c2_ticket.jpg` | `d886a2edd7bbd1a9` | 東京駅八重洲 → 仙台, 00:40, 17番과 벽의 검은 어댑터 |
| `lost_yaksu` | `jp_c2_platform.jpg` | `a492bad0a0538e74` | 반대편 열차. 역 이름은 사진 정보에서 확인 |
| `lost_exit` | `jp_c2_exit1.jpg` | `85d8c5af6e772fec` | 北綾瀬駅 1番出口, 셔터, 실제 운영사 로고는 제거 |
| `lost_window` | `jp_c2_office_window.jpg` | `c210d5734d99dbd1` | 역무실 밖에서 본 창문. 신원을 가릴 정도로 얼굴이 흐림 |

영수증 `life_gy_receipt.jpg`는 글자 없는 뒷면이 보이므로 공용 사진을 사용한다. 역무실 창문은 외부 인물이 보낸 `window` 사진으로 등록된다. 플레이어가 안에서 찍는 창밖 두 컷은 각각 `c2_ev_window_bowed`, `c2_ev_window_eye`로 유지한다.

일본판 검수 경로는 `tools/test/play.sh lost_jp_content`와 `tools/test/play.sh lost_jp_playthrough`다. 첫 경로는 프롤로그·문서·사진·변형 문구를 확인한다. 완주 경로는 일본판 데이터로 잠금 화면부터 밤 4단계와 아침 2단계를 거쳐 「二人目の目撃者」까지 이어진다. 전체 일본어 대화, UI와 지도의 지역화, 실제 막차와 역 현장의 동선은 이어서 검증할 항목이다.