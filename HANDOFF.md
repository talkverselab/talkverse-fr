# HANDOFF — talkverse-fr (프랑스어 앱) · 2026-12-10(빌드 57)

## ▶ 지금 상태 (12-25, 12-29 world 계정으로 옮김)
- **빌드 61 끝**: https://apps.talkverse.uk/DnBeJ/1530 (안드로이드, 커밋 11854af, 로컬 M6). 담긴 것: 첫 실행 내려받기 화면을 기기 언어로, 안드로이드 구독 바꾸기, 낱말 뜻 9개·욕 4개. 서버 원고는 rev 26(지금 27). PC 백업은 PC 재개 뒤.
- **아이폰 끝**: TestFlight 빌드 **2612251756**(안드로이드 61 과 같은 앱 코드 11854af, `tools/ios_release.sh --no-backup`). 심사 제출 안 함.
- **필수 회화 1편 전화번호(사용자 결정 「끝자리를 말하지 않게」) 끝 — 서버 rev 27**: 카미유는 39·98·75 만 부르고 끝은 A 의 휴대폰에 직접 찍어 줌, 제목 「번호야, 계산이야?」. 도구 `data/newdlg/TV/fix_tv01_phone.py`, 번역 20개 언어. 되돌릴 사본 `data/review/server_backup_rev26/`(커밋 안 함). 1편은 녹음한 적이 없어 다시 녹음할 줄 없음. 빌드 61 의 앱 안 원고는 옛 대사이고 서버 것으로 바뀜.
- **다음 빌드에 들어갈 것 — 켤 때 첫 화면**: 시작 화면(`BootScreen`, 「Français」+도는 표시)을 바로 그리고 서버 원고(3초까지)·그림 목록(10초까지)·낱말 저장은 뒤에서 함께, 스토어 가격은 기다리지 않음. 시험 `test/startup_test.dart`(통합 앱 꼴, 서버가 답하지 않는 망). 기기에서 시간은 재지 않음 — 빌드 뒤 새로 설치해 확인.
- **다음 빌드에 들어갈 것 — 그림·음성 내려받기 묻기**: 「나중에」·「그만 받고 앱 열기」는 정말 멈추고 같은 판이면 켤 때 다시 묻지 않음. 이어 받기·멈추기 = 프로필 → 설정 → 「그림·음성 내려받기」. 크기는 서버 파일 표본으로 잼(처음 받을 때 폰 약 180MB, 태블릿 약 297MB). 옛 빌드가 쓰는 문구 7개는 `tools/i18n/extract_ui.py` KEEP 으로 서버 묶음에 남김 — 지우지 말 것. 시험 `test/sync_consent_test.dart`, 번역은 서버 rev 28. 늦게 온 원고가 열린 목록에 바로 보이는 고침(67c46b0)도 함께.
- **다음 빌드에 들어갈 것 — 낱말 그림**: 그림 없는 낱말 11개(le·un·à·et·me·en·lui·dans·son·moi·au)에 순위가 같은 음식 그림이 붙던 것 고침. 낱말이 정확히 맞을 때만 보임(`test/word_art_test.dart`).
- **다음 빌드에 들어갈 것 — 욕설 낱말 빼기(사용자 결정 12-26, uk 전달)**: 정한 20개를 카드·목록·퀴즈에서 모두 뺌(`kHiddenWords`). foutu·connerie·saloperie·déconner 4개는 새로 뺐고, 나머지는 목록의 흐린 「제외 — 비속어」 칸을 없앰(12-03 결정을 대신함). 전부터 숨기던 cul·couille·pédé·emmerder·chiant·gueule 도 목록에서 사라짐. 앱 소개 구간표의 개수도 맞춤. 문구 「제외 — 비속어」는 옛 빌드용으로 KEEP 에 남김.
- **다음 빌드에 들어갈 것 — 자료를 새로 넣어도 학습 기록 남김(사용자 결정 12-26 「모두 고치기」, uk 전달)**: `version.json` db 번호가 바뀌면 문장 카드 기록(`user_progress`)과 말하기 점수(`speak_best_<턴 id>`)를 (레벨·편·턴 번호)로 새 턴에 되붙임, 지우기~되붙이기는 한 트랜잭션(`seed_loader.dart`, 시험 `test/seed_progress_test.dart`). 다른 기록은 낱말·원형·편 id 에 묶여 있어 그대로 맞음. db 번호는 안 올림(4). 고치기 전 빌드에서 이미 지워진 기록은 되살릴 수 없음.
- **다음 빌드에 들어갈 것 — 낱말표 고침(사용자 결정 12-26, uk 전달)**: 뜻 10개(souvenir·asseoir·dépêcher·travers·vol(영어만)·sergent·lunette·major·chouette·condamné), 두 번 들어 있던 oeil/œil 을 252위 œil 하나로(회화 레마와 옛 기록의 `oeil` 은 `kRenamedWords` 가 이어 줌 — 지우지 말 것), 거친 말 6개 더 뺌(pisser·crétin·abruti·débile·taré·imbécile, `kHiddenWords`). 바뀐 뜻 9개 번역은 `content_chunks/28.json`, 20개 언어 서버에 올림. 힌트용 목록 `READY/hints_run/renamed/fr.tsv`. monsieur 읽기는 안 채움(낱말표 읽기 칸은 2,500개 모두 비었고 앱이 안 씀).
- **다음 빌드에 들어갈 것 — 글자가 같은 뜻 가르기(12-26, uk 전달)**: 번역을 한국어 뜻 글자로 찾기 때문에 다른 말의 번역이 나오던 낱말 27개의 뜻을 갈라 적음(이 (치아)·새 (날짐승)·큰 배 (타는) 등), 번역은 `content_chunks/29.json` 20개 언어 서버에 올림(옛 열쇠는 남김). 회사·단계·실패·직원·여자는 화면 문구 번역 대신 낱말용 번역을 씀. 회화 낱말 칩·낱말 창도 `UiLang.trWord` 를 씀. 새 낱말 뜻을 적을 때 한 글자 뜻은 괄호로 가를 것.
- **낱말 뜻 20개 언어 확인 끝(사용자 결정 12-26, uk 전달)**: 비어 있던 424개 번역(`content_chunks/30.json`, 「DNA」는 그대로), 낱말표 전체 2,266개 뜻을 언어마다 Opus 5.6 으로 확인해 틀린 번역 463곳 고침 — 서버에 올려 깔린 앱에도 적용. 한국어 뜻이 같은 낱말 133개(dire·parler 등)는 「뜻@낱말」 열쇠로 낱말마다 번역(`31.json` → 묶음 c 칸, `UiLang.trWord(뜻, 낱말)`) — 이것은 **다음 빌드부터**. 고친 뒤 다시 한 번 전체를 확인하지는 않음, 원어민 검수 없음.
- **회화 낱말 칩과 뜻 점검(사용자 결정 12-26, uk 전달)**: 칩 9,218개를 Opus 5.6 으로 문장마다 확인해 기본형 751곳 고침(attends→attendre 등, 회색이던 475개가 단어장에 이어짐) — 서버에 올려 깔린 앱에도 적용. 낱말 75개는 흔한 다른 뜻을 더함(personne 사람 · 아무도 (~않다), servir, taire 포함, `content_chunks/32.json`) — 단어장 파일이라 **다음 빌드부터**. 칩에는 첫 뜻만 보이고 나머지는 눌러야 보인다. `tools/add_lemmas.py` 는 이제 문장에 맞는 기존 칩을 덮어쓰지 않는다. `pack_content.py` 는 화면 문구 번역이 낱말 뜻에 끼어들면 멈춘다.
- **다음 빌드에 들어갈 것 — 다른 화면 언어에서 한국어로 남던 글(단어 점검 2 추가 항목)**: 메모(💡·✎)·회화 제목·업적·말하기 결과를 이어 붙이기 전에 옮김(12개 파일), 낱말을 누른 창의 뜻 힌트도 옮긴 메모에서 뽑음. 청크 검색은 화면에 보이는 번역된 뜻에서도 찾음. 시험 `test/shown_language_test.dart`. 새 단어 목록·메모가 달린 줄은 틀린 것 없음, 번역 한 칸 밀림 없음.
- **다음 빌드에 들어갈 것 — 낱말 뜻 2개(12-26, uk 전달, 사용자 결정)**: crever 는 「펑크 나다」를 앞에, ficher 는 「상관 안 하다 · 놀리다 (se ficher de)」로. 번역은 `content_chunks/33.json` 20개 언어 서버에 올림.
- **다음 빌드에 들어갈 것 — 낱말 6개(12-26, uk `WORDFIX4`, 사용자 결정 「틀린 것은 모두 고치기, 욕설·성 낱말만 빼기」)**: maîtresse 「여자 선생님 · 여주인」, violer 「(법을) 어기다」, buter 「발이 걸리다 · 부딪히다」, date 「날짜 · 데이트 (입말, un date)」(회화 2편이 데이트로 씀), péter·dégueulasse 는 카드에서 뺌(학습범위 밖 752→750어). 번역 `content_chunks/34.json` 20개 언어 서버에 올림. 회화 `r2_work_d1` 의 「C'est pour une date ?」 는 데이트 뜻이면 「un date」 가 맞음 — 녹음이 있어 안 고침(다시 녹음할 때 함께).
- **12-29 녹음 재생 고침(다음 빌드부터, 기기 확인 안 함)**: 녹음 하나를 끝까지 들으면 앱을 다시 켤 때까지 다음 줄부터 모두 기기 음성으로 나던 오류를 고침(`dialogue_audio.dart` 끝난 `_wait` 를 또 끝내던 것, 시험 `recording_replay_test.dart`). 문장 카드·문장 말하기·청크 검색·학습 탭 회화의 듣기도 녹음 먼저(`speakRow`).
- **12-29 유료 문장 구멍 확인(uk)**: 없음 — 앱 DB 의 11편은 앱·서버 커리큘럼에서 모두 무료, 문법은 1스텝뿐(무료 2), 첫 화면 카드는 이미 잠금을 봄. 이 화면들은 잠금을 직접 보지 않으므로 유료 편·셋째 문법 스텝을 넣으면 `access_test.dart` 가 걸린다 — 그때 화면에 잠금을 넣을 것.
- 알려진 것: `L1.json` r1_travel_d1 7번 줄은 옛 대사(지금 원고는 「Ce train va à Lille…」) — 학습 탭·문장 카드에만 옛 줄이 보인다.
- **다음 빌드에 들어갈 것 — 단어 퀴즈 보기(사용자 결정 12-27 「고치기」)**: 정답과 뜻이 하나라도 겹치는 낱말은 틀린 보기로 내지 않음(`wrongGlosses`·`glossSenses`, `word_quiz_screen.dart`). 화면에 보이는 언어의 뜻으로 견주고 괄호 안 설명은 빼고 견줌. 시험 `test/word_quiz_test.dart`.
- **uk 공지 12-27 확인(12-29)**: `extract_ui.py` 는 이제 전에 뽑은 문구를 저절로 남김(깔린 빌드 61 에서 빠진 것은 바뀐 옛 회화 제목 하나뿐이었음). 녹음 목록 m·f 는 이미 학습자 성별로 찾음, pubspec assets 에 빠진 회화 폴더 없음.
- **회화 장면 그림 34편 136컷 서버에 있음(12-26, uk 검수 통과분)**: 원본 `~/talkverse/READY/klein_conv_fr_20261225/`, 다시 그린 컷 `…_20261226_redo/`(있으면 이것을 씀). 새 편은 `tools/scene_upload.py --new-only --src=<폴더> <편…>`, 컷만 바꿀 때는 그 컷만 든 폴더로 `--new-only` 없이. 이상하던 11컷은 모두 새 그림으로 바꿈. 작은 흠이 있던 `r3_work_d1` 2 · `r4_work_b1` 2 도 바꿈. 이번 묶음은 모두 올림(12-26, 기다리는 그림 없음).
- **다음 빌드에 들어갈 것 — 그림 넘기는 자리**: 두 줄에 한 컷 → 대사를 컷 수로 고르게 나눔(vi 와 같은 규칙, `ArtService.cutNo`, 시험 `test/scene_cut_test.dart`). 지금 깔린 앱은 9줄이 넘는 편에서 그림이 대사보다 앞서감. 전에 올린 9줄 넘는 편 137개는 넷째 그림을 대사와 견줘 봄 — 모두 대화 끝 장면이라 두 줄에 한 컷으로 남길 편 없음.
- 폰에서 확인 안 한 것: 첫 실행 화면, 실제 스토어 결제로 월→연 바꾸기.
- 기다리는 것: 새 그림(`~/talkverse/READY/fr_culture_art_request_20261225.md`)이 오면 대사와 대조, 녹음 43줄(`~/talkverse/READY/rerecord/fr.tsv`)은 PC 재개 뒤.

## 문화 점검 고치기(12-25, 사용자가 고르는 창으로 정함) — 서버 rev 26
- 목록 `~/talkverse/READY/culture/fr.md`(상 7·중 24·하 47). **글 상·중은 모두 고침**: 회화 15편(욕설·술·잠자리 권유로 읽히는 말·유대 역사 농담·아이 안전 등, 도구 `data/newdlg/culture_fix.py`)과 번역 20개 언어(`content_chunks/27.json`, Opus 5.6) 서버에 올림. 하 등급은 안 고침.
- **빌드 61 에 실림**: 낱말 뜻 9개(`lemmas_fr.csv`), 카드에서 뺀 욕 4개(`kHiddenWords`), 안드로이드 구독 바꾸기(ba748ba).
- **다시 녹음할 43줄** `~/talkverse/READY/rerecord/fr.tsv` — 그때까지 바뀐 줄은 기기 TTS(글이 다르면 옛 녹음을 안 씀). PC 녹음은 사용자가 말할 때. l3_life_01·l3_love_03 은 글이 그대로라 남성 녹음이 계속 나옴.
- **그림**: 요청서 `~/talkverse/READY/fr_culture_art_request_20261225.md`(데이트 4편 여성 학습자판 16장 `<편>_f` — 올리기만 하면 앱이 씀, 다시 그릴 장면 4편). 낱말 그림 3장은 uk 가 fr 목록에서 가림.
- 회화에 술·욕설을 다시 쓰지 말 것.

## 조연 이름표(12-25, 사용자 지시 uk 전달) — 서버 rev 25 올림 끝
- 역할로만 적힌 조연 73명(70편)에 프랑스의 흔한 이름을 지음: 표와 도구 `data/newdlg/side_names.py`. 대사·뜻은 그대로, 이름표(`speakers`)와 목소리 칸(`cast`, 이미 녹음한 계획에서 옮김)만 바뀜.
- **조연 이름은 여성 = e 로 끝남, 남성 = e 로 안 끝남**: 앱 `_guessGender` 가 그렇게 목소리 성별을 고른다. 새 조연도 이 규칙으로.
- 옛 묶음 `assets/data/dialogues/L1.json` 의 이름 3개도 고침(서버로 안 가고 다음 빌드에 실림).
- 되돌릴 사본 = rev 23, `data/review/server_backup_rev23/`(커밋 안 함) 또는 커밋 4d103ac 의 원고. `script_publish.py` 는 이제 6개씩 함께 올린다(목록은 마지막).
- **목소리·그림 성별이 어긋난 편 4개(전부터 있던 것, 안 고침)**: l3_life_01 치과 의사·l3_love_03 신부 증인 = 대사·그림 여성인데 녹음 남성 → 조연 턴 다시 녹음. l1_hobby_05 춤 선생님 = 그림 여성·녹음 남성, l2_travel_04 안내인 = 그림 남성·녹음 여성 → 한쪽을 다시(이름은 남녀 모두 쓰는 Alix·Dominique). 그림이 없는 18편은 대사로만 확인.
- **서버 권한(사용자 12-25)**: 읽기·쓰기는 이 세션이 바로, 지우기만 uk 승인.

## 필수 회화 Fable 판 10편 서버 올림(12-25, 사용자 승인 uk 전달) — rev 23, 빌드 없음
- 서버·앱 원고 `assets/data/dialogues/R1/*/tv_01~10.json` = Fable 판(옛 Opus 판 tv_01~05 를 바꾸고 tv_06~10 을 더함, tv_03 은 life → friends). 서버에서 다시 받아 sha 대조함. 아래 12-21 절의 「서버는 옛 판」은 옛 이야기.
- 20개 언어 번역(Opus 5.6): 뜻풀이 묶음 26(`data/i18n/content_tr/<코드>/26.json`), 제목은 화면 묶음(`data/i18n/tr`). 편별 원본 `data/newdlg/TV/i18n/`.
- 뜻풀이 번역 묶음 20개도 올림(`python3 tools/i18n/pack_content.py --upload` — `script_publish.py` 와 따로 도는 명령). 서버에서 다시 받아 20개 모두 같음을 확인. 앱은 ETag 가 바뀌면 다시 받아 다음 화면부터 쓴다.
- 되돌리기: rev 22 원고·index 사본 `data/newdlg/TV/server_backup_rev22/`(뜻풀이 묶음 12MB 는 같은 폴더 `i18n_content/`, 커밋 안 함).

## 필수 회화 10편 Fable 판 초안(12-21, uk 전달·사용자 지시) — 커밋만, 서버·빌드·번역·음성·그림 없음
- `data/newdlg/TV/tv_01~10.json` = **Fable 하위 에이전트가 쓴 초안 10편**(`draft: true`, `topic_reason`). 01~05(숫자·시간·요일·돈·큰 숫자)는 Opus 판을 버리고 새로 씀, 06~10 은 새 편(명사의 성 · tu/vous · avoir 로 말하는 나이·상태 · passé composé 의 avoir/être · imparfait 대 passé composé). 제미나이 검수 1회씩 반영(답 `gemini_review_20261221.txt`·`gemini_review_tv01_05_20261221.txt`), `tools/check_dialogues.py` 오류 0.
- **앱·서버(rev 22)의 tv_01~05 는 아직 옛 Opus 판**(`assets/data/dialogues/R1/*/tv_0N.json`). 사용자가 서버 올림을 말하면: 초안 10편을 assets 로 옮기고(`draft` 빼기) `test/essential_test.dart` 의 편 수(5)·`build_tv.py`(옛 판 도구, 지워도 됨)를 맞춘 뒤 `script_publish.py --publish`.
- 아티팩트 「프랑스어 필수 회화」 https://claude.ai/artifact/APJubxU8oNzHQoEdvCpUC1 (slug 4bffa57c-2694-4586-a53a-1e99130c41f2) — 만드는 도구 `data/newdlg/TV/build_artifact.py <out.html>`, 원고를 고치면 같은 주소로 다시 올린다.
- 남은 확인: 전화번호 06 39 98 75 80(허구용 대역이라는 것은 제미나이 답뿐, 공식 문서 확인 안 함) · A 가 일부러 틀리는 줄(06-3·7, 08-2·6·8·12, 09-3·7, 10-11)의 음성 처리 · 09-8 monter/descendre + 목적어는 avoir 를 note 에 넣을지 · 05-15 `Désolée`(중개인 여성). 메모 `notes_20261221.md`·`notes_tv01_05_20261221.md`.
- 그림 요청서 `~/talkverse/READY/fr_tv_scene_request_20261214.md` 는 옛 판 기준 — 새 원고로 다시 써야 함(첫 줄에 표시).
- 12-21 회화 장면 그림 계획 178편 `~/talkverse/grammar-anim/anim/conv_new/plans_1221/fr.json`(skip 0) — 그림이 `READY/grok_conv_fr_20261221/` 에 차면 uk 가 대사 대조 검수를 부탁함.
- 12-21 규칙: 하위 에이전트는 전부 Fable, 빌드는 사용자가 「빌드」라고 할 때만.

## 토크버스 필수 회화(12-14, uk 전달·사용자 지시) — 빌드 없음
- 앱 코드: 편 파일의 `series` 를 읽어 회화 화면 맨 위 줄 「⭐ 토크버스 필수 회화」에 「★ 필수 n」 카드로(`lib/services/dialogue_service.dart` `series`·`essential`·`essentials`, `lib/screens/dialogue_screen.dart` `_EssentialRow`). 편 id 를 코드에 박지 않음 — 서버 원고에서 series 를 넣고 빼면 빌드 없이 올라오고 내려감(`test/essential_test.dart`). 필수 편은 무료(`Access.dialogueFree`), 주제 줄·코스에서는 빠짐.
- 원고 5편 `assets/data/dialogues/R1/*/tv_01~05.json`(도구 `data/newdlg/TV/build_tv.py`) — 숫자(전화번호 두 자리씩)·시간(moins le quart)·요일(미용실)·돈(바게트 1,20 €)·큰 숫자(파리 9㎡ 월세). 제미나이 검수 1회 반영(답 `data/newdlg/TV/gemini_review_20261214.txt`). 서버 원고 rev 22 에 올라가 있음.
- **Opus 가 쓴 판** — uk 12-14 지시로 Fable 하위 에이전트가 다시 써야 함. Fable 한도 12-19 13:00 뒤 다시 쓰고(검수 → 서버 원고만, 빌드 없음) 그림 요청서 `~/talkverse/READY/fr_tv_scene_request_20261214.md` 를 고친다(지금은 「그림에 넘기지 않음」 표시).
- **빌드 61 은 하지 않음** — 12-14 12:20 「빌드는 사용자가 말할 때 한 번에」. 시뮬레이터 컷도 그때.
- **번역 남음**: 5편 제목·장면·뜻(뜻풀이 묶음 26 원본만 만듦 `data/i18n/content_chunks/26.json`), 뱃지 두 문구만 vi(b8ba227d)·ko 묶음 것을 그대로 씀.

## 지도 이름표 번역(12-13 오후, uk) — 빌드 60
- 빌드 60 https://apps.talkverse.uk/DnBeJ/1407(로컬 M6, PC 백업), 서버 원고 rev 21. 장소 이름·묶음 제목 29개가 뜻풀이 묶음 25 에만 있고 화면 번역 묶음(`tr()`)에 없어 다른 화면 언어에서 한국어로 보이던 것 — 추출기가 `map_places.json`·`fr_l0_bundles.json` 도 읽게(hi a00368d) 하고 번역을 `data/i18n/tr/*.json` 으로 옮김. 테스트가 모든 언어 묶음에 이름표가 있는지 본다. 영어 화면 지도 확인함.

## 외부 앱 리뷰 수정 + L0 동네 지도(12-13, uk 전달·사용자 지시) — 빌드 59
- **빌드 59**(81b6027, https://apps.talkverse.uk/DnBeJ/1386, PC 백업) — **로컬 M6 빌드**(빌드 자물쇠 `~/talkverse/READY/.build_lock`). 커밋은 `[skip ci]`. Gradle 9.3.1·AGP 9.1.1·Kotlin 2.4.0 으로 올리고 CI `release.yml` 의 Flutter 를 3.50.1 로 바꿨지만 **CI 로는 아직 한 번도 안 돌려 봄** — 다음 push 때 Release APK 가 되는지 확인(안 되면 로컬 빌드 + 이 줄 고치기). 다음 빌드 번호는 60 이상(CI run 번호가 59 를 넘었는지 확인).
- 서버 원고 rev 20, 뜻풀이 묶음 01~25(25 = L0 묶음 제목·장소 이름).
- 고친 것(high·mid): 구매·복원 예외/20초 제한·기한 지난 구독은 복원됨 아님·영수증 400만 버림 / 결제창 X·쉬운 혜택 줄+무료 줄·해지 「설정」·환불 문구 스토어 정책 / 이용 기록 로그인 때만·로그아웃·탈퇴 때 비움(공용 usage_log) / 로그인·탈퇴 시간 제한·탈퇴 창 구독 안내 / 원고 대기 4초·준비 단계 실패 무시·그림 목록 10초·본문 60초·받기 전 동의·실패 수 / 백그라운드에서 소리·마이크·영상 멈춤 / 듀오 좌우 여백 / 말하기 권한 안내·설정 열기·재시도 / APK 설치 권한·업데이트 코드 뺌·릴리스 키만 / iOS 권한 문구 21개 언어 / 홈 안쪽 코드(L0·S1~S10·感·절벽 단어) 뺌 / 꾸밈 파일 `fr_decor.dart`·국기색 띠 / 스토어 초안(`docs/store/review_notes.md`·새 `data_safety.md`).
- **L0 지도**: `lib/widgets/l0_map.dart`, 그림 `assets/images/map/l0_town.jpg`(서버 fr, 초록 십자판), 장소 `assets/data/map_places.json`(ko 자리 그대로, 편의점 → 동네 가게), 묶음 `assets/data/sentences/fr_l0_bundles.json`(19묶음, 문장 차례 그대로). 옛 `l0_days_v1` → `l0_bundles_v1` 자동 이전.
- **해당 없음**: 복원 오류 처리(이미 있었음, 시간 제한만 더함) · 종합 이용권 저장 칸 덮어쓰기(fr 은 합쳐 씀) · 연속 학습 칩(실제 기록) · 발음 설명 번역(350줄 모두 번역 묶음에 있음) · 뒤로 가기(말하기 화면은 닫힐 때 마이크 끔) · 가격 없는 상품(이미 못 고름) · 로그인 버튼(준비된 것만 보임).
- **남김**: 구독 기한을 기기에서 「거래일+기간+3일」로 계산(서버 확인 필요) · 안드로이드 구독 바꿀 때 기존 구매 넘기기 · 「이메일로 로그인」 노출(심사 데모 계정용, ko 도 유지) · PrivacyInfo.xcprivacy(ko·vi 도 없음) · 접는 기기 경첩 실기기 확인.

## 영어 화면 네 곳 확인(12-10 저녁, uk — 사용자 지시로 토큰 아끼려 찍지 않고 끝냄)
- **빌드 58**(095afae, https://apps.talkverse.uk/DnBeJ/1331, PC 백업은 미룸(PC 옮기는 중), 서버 원고 rev 19): 언어감각 묶음·회차 제목·💡 설명·「다른 곳」 메모를 tr() 로 넘김, 영상 아래 「The video is in Korean」(한국어 화면 밖에서만), 글자 카드의 한글 독음·한국어 비교·모음 그림 한국어 점은 한국어 화면에서만(표 기본 = IPA), 영어 「1 episode」·「every month」. 새 문구 2줄 20개 언어.
- **못 한 것(다시 열면)**: `integration_test/en_check_test.dart`(컷마다 남은 한글을 HANGUL: 로 찍음)로 언어감각·동사 활용·커리큘럼·알파벳 네 곳을 실제로 찍어 확인 → READY/shots/fr/en_check/ + en_check.jpg. 어근·접사 사전은 fr 에 없음. 프로+OPI 상품 없음. 「나」 ja 私·zh-Hant 我 맞음.

## 지금 상태(12-10 낮)
- **최종 빌드: Android 58**(위) · 57(c583227, https://apps.talkverse.uk/DnBeJ/1248, PC 백업, BUILD_DONE). 56 = 심사 점검(로그인 동의·약관 링크, 이용권 10초, 내려받기 화면, 타일 끊김, 역할 이름), 57 = 구간·이름·홈 코스. iOS 단독 빌드는 하지 않는다.
- **서버 원고 rev 18**, 뜻풀이 묶음 20개 언어(묶음 01~24). 커리큘럼은 앱 안 `assets/curriculum_fr.json` rev 5(서버 `talkverse.uk/api/curriculum/fr` 는 rev 3 그대로 — 앱 것이 커서 앱 것을 쓴다. 서버 쪽을 바꾸려면 사용자 「커리큘럼 바꿔」).
- **사용자 결정 12-10(fr 창)**: 새 회화 140편을 심사에 보인다 · 구간·이름·홈 코스 진행. 구간 L0 1~39 · L1 ~198 · L2 ~718 · L3 ~932 · L4 ~1,238(원형 상위 2,500 = 100%, L0 60% · L1 나머지 55% · L2~L4 나머지 60·70·80%), 1,239~2,000위 「학습범위 밖」(`lib/core/cliff.dart`, 내부 키 R1~R6). 회화 단계 L1~L4(옛 R0 = L1 짧은 회화, 옛 R5 = L4 심화 회화). 홈 코스 L1 62 · L2 71 · L3 51 · L4 21편.
- **무료**: 1단계(옛 R0·R1 22편) + 새 회화 L1 절반(20)·L2·L3 다섯 편(`Access.newDialogueFree`). 화면 목록 `tool/usage_catalog.json` 231개(무료 72) — uk 가 올림.
- **번역**: 뜻풀이·화면 문구 20/20, 빈 것 없음(한글 독음·개발 문구만 빈 값). 원어민 검수 없음.
- 커밋 안 된 파일은 빌드 도구 것뿐 + `assets/data/grammar/verbs_core.json`(이 세션 것 아님).

## 다시 열면 할 일
1. 진행률 아티팩트(`tools/progress_fr.py`)를 새 구간·코스로 다시 올리기.
2. 뜻풀이 빈칸 채우기 순서·「💡 -…」 앞 기호(12-09 06:20)는 fr 에 {name} 틀 30개뿐이라 대조만 남음.
3. 테스트가 알파벳(10)·잠긴 편(22)에서 탭을 못 찾는 때가 있다. 찍기는 `scratchpad` 의 한 스크립트(기다리기 → 찍기 → 끄기 → done, 25분) 방식으로.
4. 다시 열기: `~/logs/rc/start_fr_lab.sh`.

## 2026-12-08 uk 화면 리뷰 1·2차 반영 · 뜻풀이 20/20 · 빌드 54

- **끝난 것**: 뜻풀이 번역 20개 언어 6,057문장 전부 서버에(`pack_content.py --upload`, 검사 `check_content.py` 가 「낱말 = 뜻」 짝 수도 봄) · 서버 원고 rev 16 · uk 화면 리뷰 1차 8건·2차 7건 반영 · **Android 빌드 54**(a8b681d, https://apps.talkverse.uk/DnBeJ/1063, PC 백업, `~/talkverse/BUILD_DONE.tsv`). iOS 단독 빌드는 하지 않는다(uk 규칙).
- **학습 탭·문장 카드**: 옛 초안 5편을 빼고 검수·녹음된 옛 L1 회화 11편(88턴)으로 바꿈 — `tools/build_l1_practice.py` → `assets/data/dialogues/L1.json`, 옛 초안은 `data/dialogues_old/L1_draft.json`, `assets/data/version.json` db 4(턴을 다시 넣고 문장 진도를 비움).
- **낱말 뜻 번역**: 한국어가 화면 문구와 같은 낱말 뜻은 서버 묶음의 `c` 에 따로 넣고 `UiLang.trWord` 가 먼저 쓴다(je = 「Me」 가 아니라 「I」).
- **동사 활용 메뉴 숨김**: 프랑스어 동사 자료가 비어 있다(`main_screen.dart` `soon: true`). `assets/data/grammar/verbs_core.json` 은 이 세션 것이 아니라 커밋하지 않는다.
- **화면 찍기**: `~/talkverse/READY/shots/fr/`(29컷·sheet_1~3·README, 저장소 밖). 차례는 `~/talkverse/READY/shots/wait_turn.sh fr` → 끝나면 `… fr done`. 찍기 `python3 tools/pane_shots.py <UDID> <폴더> integration_test/review_shots_test.dart`. **테스트가 알파벳(10)·이용권(21)·잠긴 편(22) 단계에서 탭을 못 찾는 때가 있다**(원인 확인 전, 앱 문제는 아닌 것으로 보임) — 10·21 컷은 2차 것 그대로.
- **12-08 밤 빌드 55**(2c35bc8, https://apps.talkverse.uk/DnBeJ/1149): uk 화면 통과 뒤 공지 세 건 반영 — 절벽 단어 뜻 1,239~2,000위가 번역 원본에서 빠져 있던 것(뽑는 도구가 1,238위까지만 뽑음 → 2,000위로)과 한국어 뜻이 같은 낱말 48개를 갈라 적은 것(`assets/data/vocab/lemmas_fr.csv`)을 묶음 22·23(708줄)으로 20개 언어에 옮겨 서버에 올림. 이용권 「every 1 months」, 새 설치 홈 제목(뜻풀이 받으면 `UiLang.contentRev` → 탭 다시 그림), 홈 「DÉBUTANT 1」·프로필 「Jour 1」·「alpha」 뺌. **기기에서 눌러 보지 않음.** 낱말표의 한국어 뜻을 바꾸면 새 뜻을 묶음에 더해 옮겨야 한다(`chunk_content.py` 는 다시 돌리지 말고 새 번호 묶음을 손으로 만든다).
- **남은 것**: 사용자 결정 대기(새 회화 140편을 심사에 보일지, 구간 끝값·L0~L4 이름·홈 코스) · M6 디스크 여유 18GB(기준 30GB, fr 쪽은 더 지울 것 없음).

## 2026-12-03 베트남어 일주일 체크리스트 대조(`~/talkverse/vi/docs/WEEK_CHECKLIST_20261203.md`)

- **넣은 것(이 커밋)**: L0 문장을 서버 원고로 받음(`L0Data.load` → `ScriptSync`, `L0Data.clear`) · 새 원고가 오면 언어감각·L0 캐시 비움(`lib/embed.dart`) · 언어감각 세션 번호를 원고 차례로(`sensePos`) · 언어감각 영상을 서버 정해진 자리 `video/fr/sense_L<n>.mp4` 에서 찾고 주소에 파일 지문(`ServerLessonVideo`, 프랑스어 영상은 서버에 아직 없음) · 문장 말하기 「건너뛰기」 · 문법 1 예문 이름 Alex · 올리기 도구 대상에 L0 문장.
- **서버 원고 rev 8 올림**(12-03, 사용자가 권한을 열어 줌): L0 문장 새로, `grammar/lesson1.json` 바뀜. 68개 파일.
- **사용자 결정(fr 창 12-03)**: ① 구간 끝값·단계 이름(L0~L4)·무료 범위는 **새 섀도잉 회화를 앱에 넣을 때 한 번에** ② **L2 는 60편으로**(30편 더 씀) ③ L0 는 **12문장 상황 묶음 + 동네 지도 핀까지**(새 단어 → 문법 한 장 → 문장 → 플래시카드 → 말하기, vi `docs/L0_COURSE.md`) ④ 시험 메뉴는 **지금 안 넣음** ⑤ 달성률·배지는 **베트남어 방식으로**(연속 일수 포함) ⑥ 회화 앞 「새 단어」·「문법 한 장」 **둘 다, 문법 자료는 fr 가 씀** ⑦ 「글자와 발음」은 **글자 띠 방식으로 다시 만듦**(입 단면 그림은 문법 세션 자료 중 조건 없는 세트) ⑧ 프로젝트 CLAUDE.md **삭제**.
- **추가 결정(fr 창 12-03)**: 턴 수 기준 L1 8 · L2 12 · L3 16(반드시 지킬 필요 없음) · 원어민(Gemini) 검수 **안 돌림** · 비속어는 숨기지 말고 **「이유로 제외」 표시**. **아직 답 없는 것**: 회화 주제 묶음(지금 8개 코드에 박힘 — 세션 권장은 새 회화의 8묶음을 서버 원고 표로), 부록(키보드 연습).
- **12-03 오후 추가**: L2 밑글 60편으로(밑글 140편, 구간 커버률 L1 99 · L2 98 · L3 99%) · **L0A·L0B → L0**(uk 전달: 진행률 페이지·앱 화면 표기·소개 문구·테스트, 내부 구간 R1·R2 와 기록 키는 그대로) · 달성률 탭을 베트남어 방식으로(`lib/services/achievements.dart`·`achievement_screen.dart`, 옛 진행 화면 삭제) · 비속어 「제외 — 비속어」 표시. **기기에서 눌러 보지 않음.** 회화 앞 「새 단어」·「누적 단어 포함」은 작업 에이전트가 사용 한도(12-08 09:00 초기화)로 끊겨 **시작 못 함**.
- **빌드 안 함**: M6 디스크 여유 8~12GB(기준 30GB). 여유가 생기면 안드로이드·iOS 함께.
- **무료 범위(uk 12-03 「L0 전부·L1 절반·L2~L4 다섯 편」)**: fr 은 옛 회화가 R0~R5 로 놓여 있어 지금은 못 바꿈 — 사용자 fr 창 결정대로 새 섀도잉 회화를 앱에 넣을 때 구간 끝값·무료 범위·`usage_catalog` 를 함께 바꾼다.
- **화면 언어 고르기(uk 12-03, vi d0b2495 방식) — 화면 문구 끝**: 코드 865d8ca(`lib/core/ui_lang.dart`·`tr_text.dart`·`screens/ui_lang_select_screen.dart`, `tr()`/`trf()` 가 UiLang 을 거침, 처음 켤 때 고르고 프로필에서 바꿈, 21개 = 한국어 + 20개(fr 빼고 vi), 옛 `app_lang` 설정은 넘겨받음). 번역 20개 언어 `data/i18n/tr/<코드>.json`(원본 `ui_src.json` s 917·t 16, 언어마다 773~796개 번역, 나머지는 한글 독음·개발 기록이라 빈 값) → 묶음 `assets/data/i18n/` → **서버 원고 rev 9**. vi 앱과 같은 문구 262개는 `data/i18n/seed_<코드>.json` 에서 가져옴. 새 문구가 생기면: `python3 tools/i18n/extract_ui.py` → 빠진 키만 번역(에이전트 동시 2개·haiku 우선, uk 규칙) → `pack_ui.py` → `script_publish.py --publish` → `script_rev.json` 커밋. **기기에서 눌러 보지 않음**(빌드 없음). 남은 것: ① 한글 독음(꾸아·빠를레)을 한국어가 아닐 때 숨길지 — uk 가 사용자에게 올림, 답 전까지 비워 둔 그대로 ② 차례 ② 학습 자료 뜻풀이 번역(vi a7b98dc·45b7779, 지침 TRANSLATE_CONTENT_BRIEF.md), 영어부터 — 시작 안 함 ③ 영어 「외→한」 이 「FR → EN」 으로 옮겨져 뜻풀이가 한국어인 동안 어긋남.
- **언어감각 예문 음성(uk 12-03 「3090 비면 MOSS」) — 준비 끝, uk 「fr 지금 시작」 대기(차례 5번: en → ar → ja → it 뒤)**: 126문장 × 남·여 = 252조각. `python3 tools/tts/sense_ep.py` 가 `data/tts/episodes|plan/sense_L01~10.json` 을 만듦. 돌리기 `TTS_TRIES=2 ~/venvs/th/bin/python tools/tts/run_all.py ~/tts_work/fr/sense 5 sense_`(한 번에 한 세션, 턴 없이 뒤에서 계속 돌리지 않기, 미달은 가장 나은 판) → 끝나면 uk 에 「GPU 끝 — 줄 수·시간·미달 n」. 앱은 `DialogueAudio.sentenceLine` 이 편 `sense_…` 줄도 문장 글자로 찾고 없으면 기기 음성.
- **12-03 저녁 사용자(vi 창, vi 전달) 「20개 언어로 바꾸는 빌드랑 DB 파일 … 메뉴는 Fable, 내용은 Sonnet 으로 나중에」**: ① 빌드 — **못 함**(M6 디스크 여유 16GB, 기준 30GB). ② 번역 DB — 화면 문구 묶음은 서버 rev 9(위). 뜻풀이는 **번역하지 않고 도구까지만**: `python3 tools/i18n/extract_content.py` → `data/i18n/content_src/`(L0 문장 219 · 문법·언어감각 262 · 절벽 단어 뜻 1,143 · 회화 1,608 등 3,246문장 약 5.5만 자) → 번역 원고 `data/i18n/content_tr/<코드>/*.json` → `python3 tools/i18n/pack_content.py [--upload]`(서버 `script/fr/i18n_content/<코드>.json`, 앱은 고른 언어 것만 받음). 지침 `data/i18n/TRANSLATE_CONTENT_BRIEF.md`. ③ **메뉴 번역 모델**: fr 화면 문구 20개 언어는 이 지시 전에 Sonnet·Haiku 로 끝냄 — Fable 로 다시 하려면 Fable 한도(12-08 09:00 초기화) 뒤. 사용자에게 물을 것. ④ 한글 독음: 화면 언어가 한국어가 아니면 숨김(`KoReadingPrefs.available`, vi 방식).
- **⏸ 12-04 「토큰 없음, 지금 에이전트만 마무리하고 중지」(사용자 uk 창, uk 전달) — 여기서 멈춤. 다시 시작은 사용자가 말할 때.**
  - 끝난 것: 공용 메뉴 번역표 20개 언어 반영(`MENU_DONE.tsv`, e7d8f36) · 서버 원고 **rev 12**(새 회화 140편 올림, 6fc28d3) · 뜻풀이 **영어·일본어 6,057문장 전부** + **번체 01~11 묶음(3,300)** — `data/i18n/content_tr/<코드>/NN.json`.
  - 남은 것: ① 번체 12~21, 그 밖 17개 언어(es pt de it nl th id ms fil my km lo hi uz kk mn vi) — Sonnet, 언어마다 두 갈래(01~11 / 12~21), 동시에 2개까지. 지침 `data/i18n/TRANSLATE_CONTENT_BRIEF.md`, 검사 `python3 tools/i18n/check_content.py <코드>`. **`chunk_content.py` 는 다시 돌리지 말 것**(번호가 바뀜). ② `python3 tools/i18n/pack_content.py --upload`(아직 안 올림 — 영어·일본어도) ③ 고친 메뉴 묶음 20개를 서버에(`script_publish.py --publish` → rev 13, `script_rev.json` 커밋) ④ 빌드(Android·iOS) → Zealot → `~/talkverse/TR_DONE.tsv` 한 줄 + uk 알림. 빌드 전 `~/talkverse/_shared/menu/README.md` 「고친 기록」 다시 확인.
  - 작은 것: 번체 뜻풀이는 전각 문장부호, 화면 문구 `tr/zh-Hant.json` 은 반각 섞임 — 12~21 은 01~11 에 맞춰 전각. 옛 회화에 어색한 프랑스어 줄(녹음 있어 안 고침): r4_study_d1 「Flustered total」 · r4_friends_d1 「Hugo m'en parlait d'un gros camion」 · r4_work_d1 「vous me les apportez cinquante」 · r5_culture_d1 「Filez ou partez」 · r2_study_d1 「photos qui sont de vacances」. 비속어 낱말 뜻풀이에는 속어 표시가 붙음(12세 수위 확인 거리).
- **세션 닫음(12-03 밤, 허브 지시) — 다음 할 일**: ① ~~서버 원고 rev 12 확인~~(12-04 올림 확인) ** — 닫을 때 `python3 tools/script_publish.py --publish`(새 회화 140편 + 화면 언어 묶음 20개)가 아직 돌고 있었음. `curl -s https://auth.talkverse.uk/art/script/fr/index.json` 의 rev 가 11 이면 다시 돌리고 `assets/data/script_rev.json` 커밋(index 는 맨 끝에 올라가므로 중간에 끊겨도 서버는 rev 11 그대로라 안전). ② 사용자에게 물을 것: 구간 끝값·L0~L4 이름 바꾸기, 홈 단계별 코스에 새 회화 넣기. ③ 메뉴 다시 옮기기 남은 7개 언어(km·lo·hi·uz·kk·mn·vi) — 사용자가 다시 시키면. ④ 기기 확인: 새 회화 기기 음성 · 화면 언어 고르기 · 달성률 탭(Android 47 · iOS 2612032012).
- **12-03 밤 「회화만 쓰고 마무리」(사용자 uk 창, NOTICES e30fdbf3) — 끝**: 새 회화 **140편을 앱·서버에 넣음**(`tools/shadow_to_app.py` 가 확정본 → `assets/data/dialogues/R1~R3/<주제>/l<n>_<주제>_<번호>.json`, 그 뒤 `add_lemmas.py`·`morph_tag.py`; 작업 기록 칸은 안 넣음). 앱 회화 205편(옛 65 + 새 140), 새 주제 만남·쇼핑·취미(pubspec 에 폴더 9개 추가 — 빠뜨리면 그 주제 편이 안 읽힘). 무료: 새 회화는 `Access.newDialogueFree`(L1 주제마다 1·2번 + 네 주제 3번 = 20편, L2·L3 다섯 주제의 1번). 음성 없음 → 기기 TTS, 나중에 한 번에 만들 줄 `~/talkverse/train/moss_pending/fr.tsv`(새 회화 2,619 + 언어감각 252조각). **빌드: Android 47**(CI `Release APK` 가 다시 됨 — release 의 APK 를 받아 서명 확인 뒤 `~/bin/zealot-upload`, https://apps.talkverse.uk/DnBeJ/947, PC 백업) · **iOS 2612032012**(TestFlight, `LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 bash tools/ios_release.sh` — 로캘 없으면 pod install 이 죽음). `~/talkverse/CONV_DONE.tsv`·`BUILD_DONE.tsv` 에 한 줄씩. **안 바꾼 것(사용자에게 물을 것)**: 구간 끝값(kWordCliffs)·L0~L4 이름·홈 단계별 코스(curriculum_fr.json 은 옛 65편만)·서버 쪽 이용 기록 목록(uk)의 새 편 등록. 화면 문구는 13개 언어가 Fable 판, 7개는 옛 판으로 묶어 올림.
- **⏸ 12-03 밤 사용자(uk 창) 「지금 하던 작업 다 멈추고」 — 여기서 멈춤, 다음 지시 대기(uk 에 보고 안 함)**. 멈춘 자리: 사용자 「메뉴전부다시」(화면 문구를 전부 Fable 로 다시 옮김, NOTICES e4801da1) **13/20 끝** — en·ja·zh-Hant·es·pt·de·it·nl·th·id·ms·fil·my 의 `data/i18n/tr/<코드>.json` 이 Fable 판(검사 통과, 커밋됨). **남은 7개 = km·lo·hi·uz·kk·mn·vi** 는 아직 옛 판(haiku·Sonnet)이고 km·lo 는 돌던 것을 중간에 끊음(출력 파일은 안 건드림, 임시 `scratchpad/re_km`·`re_lo` 는 버려도 됨). **묶음(`tools/i18n/pack_ui.py`)·서버 올리기는 안 함** → 앱 묶음 `assets/data/i18n/` 과 서버 원고 rev 11 은 20개 모두 옛 판 그대로. 이어 할 때: 지침 `data/i18n/TRANSLATE_BRIEF.md` 끝 절 + 뜻 풀이 `data/i18n/ui_hints.json`(「끔」=Off, 「한국어」=뜻 줄 이름표 Meaning 등 57개)로 남은 7개를 두 개씩 → 「한국어」「끔」 값 확인 → pack_ui → script_publish --publish → script_rev 커밋 → uk 에 「메뉴 다시 옮김 — n문구 × 20」. vi 에서 가져오던 `seed_*.json` 은 지움.
- **12-03 밤 사용자(uk 창) 「젬마를 돌리지 말고 우리걸로 그냥 써」 · 「클로드로만 쓴건 표시」**: 새 회화 **밑글 확정 140/140**(`data/review/shadow/final/<LV>/` — 134편은 밑글 그대로에 한 번 읽어 11줄 고침 `src: draft_edit`, 6편은 앞서 바꿔쓰기 모델을 거침). 젬마 차례는 더 기다리지 않음(`tools/shadow_para.py`·`para_raw/` 는 남겨 둠). 읽기 지침 `data/review/shadow/CONFIRM.md`. 확정본 커버률 L1 158/159 · L2 511/520 · L3 211/214. **앱·서버·음성에는 아직 안 넣음.** 글쓴이 표시 `written_by`(c·cg·x·?): 새 회화 c 134 · cg 6, 앱 회화 65편 x, 언어감각 x, L0 문장 c, 문법 스텝·문법 시험 ?(기록 없음). 목록 `~/talkverse/train/written_by/fr.tsv`(저장소 밖). 서버 원고 rev 10.
- **남은 구현(큰 것부터)**: L0 다시 묶기·지도 · 달성률 탭·배지 · 회화 앞 새 단어·문법 한 장 · 누적 단어 포함 버튼 · 글자와 발음 · 홈 정규과정 차례 · 주제 묶음 표를 서버 원고로 · 절벽 단어 자료를 서버 원고로.

## 2026-12-03 대화 프롬프트를 섀도잉 기준으로 새로 씀(전자책 세션 전달 사용자 지시)

- 옛 프롬프트 셋(`tools/prompts/dialogue_fr.md` 옛 내용 · `tools/prompts/grok_rewrite_fr.md` · `docs/GROK_WRITE_fr.md`)을 지우고 `tools/prompts/dialogue_fr.md` 하나로 처음부터 새로 씀. 한 편 = 두 사람 미니 장면, 긴 턴·짧은 턴 섞기, 핵심 표현(한국어 뜻 + 쉬운 프랑스어 뜻풀이), 턴별 의역, 받아쓰기 문장, 훈련 다섯 단계(듣기 → 읽기 → 보면서 → 안 보고 → 녹음). 편별 지시문 틀이 끝에 있음.
- **세션이 정한 것(사용자 확인 전)**: 레벨별 크기(L1 8~10턴·60~90낱말, L2 10~13턴·100~140, L3 12~16턴·150~200), 묶음 여덟 가지, 편 수·낱말 목표·공통 원칙은 그대로 둠. uk 는 공통 틀을 정하지 않음(사용자 지시가 uk 에 없었음).
- **아직 안 한 것**: 편 지시문 110개(L1 40 · L2 30 · L3 40) 채우기, 새 JSON 꼴(`keys`·`dictee`·`level`·`part`) 검사기와 앱 로더·다섯 단계 화면, Grok 도구(`tools/grok_write_run.sh`·`grok_apply.py`·`grok_brief.py`)는 지운 옛 규칙 파일과 줄 형식에 맞춰져 있어 Grok 재개 때 새 프롬프트에 맞게 고쳐야 함. Grok 은 여전히 멈춤(Claude 초안까지만).
- 기준으로 삼은 자료는 저장소 밖에서 구성·방식만 참고했고 본문은 어디에도 옮기지 않음.

## 2026-12-02 L0 「자주 쓰는 문장」 — 앱에 넣음(사용자 「L0는 리뷰없이 바로 게시, 음성도 바로 반영」, uk 공지)
- 화면 `lib/screens/l0_course_screen.dart`(홈 메뉴 「정규과정」 맨 위, 무료): 하루 20문장 × 11일, 2일차부터 맨 위 누적 복습(뜻 보고 말하기 → 뒤집기 → 아는 문장만 체크), 달성률·칭찬만. 기록 키 `l0_known_v1`·`l0_days_v1`·`l0_last_v1`·`l0_streak_v1`·`l0_best_v1`.
- **12-02 저녁 학습자 이름 Alex·Stella(전 언어, uk 공지)**: L0 f209·f210(출신 문장 2개) → 「Je m'appelle Alex.」·「Moi, c'est Stella.」(id 그대로). 이름을 안 정한 학습자의 `{name}` = Alex(남)/Stella(여)(`LearnerPrefs.defaultName`), 이름 입력 예시·회화 작성 규칙(dialogue_fr.md·GROK_WRITE_fr.md)도 같게. 옛 회화 대사는 그대로.
- 자료 `assets/data/sentences/fr_l0_sentences.json`(219문장, id `f001`~ — 기록·음성 키라 바꾸지 말고 더할 때는 뒤에 붙임) · 원고 `data/review/l0/fr_l0_draft.txt`(프랑스어|독음|뜻). L0 낱말 59개(대사 전체 기준 1~59위) 모두 나옴.
- 세션이 한 번 훑어 고친 것 4곳(독음 3·뜻 1). 원어민·Gemini·Grok 검수는 없음. 실기기 화면은 안 봄(테스트 4개).
- 음성: 서버 음성 목록에서 편 id 가 `l0_` 로 시작하는 줄을 문장 글자로 찾아 있으면 녹음, 없으면 기기 TTS(`DialogueAudio.sentenceLine`·`speakSentence`). **녹음 12-03 끝**(uk 「지금 시작」 09:53~10:45): 편 `l0_day01`~`l0_day11`(하루 20), 키 `audio/fr/l0_dayNN/<턴>_<m|f>.mp4`, 438조각 중 430줄 올림. 재생성 2회(`TTS_TRIES=2`) 뒤에도 군말이 붙은 8줄은 빼서 기기 음성으로 읽힘(목록 `~/tts_work/fr/l0/wav/qa.json` 의 ok=false·extra=true), 군말 없는 미달 2줄은 가장 나은 판. 다시 돌리기 `python3 tools/tts/l0_ep.py` → `TTS_TRIES=2 ~/venvs/th/bin/python tools/tts/run_all.py ~/tts_work/fr/l0 6 l0_`(`done.txt` 를 지워야 다시 함). 앱에서 실제 재생은 아직 확인 못 함.
- 그림: 그리지 않음(사용자가 fr 창에서 직접 말할 때까지).
- 열람 기록 `l0/day<일차>` free 11개 → `tool/usage_catalog.json` 91개(free 42·pro 49).

## 2026-12-02 「프랑스어 절벽구간과 진행률」 — 베트남어 페이지와 같은 형식(사용자 「베트남어와 똑같은 형식으로」, uk 공지)
- **절벽구간 확정(사용자 fr 창 12-02 밤 「확정」)**: L0A 30 · L0B 39 · L1 198 · L2 718 · L3 932 · L4 1,238위(원형 상위 2,500 중 감탄사 10개 뺀 2,492 · 나머지의 60·70·80%), 1,239위부터 학습범위 제외. 페이지에서 「확정 전」 지움. 옛 회화 65편 분류(vi 기준): L1 0 · L2 5 · L3 0 · L4 60. 만나는 낱말/목표 L0 39/37 · L1 51/149 · L2 36/486 · L3 1/201. **앱의 구간·단원·기록 키는 아직 그대로**(lib/core/cliff.dart 44·61·146·491 — uk 공지 뒤에 바꿈). 다음: 새 회화 L1 40·L2 30·L3 40편(Grok 재개 대기).
- **12-02 밤 L4 다시 산정(uk 공지 — 「L3 끝 + 1,200」은 베트남어 전용)**: 임시 안을 「원형 상위 2,500 · 나머지의 60·70·80%」(it·es·pt·ru 조건)로 바꿈 → **30 · 39 · 198 · 718 · 932 · 1,238**. 감탄사 10개(oh·ah·hein·ben·eh·hé·euh·chut·aïe·hélas) 모집단에서 뺌 → 모집단 2,492(빈도표 끝). 사용자가 앞서 본 「1,917위 · 93%」는 +1,200 방식 값이라 폐기. **fr 창에서 사용자 확정 대기**, 페이지에 「L4 다시 산정 중」.
- **주소가 바뀜(12-02 저녁, 계정 변경으로 옛 주소를 못 고침)**: https://claude.ai/artifact/5mhZ1wNYfbPX7tLoQZCk2m (slug 26a24586-3e0f-4023-8217-f337af23a68a). 옛 주소 XK9UWvT5K1evKZMrsLyFRD 는 다른 계정 것이라 「옮김」 한 줄도 못 넣음. 「새 회화 리뷰 진행」 구역 추가(새 회화 0편 → 리뷰 페이지 없음, 리뷰 페이지가 생기면 `tools/progress_fr.py` 의 `REVIEW`·`NEW` 를 채움).
- 옛 줄: 만드는 법: `~/.venvs/fr/bin/python tools/cliff_fr.py x.json && python3 tools/progress_fr.py x.json out.html` → 같은 주소로 올림(틀·스타일 `data/cliff/page_style.html` = vi 사본의 스타일). 옛 틀 page_tpl.html(단추로 바꿔 보는 판)은 지움.
- 차례: 레벨의 뜻과 회화 목표 → 레벨별 낱말 목표 → 구간 표 + 「고를 안」 표 + 구간별 특징 → 그래프 3개 → 낱말 목록(제외·학습범위 밖).
- **구간 확정 전** — 임시로 「상위 2,500개 = 100% · vi 끊는 법」(30·39·200·362·717·1,917)으로 채움. 확정되면 `tools/progress_fr.py` 의 `PICK` 만 바꿔 다시 냄.
- 임시 값: 옛 회화 65편 분류 L1 0 · L2 4 · L3 5 · L4 56(90% 규칙만 — 확정 뒤 vi 기준으로 다시). 만나는 낱말/목표 L0 39/37 · L1 49/151 · L2 13/151 · L3 22/332. 제외 15개(비속어 14 + musique 음향 자막).
- 그래프 가로축은 빈도표 끝 2,500위까지(vi 는 3,000).

## 2026-12-01 절벽구간 분석 아티팩트(uk 공지 — 분석만, 앱 구간·단원·기록 키는 안 바꿈)
- 아티팩트 https://claude.ai/artifact/XK9UWvT5K1evKZMrsLyFRD (lab 계정). 다시 만들기: `~/.venvs/fr/bin/python tools/cliff_fr.py out.json` → `data/cliff/page_tpl.html` 의 `__DATA__` 자리에 넣어 같은 주소로 올림.
- 빈도표 `data/cliff/fr_lemma_freq.csv`(레마 2,502개·등장 횟수·뜻). **원본 집계 폴더는 11-29 에 지워져** 예전 작업 기록에서 상위 2,900개 횟수를 되살렸다 — 2,900위 뒤는 없음. 44개 낱말은 앞 낱말 횟수로 채움.
- 결과(대사 전체 = 100%, 베트남어와 같은 분모): 끝 순위 **L0A 43 · L0B 59 · L1 619**, L2·L3·L4 는 표 밖(L2 끝 = 누적 92.8%, 표는 2,502위 89.4% — 최소 4,585위 뒤). 앱 단어표 2,000위를 100%로 놓으면 29·38·186·635·812·1,061.
- 회화 65편(666줄): 아는 낱말 L0A 53.3 → L0B 57.9 → L1 81.7%, 통째로 읽히는 줄 2.1 → 4.5 → 30.2%. L1 까지로 90% 넘는 편은 8편뿐.
- **12-02 여섯 안을 나란히**(uk 공지 — 모집단 대사 전체·상위 2,000·2,500 × 끊는 법 60·70·80% / vi 30·60%+1,200개): 대사 전체 43·59·619(vi 법이면 L2 1,554까지) · 2,000개 29·38·186·635·812·1,061 / vi 법 29·38·186·329·635·1,835 · 2,500개 30·39·200·717·931·1,237 / vi 법 30·39·200·362·717·1,917. 기울기 그래프 추가. 구간이 정해지면 다음은 옛 회화 분류 → 진행률 아티팩트(vi b815229·ecbe478 참고). 새 회화 Grok 작성·앱 화면은 대기.
- **12-02 아티팩트는 언어마다 한 개**(uk 공지): 이 주소를 「프랑스어 절벽구간과 진행률」로 계속 쓴다. 구간이 사용자 확정되면 같은 페이지 앞쪽에 ① 레벨의 뜻과 회화 목표 ② 레벨별 낱말 목표(95%)를 더한다 — 회화별(편마다) 커버율 부분은 넣지 않는다(사용자 12-02, 넣었던 「회화 배치」는 뺌)(본보기 `~/talkverse/vi/tools/review/progress_vi.py`). 진행률 아티팩트를 따로 만들지 않는다.
- **사용자 결정 필요**: 분모(대사 전체 / 앱 단어표)와, 대사 전체로 갈 경우 2,900위 뒤 횟수를 다시 셀지(원본 자막 묶음 필요).

## 2026-12-01 화면 이름 L0A·L0B·L1·L2·L3 · VI_STANDARD 맞춤(uk 전달)
- §1 절벽 구간 = `cliffLabel`(lib/core/cliff.dart), 내부 키 R1~R5 그대로. 회화 R1~R4 → L1~L4, **R0 「짧은 회화」·R5 「심화 회화」는 세션 임시 이름**(L5 없음, 옮길 단계는 사용자 결정 대기). 커리큘럼 「1단계~5단계」는 서버 제목이라 그대로.
- §2 언어감각 S1~S10(`senseLabel`, 내부 id `L<n>` 그대로) · §3 무료 S5(앱 커리큘럼 JSON rev 4 > 서버 rev 3, 단계 목록은 서버와 같음).
- §4 열람 기록: `lib/usage_log.dart`(공용 복사)·`lib/services/usage.dart`·「내 정보」 열람률·결제 화면 한 줄·`tool/usage_catalog.json` 80개(free 31·pro 49, 다시 내기 `python3 tools/usage_catalog_fr.py`). 올리기는 uk.
- §5 음성: 11-29 65편 끝(uk 실행, 미달은 가장 나은 판). §6 맞춤 회화: 해당 없음(`kCustomScriptLive=false`).
- 남은 것: 회화가 구간 누적 낱말로 몇 % 읽히는지는 안 잼(턴 `lemmas` 는 내용어만이라 관사·전치사가 빠져 비교가 안 됨). `data/tts/audio_fr.json` 은 커밋 전.

## 2026-11-28 세션 닫음(uk 전달: 베트남어·일본어만 남기고 언어 세션 닫기) — 다시 열면 `~/talkverse/CHANGES.md` 먼저
- **하던 일**: 회화 65편 음성 — 24/65 올림, 41편 남음. 실행기 꺼짐(자동 재시작·예약 없음), PC 3090 비움. 셋째 묶음 12편은 PC `D:\tts_test\job\out\fr\` 에 클립만 있고 검사·업로드 전. 재개 방법은 아래 11-24 절(사용자 재개 지시 + uk 「fr 지금 시작」 + PC 5분 유휴 확인 뒤에만).
- **11-25 끝낸 일**: 「데이팅앱」→「언어교류앱」(사용자 지시, 12세 등급) — `r2_love_c1` scene·where·goal 3곳, 서버 원고 rev 7(715bcc7). 데이팅앱을 가리키는 프랑스어 대사는 0줄.
- **멈춘 지시(풀리는 것은 사용자가 말할 때)**: Grok 작업 전부 중지(11-26), 단어 목록·단어 그림 중지(베트남어만, 11-25), 65편 밖 회화 그림 중지(fr 은 해당 편 없음). 돌던 Grok·그림·빌드 작업 없음.
- **커밋 안 한 변경(의도적으로 둠)**: `assets/data/grammar/verbs_core.json`(이 세션 것 아님 — 커밋 금지), `data/tts/audio_fr.json`(pack 이 고친 음성 색인 — 65편 끝난 뒤 함께 정리), `.gitignore`·`analysis_options.yaml`·android/ios/macos/linux/windows 플랫폼 파일들(예전부터 있던 변경, 내용 확인 전 커밋 금지), 추적 안 함: `data/review/grok/write/batch*.sh·.out·run.log·scene.log`·`grok/in/`(Grok 작업 기록), `ios/Podfile*`·swiftpm, `.wrangler/`·`__pycache__`(지울 후보).
- **다음 할 일(음성 끝난 뒤, 3090 불필요)**: ① 1·2묶음 qa 다시 돌려 나아진 편만 재업로드 ② 아직 불합격인 클립 목록(지금 275개 중 13개) → 사용자 결정 ③ pt 의 pack.py TRIM(-45dB) 고침이 uk 로 확정되면 적용 뒤 재포장.
- **11-29 임시 파일 정리(uk 전달)**: 지움 android/.gradle·ios/Pods·.wrangler/·tools/__pycache__·tools/tts/__pycache__·세션 scratchpad → 약 13MB(build/·.dart_tool/ 는 이미 없었음). 남김(애매·지울 후보): `~/tts_work/fr` 의 ref·wav·job·run.log 약 35MB(옛 4편 음성 작업, 완성본은 R2), `data/review/grok/write/*.log·batch*`(Grok 작업 기록). `~/tts_work/fr/run65` 는 원본 유지.
- **사용자에게 물을 것**: 불합격 클립을 다시 만들지, 녹음을 빼고 TTS 로 둘지 · `kCustomScriptLive` 를 켤지 · 문법 스텝 2~15 내용을 만들지.

## 2026-11-22 결과 — 회화 65편 전부 Grok 대사 · 서버 원고 rev 4 · 장면 컷 10장
- 회화 **65편**(게시 33편 다시 씀 + 새 32편), 검사 오류 0, 턴 잠금 경고 0, 작업 표시 0줄. 형식 손댄 것: 독음 낱자 1곳(r4_friends_d1 턴12 리고ㄹ→리골). 검사기: 독음 `:;` 허용, 레벨 0 한 낱말 대답 허용.
- 언어감각 10급 대화 100줄 Grok(빠른), footnotes·참고 그대로. 서버 원고 **rev 4**(a6f03e6 rev 3 → ebe06ac rev 4).
- 장면 컷 **10장** R2 `scene/fr/` + D1 `art_scenes`(r0_friends_a1·a2·r0_life_a1 각 3컷, r0_love_a1 1컷). 원본 jpg `~/talkverse/fr-art/scene/fr/`(저장소 밖).
- PC 크롬 9250 끔(11-22 크롬 규칙), 작업 `Grok-Chrome-fr-9250` 은 남겨 둠(다음에 켤 때).
- **음성 자리(uk 배정)**: 11-29 00:01, 튀르키예어 「GPU 끝」 뒤. 670턴 × 남·여 ≈ 1,340조각, 예상 2.5~3시간. 06:30 뒤 새 묶음 금지·06:55 까지 비움, PC `vox_jobs.json`·`moss_jobs.json` 은 시작할 때만 올리고 남의 것 안 건드림, 끝나면 uk 에 「GPU 끝」. **3090 순서(사용자 11-22): 짐프리 → 문법 → 음성** — 겹치면 음성이 밀림, 시작 직전 3090 에 8GB 넘게 쓰이면 시작 안 함. 통합 빌드는 11 다음 빌드부터 a554b1e 반영.
- **11-22 19시 사용자(uk 경유)**: ① 「pc 작업은 잠시멈춤」 — 풀렸다는 전달 전엔 PC 작업(11-29 음성 포함) 시작 안 함. ② 「전체 심사」 — 통합 앱 심사(11-23)에 fr 포함, 작업 폴더를 늘 빌드되는 상태로. 빈 메뉴·자리표시는 uk 판단(지우지 말고 데이터 있을 때만 보이게)대로 숨김 002d70a — 데이터가 생기면 `soon` 빼기·`_showComingSoon` 켜기·영상 주소 넣기. 음성 끝나면 「GPU 끝」을 uk·페르시아어앱에 같이.
- **녹음 우선·없으면 TTS(11-22)**: ja `DialogueAudio` 를 옮김 — `lib/services/dialogue_audio.dart`(`speakTurn`, 원고와 안 맞는 옛 녹음은 TTS), `ContentSync.audioIndex`(`/art/fr/audio/manifest`, 실패해도 그림 받기 그대로). 회화 재생 `episode_play_pane.dart`·`dialogue_screen.dart`. 음성 올릴 때 매니페스트 `text` 칸에 그 판(남·여) 대사를 넣어야 맞음 판정이 된다.
- **진행 페이지(11-22)**: 상태가 바뀌면 `~/bin/tv-progress fr <stop|wait|user|run|done> "멈춘 것" "이유" "필요한 것" ["보고"]` (https://talkverse.uk/talkverse/review/release/). 지금 wait. 3090 순서 「한자 → 짐프리 → 문법 → 음성」, 음성은 낮에도 — uk 가 「지금 시작」을 보내면 시작, 앞 순서가 달라면 묶음 경계에서 비움.
- 남은 것: Grok 독음이 fr 표기 기준(된소리 ㄲㄸㅃㅆ·r=ㄹ)과 군데군데 다름 — 손대지 않았음. 새 편 음성(시간창 없음 — 3090 이 비면). 새 빌드는 하지 않음(원고는 서버로 감, pubspec 폴더는 다음 빌드에 반영). `missing_lemmas.csv` 220개 갱신됨.

## 2026-11-24 회화 65편 음성 — 멈춤 24/65(사용자 「음성작업 하던거 하고 멈춰줘」 23:4x, 재개는 사용자가 다시 하라고 한 뒤 uk 「fr 지금 시작」으로만)
- 이어받기: `cd ~/talkverse/fr && (nohup ~/venvs/th/bin/python tools/tts/run_all.py ~/tts_work/fr/run65 12 >> ~/tts_work/fr/run65/run.log 2>&1 & echo $! > ~/tts_work/fr/run65/pid)` — 시작 전 PC job.log·moss_jobs.json 5분 멈춤·'TTS job 2060' Ready·3090·메모리 확인. 끝난 편은 done.txt(24), PC 에 있는 조각은 건너뜀. 자동 재시작·예약 없음.
- 상태: 1·2묶음 24편 올림(매니페스트 374줄). 셋째 묶음 12편은 조각만 PC `out/fr` 에 있음(검사·올리기 전). 남은 41편.
- **끝난 뒤 할 일(3090 불필요)**: ① 1·2묶음은 마지막(3회째) 재생성본을 검사 없이 올렸음 — `qa.py <wav> <편>` 다시 돌려 나아진 편만 `pack.py --upload`(진행기는 a39cf4b 부터 고쳐짐) ② 그래도 미달인 조각 목록을 사용자에게(지금 13/275, 「Euh…」로 시작하는 것이 많음 — 다시 만들지·녹음을 빼 TTS 로 둘지는 사용자 결정) ③ pack.py TRIM(-45dB)이 작은 말을 자를 수 있음 — pt 고침 결과를 uk 가 알려 주면 맞추고 다시 묶기. 조각 원본 지우지 말 것.
- 고친 것: 받기(scp) 실패 3회 재시도 7d70d82 · 참고 음성 다 있으면 건너뜀 60da3c5. PC 모델 읽기가 메모리 부족 때 15~30분(실행마다).
- 끝나면 「GPU 끝」은 uk 에만(ru 신호는 uk 가). 옛 시험 4편 조각은 PC `out/fr_old_20261124`.

## 2026-11-22 Grok 대사 작성 진행(uk 전달 「1. 프랑스어 허락」·「막힌거 각자 판단대로 일단 완료」)
- PC 크롬: 사용자 허락(이 창에서 확인)으로 작업 스케줄러 **`Grok-Chrome-fr-9250`** 등록(다른 언어와 같은 꼴, 사용자 john, Interactive) → 쿠키 `grok_cookie_sync.py 9231 9250`(49개), 「빠른」 확인. **크롬 규칙(11-22)**: 끝나면 직접 끈다.
- 도구: `docs/GROK_WRITE_fr.md`(규칙, 방 첫 메시지에만 첨부) · `tools/grok_brief.py`(대사 비운 뼈대) · `tools/grok_write_run.sh`(방당 10편, 「빠른」, 3분 상한) · `tools/grok_apply.py`(답 → 앱 JSON, 형식만: 칸 수·감정 확인, 작업 표시 지움, 낱말 칩) · 언어감각 `docs/GROK_SENSE_fr.md`·`tools/grok_sense.py`·`grok_sense_run.sh` · 장면 컷 `tools/grok_scene.py`(→ `~/talkverse/fr-art/scene/fr/`)·`tools/scene_upload.py`(R2 `scene/fr/`·D1 `art_scenes`). 답·뼈대·로그 `data/review/grok/write/`.
- **세션이 고른 것(사용자 결정 대기였던 항목)**: ① 게시된 Claude 대사 33편 → Grok 으로 다시 씀(pl 답 「그록을 무조건 거치도록」, 편 id·턴 번호 그대로) ② 언어감각 10급 대화 → Grok 을 거침(footnotes·참고 강의는 그대로) ③ 장면 컷 10장 → 대사 확정 뒤 Grok 그림, 앞 레벨 편부터.
- `grok_text.py`: 「전문가」→「빠른」 확인으로, 이어 쓰는 방에서 끝 판단(직전 답과 달라졌는지)을 고침 — 그전엔 답이 다 와도 3분 채우고 중지했다.

## 2026-11-18 일본어앱 수준 맞추기(일본어앱 전달 `~/talkverse/ja/docs/RELAY_2026-11-18_ja_parity.md`, 사용자 지시 「통합앱으로 iOS 심사」)
- **원고 서버 받기(§1) 끝** 988bfef: `lib/services/script_sync.dart`(root `…/art/script/fr`), `embedInit` 에서 그림 받기 앞에 `refresh()`(15초), 회화 로더를 옛 `L1.json` → **R0~R5 편 파일**(`DialogueService`, 학습자 여성판 `fr_f`·`rd_f`, 장면 「A」→ 이름). 서버 원고 **rev 2**(33편 + `grammar/sense_course.json`). 올리기 `python3 tools/script_publish.py --publish` → `assets/data/script_rev.json` 커밋. 턴 잠금 `data/review/turn_lock_fr.json`(33편 313턴).
- 언어감각 익히기 10급 98d5f12(홈 「정규과정」, `video_player` 추가, 영상은 비어 「영상 준비 중」) · 절벽 단어 퀴즈 복습 691ed03(앱바 퀴즈 아이콘, 표기=악센트·겹자음).
- **회화 65편 목표(사용자 선택)** — 새 32편은 Claude 초안 `data/review/drafts_20261118/`(번들 밖). **uk 회화 원칙(11-18): 대사는 Grok 이 새로 쓰고 그대로 붙여 넣기, Claude 는 초안·형식만.** Grok 대기열 9번 — uk 의 「fr 시작」을 받으면 PC 9250(사용자가 크롬을 띄워야 함). 붙인 뒤 `assets/data/dialogues/` 로 옮기고 pubspec 폴더 추가 → `--publish`. 이미 나간 Claude 문장 33편·언어감각 대화를 다시 쓸지는 사용자 결정 대기(uk 기록).
- 장면 컷 10장: Grok(PC 9250) 대기. 단어 그림은 공용 DB(`/art/fr/manifest`).
- 빌드: Android **17**(로컬, Zealot https://apps.talkverse.uk/DnBeJ/506, PC 백업). ⚠ CI `Release APK` 는 Flutter 가 Gradle 9.3.1 을 요구해 실패(일본어앱도 같음) — 공용 키트 결정 전까지 로컬 빌드. iOS TestFlight 2611181430(원고 받기만) → **2611181449**(언어감각·퀴즈 포함, c474a78).
- 통합 앱 보고(uk): 패키지 `french_universe`, 새 의존성 `video_player`(crypto 는 원래 있음), 새 에셋 `assets/data/script_rev.json`·`assets/data/dialogues/R*/…` 폴더, 서버 원고 rev 2.

## 2026-11-10 정리 후 종료(사용자 지시 "m6 꽉찼네 … 세션 닫아줘", 허브 RELAY_cleanup_close_20261110)
- 지움(다시 만들 수 있는 것, 약 1.1GB): `flutter clean`(build/ 267M·.dart_tool/ 837M), android/.gradle, ios/Pods, __pycache__, .wrangler 캐시.
- **DB 업로드 지시(uk 전달 11/10 "지금까지 만든 모든 자산 db 에 올려줘") 미완료** — M6 디스크가 꽉 차 D1 표 확인 단계에서 멈춤. 현황: 옛 4편 음성 104줄은 R2 에만 있고 D1 `audio_lines` 에는 없음(옛 초안이라 넣을지 사용자 확인 필요). 새 33편 회화는 앱 번들에만 있음 — `talkverse-db` 에 회화 본문 표가 있는지 확인 후 올릴 것. 장면 컷은 아직 없음, 단어 그림은 uk 담당.
- Grok 재작성 0/33(주간 한도 11/16 초기화 전 사용 금지). 준비물은 커밋됨(dcffcd5·b6f912f).
- 지울 후보(프로젝트 밖이라 손대지 않음): `~/tts_work/fr` 34M(옛 4편 음성 작업 폴더 — 완성 음성은 R2 에 있음).

## 상태 표

| 항목 | 상태 |
|---|---|
| 캐릭터 시안 | **통과 2026-11-03** — `data/review/art/chars_fr_v1.jpg`, 인물표 `data/review/uxui/CHARACTERS.md` |
| UX/UI 시안 | **통과 2026-11-03**(사용자 "좋아 폰트만 좀 바꾸자" → 더 가볍게) — 글 `data/review/uxui/sian_fr_01.md`(이 세션 작성), 그림 `sian_fr_01.jpg` |
| 아이패드 빌드 | 커밋 `21b3e3f`(master, 푸시됨). 스크린샷 10장 넘침 0(iPad Air 11, `integration_test/dialogue_pane_test.dart`) |
| Android | CI 빌드 14(e372b73, 2026-11-09 가격 확정·통합 앱 연결점) → Zealot 「프랑스어유니버스」 https://apps.talkverse.uk/DnBeJ/418 · PC 백업 `D:\OneDrive\app project\talkverse-fr\` |
| iOS | TestFlight 업로드 성공 빌드 **2611091216**(2026-11-09, e372b73, `tools/ios_release.sh`). ⚠ IPA 에 Sign in with Apple 권한 아직 없음 → 사용자가 개발자 포털 App ID `com.talkverse.frenchUniverse` 에 capability 를 켠 뒤 다시 빌드 |
| 로그인·결제 | Talkverse ID(client_id `fr`, `talkverse.fr://auth`) + 평생 이용권(iOS `com.talkverse.frenchUniverse.lifetime` / Android `lang_fr`) 연동됨. **잠근 기능 없음** — 무엇을 유료로 할지 사용자 결정 대기(그 전 심사 제출 시 3.1.1 반려 위험) |
| 단어 그림 리스트 | **푸시 완료** `talkverselab/talkversehanja` c94fcc1 — `talkverse_art/words/fr.csv`(2,500, Y 574) + `fr_food.csv`(50). 그림은 talkverse.uk 세션이 그린다 |
| 콘텐츠 | 회화·단어·예문 새로 만들기 **금지**(사용자 지시 2026-11-02). 회화 = 옛 L1 5편×8턴 초안, 주제별 단어·표현 파일은 비움(원서 유래 제거, 이력까지 정리 2026-11-02) |

## 절벽(2026-11-03 재산정)
- **R1 44 · R2 61 · R3 146 · R4 491**(55/60/70/80%), 상위 2,500 레마 89.7% — 자국 작품 자막 레마 기준. 상세 `docs/CLIFF_FR.md`. 옛 값 102·155·385·1,104 폐기.
- 그림용 `fr.csv` 는 레마 순위로 교체(talkversehanja `27952bd`, 2,500행, Y 871). 앱 「빈도 단어」도 콘텐츠 금지가 풀리면 이 순위로.
- ⚠ "자국" 집계 = 프랑스어권 제작 전체(프랑스 57% · 캐나다 39% · 벨기에 2% · 스위스 1%). 캐나다 작품에 영어 원작이 섞였을 수 있음 — 프랑스(+벨기에·스위스)만으로 다시 세려면 원본 자막 묶음(노트북 OneDrive 경로, M6·PC 에 없음)이 필요.

## 2026-11-04 일본어앱 변경 8가지 동일 적용(사용자 지시, 커밋 c1426d8)
- ① 대사 띠(그림 아래) ② 그림 카드 앞면 한국어 ③ 턴 `lemmas` + 레마 칩 → 레마 단어장(`assets/data/vocab/lemmas_fr.csv` = talkversehanja fr.csv) · 단어 시트 ④ ContentSync·SyncScreen·artProvider ⑤ `assets/data/version.json` db=3 ⑥ 이름 묻기(지금 회화엔 `{name}` 없어 안 뜸) ⑦ `_f` 컷 우선.
- ⑧ 조연 캐릭터 시트는 **아직 없음** — 회화가 R1~R4 로 다시 쓰여 반복 조연이 정해지면 Grok 에 시트 2장 요청(한자 세션 경유).
- `tools/add_lemmas.py`(spaCy `fr_core_news_sm`, 스크래치 venv) — `_update_kit/build_content.py` 로 L1.json 을 다시 만들면 lemmas 가 사라지니 그 뒤 다시 돌릴 것. 없는 레마 → `data/review/write/missing_lemmas.csv` → uk 세션.
- 새 화면 문구(「이 말을 프랑스어로 해 보세요」·로딩 화면·이름 창)는 영/일/중 사전에 없어 한국어로 나옴(키트 사전 소유).

## 2026-11-07 단어·메뉴 개편(일본어앱 `docs/MENU_WORDS_2026-11-07.md` §1·§3~§6 적용, uk 세션 전달, 커밋 625ecf3)
- ⚠ 시뮬레이터 확인 못 함(CoreSimulator 멈춤) — 헤드리스 렌더 테스트로만 봄. `integration_test/dialogue_pane_test.dart` 에 새 흐름을 넣었으나 아직 안 돌림. 두 화면 레일·홈 메뉴는 실제 화면 미확인.
- 절벽 단어(`word_freq_screen.dart`): `lemmas_fr.csv` 순위로 2,000위까지, 20어 단원·네모 타일, 「회화 단어 포함」(`tools/conv_words.py` → `conv_words_fr.json`, 지금 4어 — 회화를 다시 만들면 다시 돌릴 것). 경계 값은 `lib/core/cliff.dart` 한 곳.
- 앱 소개(`about_screen.dart`): 레일 맨 아래 + 프로필 → 정보. §2 문자 기준 절벽은 해당 없음.
- 메뉴 순서 문법·소리 → 회화 → 단어 → 참고(청크 검색). 말하기 → 「문장 말하기」(단계 시간은 10/5/2초 그대로).
- 프로필: 앱 업데이트 타일·TTS·변종·테마·Stack 삭제. ⚠ 앱 안 업데이트 입구가 없어졌다(코드는 남김) — `CLAUDE.md` §2 의 「앱 업데이트」 안내는 옛 내용. 학습 기록 초기화는 이 앱에 원래 없어 안 넣음.
- 회화 문장 `TapWords`: 레마 밑줄 + 탭 = 단어창. 독음 전역 토글 `KoReadingPrefs` 기본 미표시(키 `show_ko_reading_v2`), 켤 때 스낵바. 절벽 단어 화면에는 토글 없음(단어장에 독음이 2어뿐 — 새로 만들면 콘텐츠 작업).

## 2026-11-07~08 회화 초안·음성 시험(사용자 지시, uk 세션 전달)
- 회화 작성 제한 해제, 단 굴절어는 **레벨별 한 편씩만**: `r1_love_c1`·`r2_life_b1`·`r3_friends_b1`·`r4_work_b1`(`assets/data/dialogues/R*/`, 칸 이름 `fr`). 규칙 `tools/prompts/dialogue_fr.md`, 검사 `tools/check_dialogues.py`. 앱 로더는 아직 `L1.json` 만 읽어 화면에 안 나온다. 턴 `lemmas` 아직 없음(`add_lemmas.py` 는 `fr` 칸을 아직 못 읽음). Grok 재작성은 11-10 이후.
- 어휘 기준은 세션 임시안: R1 491위 · R2 1,000위 · R3·R4 2,500위 안 위주 + 장면 단어 소수(절벽 44위로는 회화 불가) — 사용자 확인 대기.
- 음성: `tools/tts/`(MOSS, language French, 작업 폴더 `~/tts_work/fr`, 파이썬은 mlx-whisper 있는 venv), 감정은 회화 `emotion`·`segs` → `plan_from_dialogue.py`. 4편 104줄 약 333초 R2 업로드, **D1 안 넣음**(`pack.py --no-db`). 받아쓰기 기준 미달 1조각 `r3_friends_b1` 턴4 남자판(세 번 재생성, 사용자 귀로 확인). 참고 음성 잡음·음색 검사와 조각 잡음·속도 측정은 아직 안 넣음.
- 리뷰 페이지 `data/review/REVIEW_fr.html`(`tools/review_fr.sh`) → uk 게시. 이 작업 전체 미커밋.

## Grok 사용법(허브 공지 2026-11-09, `~/logs/rc/RELAY_grok_20261109.md`)
- 한자 세션은 더 이상 대행하지 않는다 — 회화 Grok 재작성·조음 그림은 이 세션이 직접. 자기 크롬을 켜고 M4 에서 `ssh macmini4 /usr/bin/python3 ~/talkverse-uk/tools/grok_cookie_sync.py 9231 <내 크롬 포트>`, 요청 도구는 M6 `~/Hanja/tools/grok_req.py`·`grok_cdp.py` 를 복사. uk 의 Grok 방은 건드리지 말 것.
- **Grok 은 PC 에서(사용자 지시 11-09, uk 전달)**: 포트 9250·프로필 `D:\chrome-grok-fr` 로 정함(배정표 미등록 — uk 에 알림). PC 예약 작업 `Grok-Chrome-fr-9250` 등록이 세션 권한에서 거부됨(페르시아어 때와 같음) → 사용자가 PC 에서 직접 띄우거나 허용해야 시작: `chrome.exe --remote-debugging-port=9250 --remote-debugging-address=127.0.0.1 --user-data-dir=D:\chrome-grok-fr --no-first-run https://grok.com`. 뜨면 M4 에서 `ssh -fN -L 9250:127.0.0.1:9250 pc` → `grok_cookie_sync.py 9231 9250` → `grok_mode.py 9250` → 회화 33편 Grok 재작성(샘플 1~2편 먼저).
- **Grok 재작성 준비 끝(11-09)**: 규칙 `tools/prompts/grok_rewrite_fr.md`(방 첫 메시지에만 첨부), 요청 `tools/grok_text.py`(PC 9250, 첨부 `D:\grok_att\fr`, 전문가 아니면 멈춤), 합치기 `tools/grok_merge.py`. 편별 첨부 = `data/review/grok/in/<id>.json`(morph_tags·lemmas 뺀 사본, 커밋 안 함 — 회화 JSON 에서 다시 만든다). 방당 10편, 샘플 1~2편 먼저. 절차 `~/talkverse/PC_GROK_GUIDE.md`. 11-09 2시간 기다렸으나 PC 9250 크롬이 뜨지 않음.
- **Grok 답은 3분까지만(사용자 지시 11-10)**: `grok_text.py` 는 최대 180초 기다리고 넘으면 중지 단추(없으면 Escape)로 생성을 멈춘 뒤 종료 코드 4(잘린 답 — 합치지 말 것).
- **Grok 모델은 「전문가」(사용자 지시 11-09)**: 크롬을 켜면 먼저 M4 에서 `/usr/bin/python3 ~/talkverse-uk/tools/grok_mode.py <내 포트>`(확인만은 `--check`), 아니면 입력창 옆 모델 단추 → 전문가.
- **프롬프트 최소화(사용자 지시 11-09)**: 규칙은 문서(파일)에 한 번만 쓰고, 방 첫 메시지에서 「앞으로 파일 이름 한 줄만 보낸다」고 약속한 뒤 채팅은 한 줄만. 그림이 처음과 달라지면 처음 통과한 그림을 기준으로(이미 만든 건 그대로).
- 회화는 일상 장면 안에서 반전·러브·플러팅(원칙 §9) — 11-09 비현실 5편 고침, `docs/DIALOGUE_RULES.md` 끝. chaos 42%.
- 회화는 줄마다 감정 열(`emotion`/`segs`) 필수 — 지금 초안 33편 313턴 전부 있음(49턴은 segs), 검사기가 빠짐을 잡는다.

## 2026-11-09 가격·스토어·통합 앱(uk 전달, 사용자 지시)
- 가격 확정(uk 커밋 46d31ff 확인·푸시): 상품 `lang_fr_1m·3m·1y·life`·`all_1y·all_life`, 결제 시트 정가 취소선·자동 갱신·해지·약관 링크(`lib/widgets/legal_links.dart`). 옛 평생 ID 는 복원 때 `lang_fr_life`.
- 스토어 차별화(지침 4.3): `docs/STORE_PRODUCTS.md`(설명 첫 줄·전용 도구 4·실측 숫자·심사 메모 영문 문단·스크린샷 순서·출시 전 채울 것), `docs/store/review_notes.md` 새 상품 ID. 출시는 Talkverse 통합 앱 하나.
- 통합 앱 연결(EMBED_GUIDE 8단계, e372b73): `lib/embed.dart`(embedInit·embedApp·switchLanguage), `lib/core/embed_env.dart`(embedded·assetPath `packages/french_universe/`·dataDir `fr/`), `lib/core/prefs.dart`(설정 키 `fr_` 접두, 단독 앱 옛 키 1회 이전), 계정 client_id 통합 앱이면 `talkverse`·로그아웃은 tv_* 만, 결제 `Purchase.ownStream`·`onPurchaseUpdates`, 설정 맨 위 「다른 언어 배우기」. 패키지 `french_universe`, 콜백 `talkverse.fr://auth`. drift 2.34.4·drift_flutter 0.3.1·sqlite3_flutter_libs 0.6.0+eol. DB 이름 `french_universe` 는 그대로(언어마다 다름). 통합 앱 자체는 uk 담당.

## 2026-11-08 마지막 상태(세션 종료 — 다음 세션은 여기부터)
- **알파벳과 발음 메뉴**(공통 프롬프터 §5-3): 홈 「기초」 첫 줄. `lib/screens/alphabet_chart_screen.dart`·`lib/widgets/fr_sound_sheet.dart`·`lib/services/fr_phonetics.dart`(알파벳 26·모음 13·비모음 6·자음 11·연음 8), 조음 그림 `assets/images/ipa/places_of_articulation.png` = **임시(출처 표기 없음, 출시 전 Grok 그림으로 교체 — 사용자 지시)**. 위젯 테스트 `test/alphabet_chart_test.dart`. 시뮬레이터 실화면은 아직(아래).
- 시뮬레이터: CoreSimulator 1174.21 로 해결됨. `tools/pane_shots.py` 통합 테스트는 이번에 Xcode 빌드 뒤 앱 실행 단계에서 멈춰 끊었다 — 다음 세션에서 다시(iPad Air 11 `D198951A-…`, 끝나면 shutdown).
- 다음 할 일: ① Grok 완전 재작성(11-09 13:30 재개 뒤, 편 1개씩) → 리뷰 → DB ② 새 회화 음성(uk 「지금 시작」 뒤 `tools/tts/trial.py`) ③ 앱 로더를 R0~R5 로(`docs/APP_STRATEGY_FR.md` 코드 변경 목록) ④ 코어 40 단어표(전략 A12 ①) ⑤ missing_lemmas 115 정리 → uk ⑥ 조음 그림 교체.
- iOS 빌드 뒤 생기는 `ios/Podfile`·`Podfile.lock`·`swiftpm/` 폴더(미추적)는 커밋하지 않는다(Flutter 가 SPM 통합하며 만듦).
- 출처 금지어 목록은 저장소 밖 `~/.talkverse_forbidden.txt`(검사기가 읽음).

## 2026-11-08 회화 전편 초안(굴절어 전략 레벨 0~5, Opus)
- 33편 313턴: R0 6 · R1 7 · R2 5 · R3 7(R1 짝을 vous·nous·복수로, tags base:) · R4 4 · R5 4. 감정 열(emotion·segs) 포함 → `tools/tts/plan_from_dialogue.py` 로 계획 33편(문제 0). chaos 45%(love 는 9% — 심쿵 위주).
- 옛 Fable 4편(옛 레벨 기준)은 `data/review/old_drafts_20261108/`(음성은 R2 에 남음). 앱 빌드 전략 `docs/APP_STRATEGY_FR.md`(Fable).
- 사용자 답 대기 4항목은 세션 대안으로 씀(레벨 1·2 어휘 491위, on 허용, 성별판은 바뀌는 턴만, R5 4편). 명사 복수는 레벨 1·2 에서도 씀(동사 복수 활용만 레벨 3).
- 굴절 반복 보강(사용자 지시 2026-11-08): 한 편 안에서 같은 단어가 다른 인칭·성수·시제로 2~4회. 보고 `~/.venvs/fr/bin/python tools/morph_tag.py --report`(spaCy sm 이 tu 형을 자주 놓쳐 실제보다 적게 셈). 전 턴 morph_tags·lemmas 부착(add_lemmas 는 fr 칸 읽음, 없는 레마 115 → missing_lemmas.csv, 분석기 오류 섞임). 문법 요소 레벨 배치 `docs/GRAMMAR_LEVELS_FR.md`(사용자 4문항 모두 추천안).
- 다음: Grok 완전 재작성(11-10 뒤) → 리뷰 → DB. 음성(uk 「지금 시작」), morph_tags·lemmas(spaCy 필요), 앱 로더 R0~R5. 동결 해제됐으니 코어 40 단어표부터(전략 A12).

## 이번에 만든 것(일본어앱 구조 복제)
- 넓은 화면: 레일 + 왼쪽 탭 | 오른쪽 칸(`lib/core/pane.dart`), 폰은 하단 탭.
- 회화 리더(시안 02): `lib/widgets/episode_play_pane.dart` — 장면 컷·말풍선·캡션·스크립트·재생/속도/자막(Français·독음·한국어), **캡션 단어를 누르면 단어 카드**(note 힌트 + 성·수·활용 자리 「준비 중」).
- `lib/services/dialogue_service.dart` 가 옛 `assets/data/dialogues/L1.json`(대상어 칸 이름 `es`)을 읽어 변환.
- 그림 카드·성과 데스크(진행 탭)·학습자 이름/성별(프로필)·회전(짧은 변 600 이상).
- 홈 메뉴 3묶음(회화 / 문법·소리 / 단어), 준비중(성·수·발음) 한 줄, 비어 있는 단어 메뉴 「준비 중」.
- 글꼴 Pretendard 400·600 만 번들(`assets/fonts/`) — 700↑ 은 600 으로 그려져 가볍다.
- 스페인어 템플릿 문구 정리(Bonjour !, DÉBUTANT, Camille, je/tu 인칭 등). 일부 새 문구는 영/일/중 사전에 없어 한국어로 나옴.
- 단어 그림 서비스 `/art/fr`(아직 0장), 강조색 프렌치 블루 #3450B8(`AppColors.beni`).

## 다음 할 일
1. 단어 그림이 R2 에 올라오면(`/art/fr/manifest` count > 0) 앱이 자동으로 쓴다 — 확인만. 순위는 공개 빈도 라이브러리 기본 순위(절벽 페이지 원본 목록과 순서가 조금 다를 수 있음).
2. 사용자 결정: 평생 이용권 잠금 범위 · 가격 참고가.
3. 사용자 할 일: App ID 에 Sign in with Apple → 다시 `bash tools/ios_release.sh`(백그라운드, M6 부하 20 미만일 때).
4. 콘텐츠 작업이 풀리면: 회화 R1~R4 새 구조(공통 원칙 https://talkverse.uk/talkverse/dialogue-rules/ , 특이점 `docs/DIALOGUE_RULES.md`), 단어 성·수·동사 활용 데이터 → 단어 카드 채우기, 연음 표시.

## 주의
- **앱을 고치면 Android(Zealot)·iOS(TestFlight)를 항상 함께 빌드·업로드**(사용자 지시, 2026-11-07 uk 세션 전달, 공통 프롬프터 §8).
- 서명 키 새로 만들지 말 것(아래 「운영 사실」). CI APK 를 받아 Zealot 에 올린다(`gh release download latest -R talkverselab/talkverse-fr -p app-latest.apk`).
- 빌드 뒤 `ios/` 잡음(pbxproj CocoaPods 줄·xcscheme·xcworkspace·xcconfig·Podfile)은 커밋하지 말고 `git checkout --`.
- 작업 트리의 다른 수정 80여 개는 줄 끝(CRLF) 잡음 — 커밋 금지, 파일은 경로 지정해 add.
- M6 자원: 시뮬레이터는 자기 것 1대만, 끝나면 shutdown. `./gradlew --stop` 금지(남의 빌드도 끊음).
- **Grok·Gemini 직접 쓸 때(2026-11-03 전체 공지)**: 로그인 원본 M4 `~/chrome-grok`, 쿠키 복사는 M4 안에서만(`~/chrome-grok-fr/Default/`), 자기 포트(배정표 `GROK_CHROME_PORTS.md`)로 M4 에서 띄우고 M6 에서 `ssh -fN -L <로컬포트>:127.0.0.1:<자기포트> macmini4` 터널, 첨부는 M4 `/tmp/grok_att/fr/`. 상세 `~/talkverse/GROK_M4_LOGIN.md`, 예 `~/talkverse/ko/tools/grok_base.py`. **사용자 지시 없이 미리 켜지 말 것**, 한 번에 한 작업, 연 탭은 `/json/close/<id>` 로 닫고 끝나면 Chrome 도 끄기.
- **Grok 작업은 사용자 지시가 있을 때만(2026-11-03 대기 지시)**. M4 Grok 은 새 계정(원본 `~/chrome-grok`, 9222 — 프로젝트·챗·GitHub 커넥터 없음, 옛 계정 한도 11/9 까지). 시작할 때: ① 쿠키를 M4 안에서 `~/chrome-grok` 에서 다시 복사 ② 샘플 1~2개 먼저 ③ PushNotification 으로 사용자 통과 요청 ④ 통과 뒤 본작업.
- **Grok 회화 재작성·장면 컷 요청문 작성법**: `~/talkverse/GROK_PROMPT_GUIDE.md`(중국어앱 정리 2026-11-03) — 전문가 모델, 편마다 새 대화방, 답은 30초 뒤 다시 받기, 「판정 말고 재작성 · 모든 줄 새로」, 받은 재작성은 리뷰 후 사용, 컷은 컷마다 한 요청 + 캐릭터 시트 첨부. 틀 파일 `~/talkverse/zh/tools/`(prompts/rewrite_grok.md·rewrite_request.py·scene_prompts.py·grok_*.py) 복사해 코드만 바꿈.
- **회화를 다시 쓸 때(공통 원칙 §9)**: 카오스 30%↑ · 심쿵 많이(연애·플러팅 편마다 한 줄, 여성 주도 더 많이) · 편마다 `twist_type`(chaos·slip·reveal·emotion·ignore) · 새 편은 왕초보·초급 위주 · 장면 그림 = A·B 쌍 1컷, 말풍선·글자 없음, 인물 기준 그림 첨부.
- 아이콘은 talkverse.uk 세션 담당 — 직접 고치지 않는다.

## 토크버스 커리큘럼 (2026-11-22, uk 지시 · 기준 ~/talkverse/CURRICULUM_SPEC.md §10·§11)
- 첫 구현 2339099 → 일본어 기준 구현(ja ceb91c3)으로 교체. `lib/services/curriculum_service.dart`·`lib/screens/curriculum_screen.dart`(홈 카드 `CurriculumHomeCard` 포함)는 ja 파일을 그대로 옮기고 `t.ja→t.tl`·`SealStamp→TileBadge` 만 바꿈. 저장 `fr_curriculum_v1`(today:{day,new,review}). 문구는 ja l10n 커리큘럼 줄.
- 일본어 쪽이 바뀌면 다시 복사해 같은 치환만 하면 된다.
- AI 회화 작성: `lib/screens/custom_script_screen.dart`·`lib/services/custom_script_service.dart`(ja 이식, 서버 `https://talkverse.uk/api/script/fr`, 레벨 R0~R5, 추천 상황 중 일본 특유 것은 바꿈). `kCustomScriptLive=false` — 홈 회화 묶음 메뉴가 이 스위치로만 보임. 켜는 것은 작성기(uk 공용) + 사용자 결정 뒤.

## 문법 스텝 = 서버 목록 그대로 (2026-11-23, 사용자 지시 uk·토크버스문법 전달)
- 문법 메뉴 스텝 = 원고 목록(`script_rev.json`, 서버 `index.json` 을 받았으면 그것)의 `grammar/lesson<N>.json` 전부 — 개수·순서·제목을 코드에 두지 않는다. 서버에 파일을 더하면 생기고 빼면 사라짐, 패턴이 빈 스텝은 칸째 숨김(「준비 중」 없음). `GrammarLesson.loadAll` · `ScriptSync.files`.
- 언어감각도 급 목록은 원고에서, 회차 없는 급은 숨김(`SenseCourse.levels`), 상한 없음.
- 새 스텝 올리기: `assets/data/grammar/lessonN.json` 만들고 `python3 tools/script_publish.py --publish` → `script_rev.json` 커밋. 문장은 Claude 로, 12+·형식 검사 뒤.
- 현재 내용 있는 스텝: 문법 1(lesson1) · 언어감각 10급. 서버 rev 5.

## 커리큘럼 단계 = 서버 DB (CURRICULUM_SPEC §12, 2026-11-23)
- 1~5단계, 단계별 편 목록은 `assets/curriculum_fr.json`(uk 의 `~/talkverse/curriculum/fr.json` 복사, rev 1) → 시작 때 `https://talkverse.uk/api/curriculum/fr` rev 가 크면 받아 기기에 두고 씀(`lib/services/curriculum_plan.dart`). 지금 서버는 배포 전(404) → 기본 JSON.
- 앱에 없는 편 id 는 건너뜀, 편 0개 단계 숨김, 옛 저장 `level:"R2"` 는 단계 `"2"` 로(R0·R1 → 1). JSON 이 깨지면 회화 레벨(R0~R5)로 돈다.
- 코스·연습·복습·시험·매일 분량은 그대로. 오답 보기는 같은 회화 레벨 편에서(`poolFor`). prep(JLPT/HSK)은 fr 에 없음.

## 운영 사실(옛 프로젝트 CLAUDE.md 에서 옮김 — 그 파일은 2026-12-03 사용자 확인으로 지움)

- **이름**: Zealot 앱 이름 「프랑스어유니버스」(바꾸면 Zealot 에 다른 앱이 새로 생김) · Android applicationId `com.talkverse.french_universe` · iOS 번들 ID `com.talkverse.frenchUniverse` · 저장소 `talkverselab/talkverse-fr`(공개).
- **서명 키 — 새로 만들지 않는다**: 폰에 깔린 앱과 같은 키 SHA-1 `9C:C4:BC:93:26:38:BE:43:A3:98:2D:F2:0B:71:C4:75:02:88:47:6B`. 로컬은 `android/key.properties` + `android/app/signing-key.jks`(이미 있음, 커밋 금지), CI 는 리포 시크릿 `ANDROID_DEBUG_KEYSTORE_BASE64`. 백업은 Doppler `keys/prd` 의 `SIGNKEY_*`(어느 이름인지는 `SIGNKEY_INDEX`) + PC `D:\backup\signing_keys\talkverse-fr\`. M6·M4 의 `~/.android/debug.keystore` 는 **다른 키**라서 그것을 `signing-key.jks` 로 복사하면 안 된다. 서명이 바뀌면 폰에서 앱을 지워야 하고 학습 기록이 사라진다.
- **서명 확인**: `~/Library/Android/sdk/build-tools/36.0.0/apksigner verify --print-certs <apk> | grep SHA-1`. `INSTALL_FAILED_UPDATE_INCOMPATIBLE` 이 나오면 앱을 지우지 말고 서명부터 본다.
- **Android 배포**: master 푸시 → `.github/workflows/release.yml` 이 서명한 APK 와 `latest.json` 을 `latest` 릴리스에 올림(빌드 번호 = 워크플로 실행 번호, `**.md`·`ios/**`·`docs/**`·`tools/**` 만 바뀐 푸시는 건너뜀). CI 의 `Restore signing key` 단계를 지우거나 release 서명을 debug 로 되돌리지 않는다. Zealot 은 `bash tools/zealot_push.sh ["변경 한 줄"]`(가장 최근 release APK, 서명이 다르면 올리지 않음) 또는 CI APK 를 받아 `~/bin/zealot-upload`. 로컬 빌드는 `--build-number` 를 폰에 깔린 번호보다 크게. APK 백업 PC `D:\OneDrive\app project\talkverse-fr\talkverse-fr-latest.apk`.
- **케이블 설치**: `adb -s <기기> install --user 0 -r <apk>` — `--user 0` 을 빼면 듀얼 메신저 프로필에도 깔려 아이콘이 둘이 된다.
- **iOS**: `ios-build.yml`(서명 없는 IPA), `ios-testflight.yml`(Variables `IOS_TESTFLIGHT_ENABLED=true` 일 때만), 절차 `docs/ios-build-and-testflight.md`. `Info.plist` 의 마이크·음성 인식 문구를 지우면 크래시.
- **서버 원고 올리기**: `python3 tools/script_publish.py --publish` → `assets/data/script_rev.json` 커밋.
- **공개 저장소**: 자막·말뭉치 제공처, 책·작품 이름을 코드·에셋·문서·파일명 어디에도 남기지 않고, 저작권 있는 원문을 넣지 않는다.
- **코드 약속**: 화면 문구는 `tr()`/`trf()`(사전 `lib/core/l10n_dict.dart`, const 불가) · 플랫폼 판단은 `lib/core/platform.dart` 만 · 아래 고정 버튼·목록 바닥에 `bottomInset(context)` · 대상어 문장 칸 이름은 `es`(복제 흔적).
- **음성학 자료(문법 세션, 12-02)**: M6 `~/talkverse/grammar-anim/phon/`(안내 `phon/data/README.md`) — 언어별 음소 목록(자동 추출·검수 전, 프랑스어 항목은 쓰기 전에 직접 검수), 조음 요점, 입 단면 조음도. 읽기만 하고 필요한 것만 복사. 조음도는 사용 조건이 세트마다 달라 앱에 넣기 전에 그 폴더의 안내를 확인.
- **출시국 43개국(12-02 확정, uk 전달 12-03) — `~/talkverse/LAUNCH_COUNTRIES.md`**: 첫 출시는 한국 1개국, 중국 본토 제외, 스토어 등록 때 이 43개국만, 인도는 현지 가격. 프랑스어에 걸리는 점: 프랑스·캐나다(퀘벡)는 들어 있고 벨기에·스위스·룩셈부르크·아프리카 프랑스어권은 없음 — 스토어 설명문·등록 문서에 나라를 쓸 때 이 목록대로. 앱 문장·음성은 프랑스 표준 기준 그대로.

- **(2026-12-11 07:45) 새 회화 140편 음성 — 문법 세션이 2060 VoxCPM2 로 돌리는 중**(사용자 문법 창 「VoxCPM 회화 음성 맡아서 스페인어부터 해」, 스페인어 다음 차례; 이 저장소에서는 음성 파일만 건드림). 감정 계획 140편, `plan_from_dialogue.py` 에 조연 공용 목소리 표 `EXTRA`(편에 cast 가 없을 때만; 성별이 이름으로 안 갈리는 Dentiste·Guide·Responsable·Réceptionniste·Fleuriste·Témoin·Prof 는 문법 세션이 정함 — 틀렸으면 편에 cast 를 적고 그 편만 다시), 감정 칸이 빈 14턴은 neutral. `run_all.py` 에 `TTS_ENGINE=vox`·`TTS_EPS`·PAUSE. 작업 폴더 `~/tts_work/fr/run_1211`(go.sh, run.log, done.txt). 끝나면 `data/tts/audio_fr.json` 커밋. 언어감각 10편은 이번에 안 함.
