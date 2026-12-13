# 심사 메모(App Review Notes) · 개인정보 답 초안 — 프랑스어유니버스 (2026-11-02, 12-13 지금 코드에 맞춰 고침)

> 4.3 대비 문단·스크린샷 순서는 `docs/STORE_PRODUCTS.md` §2.
> 한자 앱 `docs/store/review_notes.md`·`data_safety.md` 를 옮긴 것. 1.0 = Talkverse ID 로그인(선택) + 인앱 구입(평생 이용권).
> 12-13 외부 리뷰 반영: 이용권이 여는 것(L2 이상 회화·코스 2단계부터·문법과 언어감각 뒷부분)이 있고, 로그인한 사용자의 화면 열람 기록을 서버로 보낸다 — 아래 답을 그에 맞춤. Google Play 답은 `data_safety.md`.

## App Store Connect "심사 정보 → 메모"

```
[로그인] 로그인은 선택입니다. 모든 학습 기능은 로그인 없이 사용할 수 있고, 로그인은 구매 복원과 기기 간 이용권 공유에만 쓰입니다.
- 로그인 화면: 프로필(설정) → 계정 → 로그인. Apple로 로그인 + 이메일 로그인(심사·테스트용).
- 데모 계정(이메일 로그인): review@talkverse.uk / 비밀번호: <Doppler keys/prd TALKVERSE_REVIEW_ACCOUNT 에서 복사해 여기 입력>
- 계정 삭제: 프로필 → 계정 → 계정 삭제(확인 창) → 서버에서 개인정보가 삭제되고 모든 기기에서 로그아웃됩니다.
[무료/유료] 무료: 입문 회화(코스 첫 단계)와 각 단계 일부 회화, 알파벳·발음, 자주 쓰는 문장(동네 지도), 문법·언어감각 앞부분. 이용권: 입문 다음 단계의 회화와 코스 전부, 문법·언어감각 뒷부분. 잠긴 항목을 누르면 결제 시트가 열립니다.
[인앱 구입] 자동 갱신 구독 lang_fr_1m·lang_fr_3m·lang_fr_1y·all_1y, 비소모성 lang_fr_life·all_life(평생 = 서비스 운영 기간 동안). 프로필 → 계정 → 이용권 → 상품 선택, [구매 복원]. 결제 시트에 자동 갱신·해지 방법, 이용약관·개인정보처리방침 링크가 있습니다. Sandbox 계정으로 시험할 수 있고 로그인 없이도 구매·복원됩니다.

[Sign-in] Optional. Every learning feature works without an account; sign-in is only for restoring purchases across devices.
- Where: Profile → Account → Sign in (Sign in with Apple, or email sign-in for review/testing).
- Demo account (email sign-in): review@talkverse.uk / password: <paste from Doppler>
- Account deletion: Profile → Account → Delete account (confirmation) → personal data is deleted server-side and all sessions are revoked.
[Free/paid] Free: beginner dialogues (course stage 1) plus some dialogues in each stage, alphabet & pronunciation, everyday sentences (town map), first parts of Grammar and Language Sense. The pass unlocks all dialogues and course stages after the beginner stage and the later parts of Grammar and Language Sense. Tapping a locked item opens the purchase sheet.
[IAP] Auto-renewable subscriptions lang_fr_1m / lang_fr_3m / lang_fr_1y / all_1y and non-consumables lang_fr_life / all_life ("lifetime" = for as long as the service operates). Profile → Account → Pass → choose a plan, [Restore purchases]. The sheet shows auto-renewal and cancellation terms with Terms of Use and Privacy Policy links. Works with a Sandbox account; sign-in is not required to buy or restore.
```

## App Store "앱 개인정보 보호" 답
- 데이터 수집: 예. 사용자와 연결됨, 추적 아님:
  - 연락처 정보 → 이메일 주소(계정 관리) — 로그인한 사용자만
  - 연락처 정보 → 이름(로그인 제공자가 주는 범위, 선택) — 로그인한 사용자만
  - 식별자 → 사용자 ID(Talkverse 계정 ID) — 로그인한 사용자만
  - 구매 → 구매 내역(이용권 복원) — 구매한 사용자만
  - 사용 데이터 → 제품 상호작용(본 화면 ID·날짜, 하루 한 번) — **로그인한 사용자만**(앱 기능·환불 심사 대응). 로그인 전 열람은 기록하지 않고, 로그아웃·탈퇴 때 기기의 대기열을 지운다.
- 수집하지 않음: 위치·건강·금융(카드 정보는 Apple/Google 이 처리)·진단·검색 기록. 추적(ATT) 없음.
- 학습 진도·설정은 기기 안에. 말하기 연습의 음성은 시스템 음성 인식 서비스(기기에 따라 Apple·Google 서버를 거칠 수 있음)가 처리하고, 앱 서버로는 보내지 않는다.

## Google Play 데이터 보안 답
- 수집: 예 — 이메일 주소·이름(계정 관리, 선택), 사용자 ID, 구매 내역, 앱 활동(본 화면, 로그인한 사용자만). 전송 암호화 예. 자세히 `data_safety.md`. 사용자가 삭제 요청 가능: 예 — 앱 안 "계정 삭제" + https://talkverse.uk/account/delete
- 공유: 없음(결제 처리는 Google Play). 광고 없음.

## 개인정보처리방침에 추가할 절 (talkverse.uk 세션 반영 요청)
```
계정(선택)
프랑스어유니버스는 로그인 없이 쓸 수 있습니다. Talkverse 계정으로 로그인하면 다음을 처리합니다.
- 수집 항목: 이메일 주소, 이름(로그인 제공자가 전달하는 범위), 계정 ID, 로그인 시각·기기 식별 토큰.
- 목적: 로그인 유지, 구매(이용권) 복원과 기기 간 공유, 고객 문의 응대.
- 로그인한 동안 본 학습 화면의 ID·날짜(하루 한 번)를 계정에 기록합니다(이용 현황·환불 심사 대응). 로그인하지 않으면 기록하지 않습니다.
- 보관: 계정 삭제 시 즉시 삭제(구매·주문 기록은 관계 법령에 따라 회계 목적으로 사용자 ID 만 남깁니다).
- 삭제 방법: 앱 → 프로필 → 계정 → 계정 삭제. 또는 talkverse.lab@gmail.com 으로 요청.
- 처리 위탁·국외 이전: 계정 서버는 Cloudflare(미국 등 글로벌 리전)에서 운영됩니다.

결제
평생 이용권 결제는 Apple App Store 또는 Google Play 가 처리하며, 앱은 카드 정보를 받지 않습니다. 앱은 구매 영수증(거래 번호·상품 ID)만 확인해 이용권을 적용합니다.
```
