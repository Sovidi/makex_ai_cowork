# MakeX 스타일 학습 노트

## 기준 자료

- 원고: `원고/5-1_매체+과학/5-1_매체+과학_1~2차시_PPT.pptx`
- PPT 슬라이드 수: 27
- 저작물 코드 수: 27
- 대응 방식: PPT 슬라이드 1장 ~= 저작물 txt 1개
- 저작물 코드는 대부분 URL-encoded `mxGraphModel` 문자열이다.

## 폴더 규칙

앞으로 `원고`와 `저작물`은 과목별 하위 폴더를 우선한다.

```txt
원고/<과목 또는 단원 폴더>/<원고 파일명>.pptx
저작물/<과목 또는 단원 폴더>/<원고 파일명에서 확장자 제거>/
```

예:

```txt
원고/5-1_매체+과학/5-1_매체+과학_1~2차시_PPT.pptx
저작물/5-1_매체+과학/5-1_매체+과학_1~2차시_PPT/

원고/5-1_매체+과학/5-1_매체+과학_3~4차시_PPT.pptx
저작물/5-1_매체+과학/5-1_매체+과학_3~4차시_PPT/
```

각 하위 폴더 안에 해당 원고의 페이지별 MakeX txt를 저장한다.

다른 과목 원고가 들어와도 같은 규칙을 적용한다. 새 원고를 찾을 때는 `원고/**/*.pptx`로 재귀 탐색하고, 산출물과 정답 예시는 같은 상대 과목 폴더의 `저작물/**`에서 우선 찾는다.

## 2026-05-15 과학 제외 과목 일괄 1차 산출

- 변환 스크립트: `tools/convert_ppt_to_mx_batch_generic.ps1`
- 제외 과목: `원고/5-1_매체+과학`
- 대상 과목: `5-1_매체+사회`, `5-1_매체+창체(진로)`, `6-1_매체+국어`, `6-1_매체+실과`, `6-1_매체+창체(자율)`
- 대상 PPT: 32개
- 대상 슬라이드: 889장
- 생성 txt: 889개
- 출력 위치: `저작물/<과목폴더>/<원고명>/`

검증 결과:

- 원고별 PPT 슬라이드 수와 txt 수 모두 일치
- URL 디코딩 후 XML 파싱 실패: 0개
- `width>990`, `height>680`인 전체 슬라이드 단일 이미지: 0개
- 총 `mxCell`: 14,914개

과목별 집계:

- `5-1_매체+사회`: 6개 원고, 139개 txt, 약 298.1MB
- `5-1_매체+창체(진로)`: 7개 원고, 162개 txt, 약 52.0MB
- `6-1_매체+국어`: 6개 원고, 129개 txt, 약 45.8MB
- `6-1_매체+실과`: 6개 원고, 222개 txt, 약 64.9MB
- `6-1_매체+창체(자율)`: 7개 원고, 237개 txt, 약 118.8MB

주의:

- 이번 산출은 과목별 정답 `new`가 없는 상태에서 만든 1차 자동 저작물이다.
- 과학 11차시/12~13차시 비교에서 확인했듯이, 정답 수준으로 올리려면 이후 과목별 `new/old` 비교를 통해 표, 카드, O/X, 정리 박스, 정답 버튼 구조를 재저작해야 한다.
- 그래도 이번 산출물은 전체 슬라이드 이미지 방식이 아니며, 텍스트/도형/이미지를 개별 mxCell로 분리한 붙여넣기 가능한 기준 초안이다.

## 페이지 흐름

저작물 파일명은 수업 흐름을 따른다.

- `학습주제`
- `도입1` ~ `도입6`
- `활동_1-1` ~ `활동_1-6`
- `활동_2-1` ~ `활동_2-7`
- `활동_3-1` ~ `활동_3-5`
- `마무리`
- `수고`

PPT의 27개 슬라이드가 위 파일들과 1:1로 맞는다.

## 3~4차시 원고 적용 결과

- 원고: `원고/5-1_매체+과학/5-1_매체+과학_3~4차시_PPT.pptx`
- PPT 슬라이드 수: 43
- 출력 폴더: `저작물/5-1_매체+과학/5-1_매체+과학_3~4차시_PPT/`
- 출력 txt 수: 43
- 2026-05-15에 사용자가 정식 저작툴 결과 코드로 txt를 교체했으므로, 이 폴더의 현재 txt를 3~4차시 정답 샘플로 본다.

파일명 분할:

- 1번 슬라이드: `학습주제.txt`
- 2~5번 슬라이드: `도입1.txt` ~ `도입4.txt`
- 6~11번 슬라이드: `활동_1-1.txt` ~ `활동_1-6.txt`
- 12~19번 슬라이드: `활동_2-1.txt` ~ `활동_2-8.txt`
- 20~40번 슬라이드: `활동_3-1.txt` ~ `활동_3-21.txt`
- 41~42번 슬라이드: `마무리1.txt`, `마무리2.txt`
- 43번 슬라이드: `수고.txt`

### 3~4차시 정답 코드 재학습 결과

현재 `저작물/5-1_매체+과학/5-1_매체+과학_3~4차시_PPT/`의 교체된 코드는 이전 자동 변환 결과보다 훨씬 중요한 기준이다.

전체 43개 txt의 주요 객체 수:

- `Image`: 236
- `Title`: 118
- `Text`: 117
- `StandardShapes`: 26
- `DoubleStateButton`: 23
- `AdvancedConnector`: 10
- `ShowAnswer`, `ResetButton`, `CompletionProgress`: 각 페이지에 기본 포함되는 기능 객체

중요한 차이:

- PPT XML 객체를 모두 기계적으로 풀어내지 않는다.
- 검색 화면, 캐릭터, 말풍선, 복잡한 삽화, 카드 묶음, 화면 캡처형 요소는 여러 개의 개별 `Image`로 둔다.
- 상단 단원/활동 제목, 핵심 질문, 학생이 수정하거나 확인해야 하는 답변 텍스트만 `Text`/`Title`로 분리한다.
- 글머리표 답변은 `-`와 문장을 별도 `Text` 셀로 분리하는 경우가 있다.
- 정답 확인이 필요한 영역은 답 텍스트와 흰 박스(`StandardShapes`) 위에 `DoubleStateButton`을 겹치고, `AdvancedConnector`로 `ShowAnswers`/`HideAnswers`/클릭 이벤트를 연결한다.
- 페이지 전체를 이미지 한 장으로 넣지는 않지만, 화면 일부의 큰 묶음 이미지는 허용된다. 예를 들어 840x450 안팎의 큰 화면/삽화 이미지는 사용된다.

대표 좌표/스타일:

- 활동 페이지 상단 라벨:
  - `Title1`: `x=33.99`, `y=32`, `width=56.77`, `height=40`, `fontSize=20`, `fontColor=#FFFFFF`, `fontFamily=TmoneyRoundWindExtraBold`
  - `Title2`: `x=42.45`, `y=50.01`, `width=40`, `height=60`, `fontSize=32`, `fontColor=#FFFF33`, `fontFamily=TmoneyRoundWindExtraBold`
  - `Title3`: `x=130`, `y=39`, `width=680`, `height=65`, `fontSize=33`, `fontColor=#000000`, `fontFamily=SUIT-SemiBold`
- 활동 페이지 큰 질문:
  - `Text`: `x=80`, `y=115`, `width=880`, `height=60`, `fontSize=36`, `fontFamily=SUIT-SemiBold`
- 보조 질문:
  - `Text`: `x=80`, `y=175`, `width=879`, `height=60`, `fontSize=33`, `fontFamily=SUIT-Medium`
- 파란 답변/정리 텍스트:
  - `fontSize=34` 또는 `32`
  - `fontColor=#0066CC`
  - `fontFamily=SUIT-Medium` 또는 `SUIT-SemiBold`
- 도입/마무리 라벨:
  - `fontFamily=TmoneyRoundWindExtraBold`
  - `fontColor=#6398D1`

3~4차시 변환 시 따라야 할 결론:

1. 먼저 기존 정답 txt와 가장 비슷한 페이지 유형을 찾는다.
2. 해당 txt를 템플릿처럼 보고 이미지/장식/기능 객체 구조를 유지한다.
3. 새 PPT의 모든 작은 텍스트 조각을 무조건 mx 텍스트로 만들지 않는다.
4. 학습자가 편집하거나 정답 표시로 드러나야 하는 텍스트만 우선 `Text`로 만든다.
5. 복잡한 화면 묶음은 개별 이미지 객체로 허용하되, 슬라이드 전체 캡처 한 장은 계속 금지한다.

## 5~6차시 원고 적용 결과

- 원고: `원고/5-1_매체+과학/5-1_매체+과학_5~6차시_PPT.pptx`
- PPT 슬라이드 수: 26
- 출력 폴더: `저작물/5-1_매체+과학/5-1_매체+과학_5~6차시_PPT/`
- 출력 txt 수: 26
- 2026-05-15에 사용자가 정식 저작툴 결과 코드로 txt를 교체했으므로, 이 폴더의 현재 txt를 5~6차시 정답 샘플로 본다.

파일명 분할:

- 1번 슬라이드: `학습주제.txt`
- 2~3번 슬라이드: `도입1.txt` ~ `도입2.txt`
- 4~8번 슬라이드: `활동_1-1.txt` ~ `활동_1-5.txt`
- 9~15번 슬라이드: `활동_2-1.txt` ~ `활동_2-7.txt`
- 16~20번 슬라이드: `활동_3-1.txt` ~ `활동_3-5.txt`
- 21~25번 슬라이드: `마무리1.txt` ~ `마무리5.txt`
- 26번 슬라이드: `수고.txt`

5~6차시 정답 코드의 주요 객체 수:

- `Image`: 126
- `Text`: 124
- `Title`: 66
- `StandardShapes`: 36
- `DoubleStateButton`: 38
- `AdvancedConnector`: 18
- `ShowAnswer`, `ResetButton`, `CompletionProgress`: 26개 페이지에 기본 포함

5~6차시 정답 코드 재학습 결과:

- 5~6차시는 3~4차시보다 표/빈칸/퀴즈형 상호작용이 많다.
- 단순한 설명 페이지는 여전히 큰 이미지 묶음 + 핵심 `Text`/`Title` 중심이다.
- 표나 관찰 정리 페이지는 `StandardShapes`를 행/열 단위로 만들고, 왼쪽 제목 셀도 텍스트로 만든다.
- 빈칸 정답은 파란 텍스트 안에 `(&nbsp; &nbsp;정답&nbsp; &nbsp;)` 형태로 들어간다.
- 빈칸 하나마다 `DoubleStateButton`을 별도로 얹는 경우가 많다. 예: `활동_1-3.txt`는 `DoubleStateButton` 9개, `활동_1-5.txt`는 5개.
- 여러 정답 영역을 한 번에 제어하려면 `AdvancedConnector` 하나가 여러 `CkImg*` 모듈을 `select()`/`deselect()` 한다.
- 비교표/정리표의 답변 목록은 `-` 또는 `•` 글머리표를 별도 `Text` 셀로 분리한다.
- 정리/마무리 페이지는 흰 박스(`StandardShapes`) 위에 파란 답변 텍스트를 두고, 큰 `DoubleStateButton` 하나로 박스 전체를 정답 표시 영역으로 삼는다.
- O/X 퀴즈형 마무리 페이지는 각 문제 페이지마다 `DoubleStateButton`과 `AdvancedConnector`가 1개씩 들어간다.

대표 패턴:

- 활동 페이지 상단 라벨은 3~4차시와 동일하다.
  - `Title1`: 활동 라벨, `x=33.99`, `y=32`, `fontSize=20`, `fontColor=#FFFFFF`, `fontFamily=TmoneyRoundWindExtraBold`
  - `Title2`: 활동 번호, `x=42.45`, `y=50.01`, `fontSize=32`, `fontColor=#FFFF33`, `fontFamily=TmoneyRoundWindExtraBold`
  - `Title3`: 활동 제목, `x=130`, `y=39`, `width=680`, `height=65`, `fontSize=33`, `fontFamily=SUIT-SemiBold`
- 활동 큰 질문:
  - `Text1`: `x=80`, `y=115`, `width=880`, `height=60`, `fontSize=36`, `fontFamily=SUIT-SemiBold`
- 보조 질문:
  - `Text2`: `x=80`, `y=175`, `width=880`, `height=50`, `fontSize=33`, `fontFamily=SUIT-Medium`
- 표형 페이지:
  - 왼쪽 열 `x=50`, `width=290`
  - 오른쪽 열 `x=340`, `width=630`
  - 행 높이 `150`, 큰 행은 `200~240`
  - 표 제목/왼쪽 셀 텍스트는 `fontSize=36`, `fontFamily=SUIT-SemiBold`
- 파란 정답:
  - 긴 문장: `fontSize=34`, `fontColor=#0066CC`, `fontFamily=SUIT-Medium`
  - 빈칸형 짧은 정답: `fontSize=24`, `fontColor=#0066CC`, `fontFamily=SUIT-SemiBold`

## 7~8차시 원고 정답 코드 비교 결과

- 원고: `원고/5-1_매체+과학/5-1_매체+과학_7~8차시_PPT.pptx`
- 기준 정답 폴더: `저작물/5-1_매체+과학/5-1_매체+과학_7~8차시_PPT/`
- 이 폴더는 사용자가 교정한 `_new` 폴더를 원래 규칙명으로 바꾼 것이다.
- 이전 자동 산출물 `_old`는 비교군일 뿐이며 삭제되었고, 앞으로 참고 기준으로 쓰지 않는다.

파일명 분할:

- 1번 슬라이드: `학습주제.txt`
- 2~4번 슬라이드: `도입1.txt` ~ `도입3.txt`
- 5~10번 슬라이드: `활동_1-1.txt` ~ `활동_1-6.txt`
- 11~16번 슬라이드: `활동_2-1.txt` ~ `활동_2-6.txt`
- 17~23번 슬라이드: `활동_3-1.txt` ~ `활동_3-7.txt`
- 24번 슬라이드: `마무리1.txt`
- 25번 슬라이드: `수고.txt`

7~8차시 정답 코드의 주요 객체 수:

- `Image`: 115
- `Text`: 139
- `Title`: 66
- `StandardShapes`: 63
- `DoubleStateButton`: 44
- `AdvancedConnector`: 20
- `ShowAnswer`, `ResetButton`, `CompletionProgress`: 25개 페이지에 기본 포함

삭제된 이전 자동 산출물과 현재 정답 폴더의 핵심 차이:

- 삭제된 자동 산출물에는 25개 모든 페이지에 `width>950`, `height>650`인 큰 배경 이미지가 1개씩 들어갔다. 이는 정답 스타일이 아니다.
- 현재 정답 폴더에는 큰 배경 이미지가 0개다. 상단 띠, 캐릭터, 사진, 표본 사진, 장식처럼 필요한 부분만 개별 `Image`로 들어간다.
- 삭제된 자동 산출물에는 `DoubleStateButton`과 `AdvancedConnector`가 없었지만, 현재 정답 폴더에는 각각 44개, 20개가 들어간다.
- 현재 정답 폴더는 편집 가능한 텍스트가 `Text+Title` 기준 205개로, 삭제된 자동 산출물의 135개보다 훨씬 많다.
- 현재 정답 폴더는 총 용량도 더 작다. 큰 배경 이미지를 빼고 필요한 부분 이미지만 남겼기 때문이다.

7~8차시에서 따라야 할 대표 패턴:

- 활동 페이지 상단은 기존 정답과 같이 상단 띠 이미지와 `Title1`, `Title2`, `Title3`로 구성한다.
  - 상단 띠 이미지 예: `x=20`, `y=30`, `width=960`, `height=79.83`
  - 활동 라벨: `Title1`, `x=33.99`, `y=32`, `width=56.77`, `height=40`
  - 활동 번호: `Title2`, `x=42.45`, `y=50.01`, `width=40`, `height=60`
  - 활동 제목: `Title3`, `x=130`, `y=39`, `width=680`, `height=65`
- 활동 큰 질문은 `Text1` 계열로 `x=80`, `y=115`, `width=880`, `height=60`을 우선한다.
- 보조 질문은 `Text2` 계열로 `x=80`, `y=175`, `width=880`, `height=45~60`을 우선한다.
- 표형 페이지는 PPT의 표 배경을 이미지로 크게 넣지 않고, 표 셀을 `StandardShapes`, 표 안 문장을 `Text`, 정답 칸을 `DoubleStateButton`으로 나눈다.
  - 예: `활동_1-2.txt`는 표 셀 `StandardShapes`, 답 텍스트 6개, `DoubleStateButton` 6개, `AdvancedConnector` 1개로 구성된다.
- 빈칸형 정리 페이지는 답을 문장 안에 `&nbsp;` 여백과 함께 넣고, 빈칸 위치마다 별도 `DoubleStateButton`을 올린다.
  - 예: `마무리1.txt`는 `크기`, `자갈`, `모래`, `진흙` 빈칸에 `DoubleStateButton` 4개를 사용한다.
- `학습주제.txt`도 전체 배경 이미지가 아니라, 왼쪽 학습주제 카드/상단 제목 띠/활동 목록 텍스트를 개별 이미지와 텍스트로 분리한다.
- `수고.txt`는 기존 정답처럼 3개의 부분 이미지와 `Text` 1개 정도로 구성한다. 전체 화면 이미지 1개로 두지 않는다.

## 9~10차시 원고 적용 결과

- 원고: `원고/5-1_매체+과학/5-1_매체+과학_9~10차시_PPT.pptx`
- 출력 폴더: `저작물/5-1_매체+과학/5-1_매체+과학_9~10차시_PPT/`
- 이전 자동 산출물 `_old`는 비교 후 삭제했고, 사용자가 직접 저작툴에서 만든 `_new`를 원래 폴더명으로 변경했다.
- PPT 슬라이드 수: 29
- 기준 txt 수: 29
- 앞으로 9~10차시는 `저작물/5-1_매체+과학/5-1_매체+과학_9~10차시_PPT/`를 정답 기준으로 본다.

파일명 분할:

- 1번 슬라이드: `학습주제.txt`
- 2~4번 슬라이드: `도입1.txt` ~ `도입3.txt`
- 5~10번 슬라이드: `활동_1-1.txt` ~ `활동_1-6.txt`
- 11~19번 슬라이드: `활동_2-1.txt` ~ `활동_2-9.txt`
- 20~25번 슬라이드: `활동_3-1.txt` ~ `활동_3-6.txt`
- 26~28번 슬라이드: `마무리1.txt` ~ `마무리3.txt`
- 29번 슬라이드: `수고.txt`

9~10차시 정식 폴더 기준 주요 객체 수:

- `Image`: 148
- `Text`: 153
- `Title`: 76
- `StandardShapes`: 69
- `DoubleStateButton`: 38
- `AdvancedConnector`: 17
- `ShowAnswer`, `ResetButton`, `CompletionProgress`: 29개 페이지에 기본 포함
- `width>950`, `height>650`인 큰 배경 이미지: 0개

9~10차시 `old/new` 비교에서 확인한 차이:

- `_new`는 전체 용량이 약 54.6MB에서 17.5MB로 줄었다. 특히 `활동_1-2`, `도입1~3`, `활동_3-5`처럼 큰 이미지가 있던 페이지가 크게 줄었다.
- `_new`는 이미지 셀과 텍스트 셀이 각각 조금 더 많다. 즉 정답 저작은 큰 묶음을 더 작게 나누되, 이미지 자체는 더 적절한 크기로 압축한다.
- `_new`는 `DoubleStateButton` 38개, `AdvancedConnector` 17개로 `_old`보다 정답 표시 객체가 더 정확하다.
- `_old`의 `AdvancedConnector` 스크립트에는 `&amp;quot;`처럼 한 번 더 이스케이프된 따옴표가 많다. `_new`는 `&quot;` 형태라 실제 저작툴 저장 형식에 더 가깝다.
- `AdvancedConnector`는 `script` 속성 안에 `EVENTSTART Name:ShowAnswers`, `EVENTSTART Name:HideAnswers`, `EVENTSTART Source:CkImg*` 블록을 둔다.
- `ShowAnswers`에서는 대상 `CkImg*`를 `select()` 하고 배경을 비우며, `HideAnswers`에서는 `deselect()` 하고 배경을 `rgb(255, 255, 255)`로 되돌린다.
- `DoubleStateButton`은 `shape=clickStateButton2`, `answer=1`, `Image selected=...`, `Image=...`를 포함한다. 빈칸/정답 위치마다 별도 `CkImg*`를 둔다.
- 표형 페이지는 `StandardShapes`로 표 셀을 만들고, 셀 텍스트는 별도 `Text`, 정답 표시 영역은 `DoubleStateButton`으로 겹친다.
- 활동 페이지 공통 상단은 `Title1/Title2/Title3`, 질문 아이콘 이미지, 질문 `Text`를 유지한다.

9~10차시 `_new`에서 자주 쓰인 폰트/크기:

- 폰트: `SUIT-SemiBold` 127회, `SUIT-Medium` 75회, `TmoneyRoundWindExtraBold` 49회, `SUIT-Bold` 10회
- 크기: `fontSize=36` 58회, `34` 60회, `33` 42회, `25` 49회, `14` 37회

## qnote 뷰어 소스에서 확인한 런타임 규칙

참조 위치: `참조/qnote/QNote_viewer.js`

- qnote 뷰어는 저작 화면의 `mxGraphModel`을 직접 렌더링하는 코드라기보다, 최종 변환된 qnote `pages/main.xml` 묶음을 `icCreatePlayer(...).load2(...)`로 로드하는 플레이어다.
- `doStart(path)`가 `questionPath`를 받고, `loadQuestion([fileName])`에서 마지막 경로가 `main.xml`이 아니면 같은 폴더의 `main.xml`로 보정한다.
- 문항 로딩 시 공통 CSS `../qnote/core/css/main.xml`을 먼저 넣고, 그 뒤 문항별 `main.xml`을 배열로 넣어 `player.load2(questionUrl, 'MATH', '1', quesNum, true, true)`를 호출한다.
- 정답 보기 버튼은 `ps.getModule('Show_Answers1').sendEvent('ShowAnswers')`를 호출하고, 숨기기는 `HideAnswers`를 보낸다.
- 뷰어의 `getQuestionInfo()`는 `[id^=CkImg]`, `[id^=SmPop]`, `[id^=CkIcn]`가 있으면 정답 보기 버튼을 활성화할 수 있다고 본다. 따라서 정답 표시 영역의 `CkImg*` 명명은 중요하다.
- `ShowAnswer`, `ResetButton`, `CompletionProgress`는 각 페이지의 기본 기능 모듈로 계속 포함해야 한다.
- `pagecss`에는 수식 보정용 `MIRAENMATH`, `MIRAENSVGMATH`가 쓰일 수 있다. 수식 페이지는 이 값을 보존하는 편이 안전하다.

## 산출물과 구조 참조의 구분

- `저작물/**/*.txt`에 들어 있는 코드는 MakeX/draw.io 뷰어 창을 띄운 상태에서 `Ctrl+V` 하면 객체로 복원되는 최종 붙여넣기용 `mxGraphModel`이다.
- 따라서 새로 만들어야 하는 가장 중요한 산출물은 페이지별 txt 안의 붙여넣기 가능한 mx 코드다.
- 이 txt 코드가 있어야 원고 PPT 화면을 MakeX 콘텐츠 자체로 재구성할 수 있으므로, 분석 자료보다 최종 txt 생산이 우선이다.
- 다만 실제 서비스/런타임 구조를 이해할 때는 `참조/qnote`, 특정 문항의 `.qnote`, 또는 다운로드 폴더의 `pages/*.xml`을 함께 본다.
- qnote/XML 다운로드형태는 `textModule`, `imageModule`, `addonModule`처럼 저작툴 객체가 플레이어 모듈로 어떻게 해석되는지 보여 준다.
- mx 생성 시에는 원고 PPT 화면을 단순 복사하거나 전체 캡처하지 않고, qnote/XML 구조와 기존 txt 예시를 참고해 디자인적인 요소를 가미해 재구성한다.
- 즉 작업의 기준은 다음 순서다.
  - 원고 PPT: 만들 화면의 내용, 배치, 분위기, 디자인 원본
  - qnote/XML: 실제 서비스에서 쓰이는 모듈 구조와 상호작용 구조
  - 기존 txt: 뷰어에 붙여넣을 최종 mx 코드 형식과 스타일 예시
- 기능이 모호한 경우에는 임의로 복잡한 상호작용을 추측해 만들지 않는다.
- 명확히 필요한 정답 표시/버튼/연결 구조만 기존 qnote/XML 또는 정답 txt 패턴을 참고해 구현한다.
- 가장 중요한 실무 목표는 화면이 그럴듯하게 나오고 편집 가능한 객체가 확보되어, 사람이 저작툴에서 후속 수정하는 시간을 줄이는 것이다.

## qnote 링크 샘플 분석: q_297233

- 입력 링크 형태: `https://miraen.make-x.co.kr/?service=makex&...#Uhttps://.../q_297233.qnote`
- 실제 분석 대상은 URL fragment의 `#U` 뒤에 붙은 `.qnote` 직접 URL이다. 같은 형태의 링크를 받으면 `#U` 뒤 URL을 내려받으면 된다.
- 분석 파일: `tmp/q_297233.qnote`
- qnote 파일은 압축이 아니라 바로 읽을 수 있는 `<mxfile>` XML이었다.
- 메타: `host=miraen.make-x.co.kr`, `version=3`, `modified=2026-05-07T04:25:59.347Z`
- 페이지: diagram 1개, `pageWidth=1000`, `pageHeight=520`, `math=1`, `pagecss=MIRAENMATH|MIRAENSVGMATH`
- 객체 수: `Image` 4, `Title` 3, `Text` 3, `StandardShapes` 1, `DoubleStateButton` 1, `AdvancedConnector` 1, `ShowAnswer`/`ResetButton`/`CompletionProgress` 각 1
- `width=960`인 큰 이미지가 있지만 전체 슬라이드 캡처가 아니라 상단 활동 띠(`x=20`, `y=30`, `height=79.83`)이다. 전체 페이지 이미지 금지 규칙과 충돌하지 않는다.
- 이미지 구성:
  - 질문 아이콘 2개: `Image1` `x=40,y=125,w=30,h=40`, `Image2` `x=40,y=182.5,w=30,h=40`
  - 상단 활동 띠: `Image3` `x=20,y=30,w=960,h=79.83`
  - 발자국 사진: `Image4` `x=80,y=300,w=270.71,h=240`
- 활동 상단 Title 패턴은 기존 3~10차시 정답과 동일하다.
  - `Title1`: `활동`, `x=33.99`, `y=32`, `fontSize=20`, `fontColor=#FFFFFF`, `fontFamily=TmoneyRoundWindExtraBold`
  - `Title2`: `3`, `x=42.45`, `y=50.01`, `fontSize=32`, `fontColor=#FFFF33`, `fontFamily=TmoneyRoundWindExtraBold`
  - `Title3`: 활동 제목, `x=130`, `y=39`, `width=680`, `height=65`, `fontSize=33`, `fontFamily=SUIT-SemiBold`
- 질문 텍스트 패턴:
  - `Text1`: 큰 질문, `x=80`, `y=115`, `width=880`, `height=60`, `fontSize=36`, `fontFamily=SUIT-SemiBold`
  - `Text2`: 보조 질문, `x=80`, `y=180`, `width=880`, `height=90`, `fontSize=33`, `fontFamily=SUIT-Medium`
- 정답 영역 패턴:
  - 흰색 라운드 박스 `StdSh1`: `x=370`, `y=280`, `width=550`, `height=280`, `fillColor=#FFFFFF`, `strokeColor=#CCE5FF`, `strokeWidth=4`, `rounded=1`, `arcSize=68`
  - 파란 정답 `Text3`: `x=390`, `y=300`, `width=550`, `height=240`, `fontSize=34`, `fontColor=#0066CC`, `fontFamily=SUIT-Medium`
  - 정답 클릭 영역 `CkImg1`: `DoubleStateButton`, `x=385`, `y=300`, `width=520`, `height=240`, `answer=1`, `shape=clickStateButton2`
  - `AdCon1`은 `ShowAnswers`에서 `CkImg1.select()` 후 background를 비우고, `HideAnswers`에서 `deselect()` 후 background를 `rgb(255, 255, 255)`로 돌린다.
- 결론: qnote 링크 자체가 저작툴이 저장한 단일 페이지 mx 샘플로 쓸 수 있다. 이후 링크를 받으면 직접 qnote를 내려받아 객체 수, 좌표, 텍스트 스타일, 정답 버튼 스크립트를 추출해 새 mx 생성 기준에 반영한다.

## qnote 다운로드 폴더 분석: 참조/q_297233

- 위치: `참조/q_297233`
- 대응 페이지: `5-1_매체+과학_9~10차시_PPT/활동_3-6`
- 이 폴더는 붙여넣기용 `mxGraphModel`이 아니라 qnote 플레이어 실행용 다운로드 패키지다.
- 구성:
  - `metadata.xml`: 패키지 리소스 목록. `Image1.png`~`Image4.png`만 등록되어 있고, 버튼 이미지는 page XML의 addon 속성에서 직접 참조한다.
  - `q_297233.html`: 로컬 뷰어 셸. `doStart('q_297233/pages/main.xml')`로 시작한다.
  - `pages/main.xml`: interactiveContent 진입점. `q_297233.xml` 1페이지와 `Show_Answers`, `Completion_Progress`, `Variable_Storage`, `Controller_KR` addon을 선언한다.
  - `pages/q_297233.xml`: 실제 페이지 모듈 정의. `textModule`, `imageModule`, `addonModule`로 변환된 런타임 XML이다.
  - `resources/*.png`: mx의 image 셀과 DoubleStateButton 이미지를 파일로 분리한 결과다.
  - `data/images/thumbnail/preview/*.png`: 미리보기 캡처다. mx 생성 시 전체 슬라이드 이미지로 쓰면 안 되고, 육안 비교용으로만 사용한다.
- 런타임 페이지 크기:
  - `pages/q_297233.xml`: default layout `width=1000`, `height=590`
  - `tmp/q_297233.qnote`의 mxfile에는 `pageWidth=1000`, `pageHeight=520`로 들어 있으나, 실제 객체는 `y+height=560`까지 간다. qnote 패키지에서는 footer/플레이어 여백을 포함해 590으로 잡는 것으로 보인다.
- `저작물/5-1_매체+과학/5-1_매체+과학_9~10차시_PPT/활동_3-6.txt`와 비교:
  - 같은 내용과 좌표의 페이지다.
  - 저작물 txt는 URL-encoded `<mxGraphModel><root>...` 붙여넣기용이며 id가 `2`, `3`, `Image5`처럼 재정렬되어 있다.
  - qnote 패키지는 런타임 모듈 id가 `Text1`, `Image1`, `StdSh1`, `CkImg1`, `AdCon1`처럼 원래 역할 이름을 유지한다.
- 런타임 모듈 대응:
  - `textModule Text1` -> 큰 질문 Text, `x=80`, `y=115`, `w=880`, `h=60`
  - `imageModule Image1`, `Image2` -> 질문 아이콘 2개
  - `textModule Text2` -> 보조 질문, `x=80`, `y=180`, `w=880`, `h=90`
  - `imageModule Image3` -> 상단 활동 띠, `x=20`, `y=30`, `w=960`, `h=79`
  - `textModule Title1`, `Title2`, `Title3` -> 활동 라벨/번호/제목
  - `imageModule Image4` -> 발자국 사진, `x=80`, `y=300`, `w=270`, `h=240`
  - `addonModule Standard_Shapes StdSh1` -> 흰 정답 박스, `x=368`, `y=278`, `w=554`, `h=284`
  - `textModule Text3` -> 파란 정답 설명, `x=390`, `y=300`, `w=550`, `h=240`
  - `addonModule Double_State_Button CkImg1` -> 정답 공개 영역, `x=385`, `y=300`, `w=520`, `h=240`
  - `addonModule Advanced_Connector AdCon1` -> `ShowAnswers`/`HideAnswers`/`CkImg1` 클릭 이벤트 제어
- 리소스 원본 크기:
  - `Image1.png`: 80x100, mx 표시 30x40
  - `Image2.png`: 176x220, mx 표시 30x40
  - `Image3.png`: 1924x160, mx 표시 960x79.83
  - `Image4.png`: 476x422, mx 표시 270.71x240
  - `CkImg1_DoubleStateButton_Image.png`: 44x45 체크 아이콘
  - `CkImg1_DoubleStateButton_Imageselected.png`: 1x1 투명/빈 선택 이미지
- 활용 결론:
  - qnote 다운로드 폴더는 “최종 서비스용 변환 결과”라서 mx 생성 시 매우 좋은 참조 자료다.
  - 새 mx를 만들 때 이 폴더만 있다면 `pages/q_*.xml`의 모듈 좌표/텍스트/스타일을 mxCell로 되돌리고, `resources/*.png`를 base64 `shape=image`로 넣으면 된다.
  - 단, `thumbnail/preview` 캡처 이미지는 전체 슬라이드 이미지이므로 mx 객체로 넣지 않는다.

## qnote 세트 분석: 5-1_매체+창체(진로)_1차시_SB

- 원고: `참조/5-1_매체+창체(진로)_1차시_SB.pptx`
- 다운로드 추출 폴더: `참조/5-1_매체+창체(진로)_1차시_SB/`
- PPT 슬라이드 수: 20
- PPT media 수: 59
- PPT 슬라이드 크기: `cx=9906000`, `cy=6858000`, `type=A4`
- qnote 폴더 수: 20 (`q_297410`~`q_297429`)
- 대응: PPT 1~20번 슬라이드가 q 폴더 20개와 순서대로 1:1 대응한다.
- 이 세트에는 아직 최종 붙여넣기용 txt가 아니라 qnote 플레이어 실행용 XML/PNG 패키지만 있다. txt를 만들려면 `pages/q_*.xml`의 런타임 모듈을 mxCell로 되돌려야 한다.
- qnote 페이지는 폭 `1000` 기준이고, 높이는 페이지 내용에 따라 다르다. 확인 범위는 `490~854`다.

페이지 대응:

| PPT | q 폴더 | 유형/내용 | qnote 크기 | 특징 |
| --- | --- | --- | --- | --- |
| 1 | `q_297410` | 학습 주제 | 1000x540 | 캐릭터+구름 카드+차시 흐름 목록 |
| 2 | `q_297411` | 도입 질문 1 | 1000x520 | 초등학생 장래 희망 1위 질문 |
| 3 | `q_297412` | 도입 질문 2 | 1000x520 | 순위 정보 검색 방법 질문 |
| 4 | `q_297413` | 도입 영상 | 1000x550 | `External_Link_Button`, 유튜브 링크 |
| 5 | `q_297414` | 활동 1 질문 | 1000x635 | 필요한 정보 검색 매체 질문 |
| 6 | `q_297415` | 활동 1 설명 | 1000x490 | "매체란 무엇일까요?" |
| 7 | `q_297416` | 활동 1 개념 | 1000x691 | 매체 뜻 정리 |
| 8 | `q_297417` | 활동 1 개념 | 1000x550 | 매체 자료 뜻 정리 |
| 9 | `q_297418` | 활동 1 만화 | 1000x854 | 만화 읽기, 큰 시각 묶음 |
| 10 | `q_297419` | 활동 1 문답 | 1000x555 | 정답 박스 2개, DSB 2개 |
| 11 | `q_297420` | 활동 1 경험 | 1000x615 | 정답 박스 2개, DSB 2개 |
| 12 | `q_297421` | 활동 2 그림 | 1000x725 | (가)~(라) 그림 설명 |
| 13 | `q_297422` | 활동 2 표 | 1000x630 | 표 셀 12개, DSB 4개 |
| 14 | `q_297423` | 활동 2 표 | 1000x630 | 표 셀 12개, DSB 4개 |
| 15 | `q_297424` | 활동 2 질문 | 1000x511 | 신뢰할 수 있는 정보 검색 질문 |
| 16 | `q_297425` | 활동 2 설명 | 1000x511 | 공식 기관 누리집 활용 |
| 17 | `q_297426` | 활동 3 정리 | 1000x590 | 중심 카드+4개 답 영역, DSB 4개 |
| 18 | `q_297427` | 활동 3 말하기 | 1000x610 | 말하기 틀, DSB 1개 |
| 19 | `q_297428` | 마무리 | 1000x645 | 큰 정리 박스 2개, DSB 2개 |
| 20 | `q_297429` | 수고 | 1000x513 | 이미지 3개+텍스트 1개 중심 |

전체 런타임 모듈 수:

- `textModule`: 158
- `imageModule`: 104
- `Standard_Shapes`: 44
- `Double_State_Button`: 19
- `Advanced_Connector`: 7
- `External_Link_Button`: 1
- `Show_Answers`, `buttonModule`, `Completion_Progress`: 각각 21개. `q_297429`에 기본 기능 모듈이 중복으로 들어 있어 20개가 아니라 21개다.

텍스트 스타일 집계:

- 폰트: `SUIT-SemiBold` 71, `SUIT-Medium` 47, `TmoneyRoundWindExtraBold` 33, `SUIT-Bold` 7
- 주요 크기: `36` 14, `34` 20, `33` 23, `32` 21, `28` 22, `20` 14, `16` 14
- 주요 색: `#000000` 64, `#0066CC` 28, `#FFFFFF` 15, `#808080` 15, `#FFFF33` 14

도형 스타일 집계:

- 표 셀형: `fillColor=#EBF7FF` 머리글, `#FFFFFF` 본문, `strokeColor=#DEEBF4`, `strokeWidth=2`, `ArcSize=25`
- 정답/응답 박스형: `fillColor=#FFFFFF`, `strokeColor=#CCE5FF`, `strokeWidth=4`, `ArcSize=68`
- 활동 3 중심/라벨형: `#99CCFF`, `#CCE5FF`, `#A9BED4`, `ArcSize=68~70`

디자인/구조 결론:

- 학습주제 페이지는 전체 캡처가 아니라 큰 캐릭터/구름 이미지를 개별 이미지로 두고, 활동 목록은 텍스트와 작은 아이콘/구분선 이미지로 나눈다.
- 도입/활동 페이지는 상단 띠 이미지와 `Title1/Title2/Title3`, 교과서 쪽수 텍스트, 질문 아이콘 이미지, 질문 텍스트를 반복한다.
- 표형 페이지는 PPT 표를 큰 이미지로 넣지 않고 `Standard_Shapes` 셀과 `Text`를 조합한다. 정답이 필요한 칸에는 `Double_State_Button`을 덮는다.
- 정답이 있는 문답/마무리 페이지는 먼저 파란 답 텍스트를 배치하고, 그 위에 흰 배경의 `Double_State_Button`을 얹어 보이기/숨기기를 구현한다.
- `Advanced_Connector`는 정답 버튼이 있는 페이지에서만 의미 있게 사용한다. 기능이 모호한 일반 설명 페이지에서는 기본 `Show_Answers`/`ResetButton`/`CompletionProgress`만 있고 별도 추정 기능은 없다.
- `thumbnail/preview/*.png`는 전체 화면 미리보기라서 mx 산출물에는 넣지 않고, 원고와 qnote 결과의 시각 비교용으로만 사용한다.
- 이 세트는 "PPT 원고를 디자인적으로 다듬어 qnote 구조로 구현한 결과"를 보여 주는 좋은 기준이다. 이후 같은 유형은 화면 재현을 우선하고, 기능은 XML에 명확히 있는 DSB/AdvancedConnector/ExternalLink만 반영한다.

## 공통 출력 형식

최종 출력은 MakeX 뷰어에 바로 붙여넣을 수 있게 URL-encoded `mxGraphModel`을 우선한다.

기본 구조:

```xml
<mxGraphModel>
  <root>
    <mxCell id="0"/>
    <mxCell id="1" parent="0"/>
    ...
  </root>
</mxGraphModel>
```

## 공통 객체 타입

샘플에서 자주 쓰이는 타입:

- `Text`: 본문, 질문, 설명, 목록, 라벨
- `Title`: 상단 활동 라벨, 활동 번호, 큰 제목
- `Image`: 사진, 캐릭터, 복잡한 장식/아이콘, 상단 띠 이미지
- `StandardShapes`: 흰색 박스, 테두리 박스, 카드형 영역
- `DoubleStateButton`: 클릭/정답 표시 영역
- `AdvancedConnector`: 정답 보이기/숨기기 스크립트 연결
- `ShowAnswer`, `ResetButton`, `CompletionProgress`: 페이지 하단/기능용 기본 컴포넌트
- 일부 페이지에는 `ExternalLink`가 있다.

## 좌표/화면 스케일

샘플은 대체로 1000px 폭 기준으로 배치되어 있다.

- 상단 제목 영역: `x=20~210`, `y=30`, `width=760~960`, `height=80` 근처
- 활동 라벨/번호: 좌측 상단, `x=34~130`, `y=32~104`
- 큰 본문/질문: `x=80~130`, `y=115~210`, `width=680~880`
- 중앙 카드/응답 박스: `x=42~108`, `y=190~450`, `width=800~916`
- 목록 텍스트: 글머리표 `-`를 별도 `Text` 셀로 분리하는 경우가 많다.

## 텍스트 스타일

한국어 텍스트 기본값:

```txt
text;html=1;langAttribute=ko-KR;strokeColor=none;fillColor=none;
spacing=2;fontStyle=0;verticalAlign=middle;whiteSpace=wrap;
rounded=0;isActivity=0;autosize=0;allowArrows=0;connectable=0;
shape=text;
```

자주 쓰는 폰트:

- 본문/질문: `SUIT-Medium`, `SUIT-SemiBold`
- 상단 활동 라벨/번호: `TmoneyRoundWindExtraBold`

자주 쓰는 크기:

- 큰 질문/안내: `fontSize=36`
- 상단 제목: `fontSize=33`
- 본문/목록: `fontSize=34`
- 활동 라벨: `fontSize=20`
- 활동 번호: `fontSize=32`

자주 쓰는 색:

- 기본 본문: `#000000`
- 파란 본문/답변: `#0066CC`
- 활동 라벨/강조: `#3399FF`, `#FFFFFF`, `#FFFF33`

## 도형 스타일

흰색 라운드 카드/응답 박스 예:

```txt
rSize=0;fillColor=#FFFFFF;strokeColor=#CCE5FF;strokeWidth=4;
absoluteArcSize=1;arcSize=68;shape=standardShape;rounded=1;
allowArrows=0;connectable=0;container=0;
```

텍스트와 도형은 가능한 한 편집 가능한 개별 mxCell로 만든다.

## 이미지 사용 규칙

허용:

- 사진 1장
- 캐릭터 1개
- 복잡한 아이콘 1개
- 상단 띠/장식처럼 기존 샘플에서 이미지로 쓰인 개별 요소

금지:

- 슬라이드 전체를 캡처해서 `Image` 셀 하나로 넣기

## 인터랙션 패턴

정답 확인형 페이지는 보통 다음 구성을 포함한다.

- 정답 영역 또는 클릭 영역: `DoubleStateButton`
- 정답 표시 스크립트: `AdvancedConnector`
- 기능 컴포넌트: `ShowAnswer`, `ResetButton`, `CompletionProgress`

`AdvancedConnector`는 `ShowAnswers`, `HideAnswers`, 각 `CkImg*` 클릭 이벤트에서 `select()`, `deselect()`, background 변경을 수행한다.

## 새 PPT 변환 시 적용 기준

1. 새 PPT의 슬라이드 수와 텍스트를 먼저 추출한다.
2. 기존 27개 저작물 중 가장 비슷한 페이지 유형을 템플릿으로 삼는다.
3. `저작물/<과목 또는 단원 폴더>/<원고 파일명에서 확장자 제거>/` 폴더를 만든다.
4. 텍스트, 도형, 사진/삽화를 객체 단위로 분리한다.
5. 제목/본문은 편집 가능한 `Text` 또는 `Title`로 만든다.
6. 카드/박스/선은 `StandardShapes` 등 도형으로 만든다.
7. 사진/복잡한 삽화만 `Image`로 둔다.
8. 필요하면 정답 표시형 페이지에는 `DoubleStateButton`, `AdvancedConnector`, `ShowAnswer`, `ResetButton`, `CompletionProgress`를 함께 구성한다.
9. 최종 파일은 기존 샘플처럼 URL-encoded `mxGraphModel` txt로 저장한다.

## 11차시 `new`/`old` 비교 결과

- 원고: `원고/5-1_매체+과학/5-1_매체+과학_11차시_PPT.pptx`
- 정답 기준 폴더: `저작물/5-1_매체+과학/5-1_매체+과학_11차시_PPT_new/`
- 비교 대상 자동 산출물: `저작물/5-1_매체+과학/5-1_매체+과학_11차시_PPT_old/`
- 파일 수: 양쪽 모두 20개

전체 집계:

- `_new`: 18.43MB, `mxCell` 459개, `Text+Title` 147개, `Image` 120개, `StandardShapes` 51개, `DoubleStateButton` 29개, `AdvancedConnector` 12개
- `_old`: 45.35MB, `mxCell` 362개, `Text+Title` 115개, `Image` 96개, `StandardShapes` 51개, `DoubleStateButton` 0개, `AdvancedConnector` 0개
- `_old`는 XML 파싱은 되지만 정답 공개/숨김 기능 셀이 전부 빠져 있어서 실제 저작 코드 구조와 다르다.

가장 큰 구조 차이:

- `_new` 활동 페이지는 공통 상단을 `Image` 띠 + `Title` 3개로 구성한다.
  - `활동`: `x=33.99`, `y=32`, `fontSize=20`, `fontColor=#FFFFFF`, `fontFamily=TmoneyRoundWindExtraBold`
  - 활동 번호: `x=42.45`, `y=50.01`, `fontSize=32`, `fontColor=#FFFF33`, `fontFamily=TmoneyRoundWindExtraBold`
  - 활동 제목: `x=130`, `y=39`, `width=680`, `height=65`, `fontSize=33`, `fontFamily=SUIT-SemiBold`
- `_old`는 활동 페이지의 `활동` 라벨과 번호를 대부분 만들지 못하고, 활동 제목 `Title` 1개만 둔다. 그래서 상단이 실제 저작물보다 아래쪽/오른쪽으로 밀린다.
- `_new`의 큰 질문은 대체로 `x=80`, `y=115`, `width=880`, `height=60`, `fontSize=36`, `fontFamily=SUIT-SemiBold`이다.
- `_old`는 PPT 원본 좌표를 그대로 환산해 `x≈163`, `y≈181`, `fontSize=32`로 들어가므로 질문 영역이 정답 대비 오른쪽으로 약 80px, 아래로 약 65px 밀린다.

폰트/색상 차이:

- `_new` 주요 크기: `fontSize=34` 66개, `33` 23개, `32` 23개, `36` 18개, `20` 14개
- `_old` 주요 크기: `fontSize=28` 56개, `32` 43개
- `_new`는 본문/카드 텍스트에 `34`, 큰 질문에 `36`, 활동 제목에 `33`을 많이 쓴다.
- `_old`는 카드/답변 텍스트를 `28`로 작게 만들어 정답보다 작고 느슨해 보인다.
- `_new`의 정답 파란색(`#0066CC`)은 주로 답변 텍스트에만 쓰인다.
- `_old`는 왼쪽 지시 문장까지 파란색으로 잡는 경우가 있어 색상 의미가 틀어진다.

정답 표시 패턴:

- `_new`의 정답형 페이지는 파란 정답 텍스트 위에 `DoubleStateButton`을 겹치고, `AdvancedConnector` 1개가 여러 `CkImg*`를 제어한다.
- 예: `활동_2-3.txt`
  - 답변 3개: `Text` `x=660`, `y=195/382.5/607.5`, `fontSize=34`, `fontColor=#0066CC`
  - 클릭 영역 3개: `CkImg2`, `CkImg1`, `CkImg3` `DoubleStateButton`
  - `AdCon1`은 `ShowAnswers`에서 `CkImg*.select()`와 background 해제를 수행하고, `HideAnswers`에서 `deselect()`와 흰 배경 복원을 수행한다.
- 예: `마무리1.txt`
  - 빈칸 정답 `생김새`, `생활 모습`, `환경` 위에 각각 `DoubleStateButton` 3개를 둔다.
- 앞으로 11차시처럼 관찰/추리 답이 있는 페이지는 기능이 모호하지 않은 한 `_new`의 `DoubleStateButton + AdvancedConnector` 패턴을 따라야 한다.

좌표 템플릿 차이:

- `_new`의 기본 좌상단 기준은 `x=20/80`, `y=30/115`이다.
- `_old`는 PPT A4 좌표를 폭 1000으로 단순 환산해 `x≈111~163`, `y≈75~181` 기준이 되어 전체가 오른쪽/아래로 밀린다.
- 따라서 PPT 좌표 직접 변환보다 기존 정답 템플릿 좌표를 우선해야 한다.
- 활동 2 카드형 페이지의 `_new` 표준 배치:
  - 화석 이미지: `x=40`, `y≈184`, `width=242`, `height≈162`
  - 왼쪽 지시 박스: `x=300`, `width=320`
  - 오른쪽 답변 박스: `x=640`, `width=320`
  - 답변 텍스트/버튼: `x=650~660`, `width=300~320`
  - 세 행 y 기준: `185`, `375`, `600`

결론:

- 11차시 이후 변환에서는 `old` 방식처럼 PPT 내부 객체를 기계적으로 환산하면 안 된다.
- 먼저 동일 유형의 정답 txt에서 상단 헤더, 질문 위치, 카드/표 좌표, 정답 버튼 구조를 가져오고, PPT는 내용과 이미지 원본을 채우는 자료로 써야 한다.
- `_new`는 사용자가 직접 저작한 기준 코드이므로 이후 11차시 계열의 우선 참조 폴더로 사용한다.

## 12~13차시 변환 기록

- 원고: `원고/5-1_매체+과학/5-1_매체+과학_12~13차시_PPT.pptx`
- 산출 폴더: `저작물/5-1_매체+과학/5-1_매체+과학_12~13차시_PPT/`
- 변환 스크립트: `tools/convert_ppt_to_mx_12_13.ps1`
- 슬라이드 수: 18
- 출력 txt 수: 18

페이지 매핑:

- 1: `학습주제.txt`
- 2~3: `도입1.txt`~`도입2.txt`
- 4~8: `활동_1-1.txt`~`활동_1-5.txt`
- 9~12: `활동_2-1.txt`~`활동_2-4.txt`
- 13~16: `활동_3-1.txt`~`활동_3-4.txt`
- 17: `마무리1.txt`
- 18: `수고.txt`

적용 기준:

- 11차시 `new/old` 비교에서 확인한 좌표 밀림을 줄이기 위해 PPT 원본 좌표를 그대로 쓰지 않고, 본문 객체는 대체로 `x-83`, `y-65` 보정을 적용했다.
- 상단 헤더, 활동 라벨, 질문 아이콘은 기존 정답 템플릿 이미지를 재사용했다.
- `학습주제.txt`와 `수고.txt`는 기존 과학 차시 정답 템플릿 구조를 우선 사용했다.
- 예시 답변/정리 문장 중 정답 공개 성격이 있는 영역에는 `DoubleStateButton`과 `AdvancedConnector`를 일부 적용했다.
- 검증 결과: 18개 txt 모두 URL 디코딩 후 XML 파싱 성공, `width>990` 및 `height>680`인 전체 슬라이드 이미지 0개, `DoubleStateButton` 16개, `AdvancedConnector` 7개.

## 12~13차시 `new`/`old` 비교 결과

- 정답 기준 폴더: `저작물/5-1_매체+과학/5-1_매체+과학_12~13차시_PPT_new/`
- 비교 대상 자동 산출물: `저작물/5-1_매체+과학/5-1_매체+과학_12~13차시_PPT_old/`
- 파일 수: 양쪽 모두 18개

전체 집계:

- `_new`: 9.85MB, `mxCell` 461개, `Text+Title` 175개, `Image` 93개, `StandardShapes` 66개, `DoubleStateButton` 27개, `AdvancedConnector` 8개
- `_old`: 8.39MB, `mxCell` 377개, `Text+Title` 139개, `Image` 83개, `StandardShapes` 42개, `DoubleStateButton` 16개, `AdvancedConnector` 7개
- 양쪽 모두 전체 슬라이드 크기의 단일 이미지(`width>990`, `height>680`)는 0개지만, `_old`는 일부 표/안내 영역을 큰 묶음 이미지로 남기거나 텍스트를 큰 덩어리로 합쳐 실제 저작 코드와 다르다.

주요 차이:

- `_new`는 `#0066CC` 파란 텍스트가 56개이고 `_old`는 20개다. 12~13차시는 예시 답변/정리/공유 의견처럼 정답 공개 성격의 텍스트가 많으므로, 파란 답변 텍스트를 더 적극적으로 분리해야 한다.
- `_new`는 `SUIT-Medium` 84개, `SUIT-SemiBold` 58개로 `_old`보다 편집 가능한 텍스트 수가 많다.
- `_new`는 제목/상단 헤더 좌표는 `_old`와 비슷하지만, 본문 표와 카드 영역은 템플릿 좌표로 재구성한다. 단순 PPT 좌표 보정만으로는 맞지 않는다.

대표 페이지별 차이:

- `도입2.txt`
  - `_new`는 `화석 연구자의 인터뷰 영상을 살펴봅시다.`를 큰 질문 위치에 두고, `만약 이 희귀한 화석들을...` 질문을 보조 질문으로 유지한다.
  - `_new`는 세 개의 예상 답변을 `-` 글머리표와 문장 `Text`로 분리하고, 큰 `DoubleStateButton` 1개와 `AdvancedConnector`를 둔다.
  - `_old`는 세 답변을 하나의 긴 텍스트 박스에 합쳐 놓고 정답 버튼이 없다.
- `활동_1-1.txt`
  - `_new`는 검색 안내 표를 `StandardShapes` 10개와 `Text` 10개 이상으로 다시 만든다.
  - `_old`는 표를 거의 만들지 못하고 검색 안내 말풍선/캐릭터 위주로 남긴다.
  - 검색 안내 표형 페이지는 PPT 표를 읽어서 MakeX 표 객체로 재구성해야 한다.
- `활동_1-4.txt`
  - `_new`는 계획표를 `x=40/280/540`, `y=240/330/420/510/600` 기준의 카드형 표로 정렬한다.
  - `_new`는 `소개할 화석`, `화석의 이름`, `발견된 장소와 시대`, `당시 환경`, `화석의 가치` 등 답 영역에 `DoubleStateButton` 5개를 둔다.
  - `_old`는 PPT 좌표를 보정한 표라 행 간격과 위치가 정답보다 위쪽으로 몰리고 버튼도 4개만 들어간다.
- `활동_2-4.txt`
  - `_new`는 O/X 점검표를 `StandardShapes` 15개와 `DoubleStateButton` 9개로 재구성한다.
  - `_old`는 표 배경을 좌우 큰 이미지 2개로 두고, 각 행에 답변 버튼 1개씩만 둔다.
  - O/X 점검표는 행마다 O, X, 설명 영역을 각각 선택/정답 영역으로 나누는 편이 정답 코드에 가깝다.
- `활동_3-1.txt`
  - `_new`는 왼쪽 예시 자료 이미지와 오른쪽 예시 카드 3개를 분리한다.
  - `_old`는 오른쪽 큰 안내 이미지/도형과 텍스트가 겹치는 구조라 실제 화면이 틀어진다.
- `마무리1.txt`
  - `_new`는 두 정리 박스를 `StandardShapes` 2개로 만들고, 문장을 글머리표 단위의 여러 `Text`로 분리한다.
  - `_new`는 두 정리 영역 각각에 `DoubleStateButton`을 둔다.
  - `_old`는 첫 번째 정리 문장을 하나의 큰 텍스트 박스로 합치고, 두 번째 영역에만 버튼을 둔다.

향후 적용 결론:

- 12~13차시 계열은 “PPT 객체 추출 + 좌표 보정”이 아니라, 정답 템플릿 레이아웃으로 재저작해야 한다.
- 특히 검색 안내 표, 계획표, O/X 점검표, 마무리 정리 박스는 PPT에 있는 묶음 이미지/텍스트를 그대로 가져오지 말고 `StandardShapes + Text + DoubleStateButton + AdvancedConnector`로 다시 구성한다.
- 글머리표 목록은 긴 텍스트 하나로 합치지 말고 `-` 또는 문장 단위 `Text`로 분리한다.
- `_new`를 12~13차시의 우선 참조 폴더로 사용하고, `_old`는 비교용으로만 둔다.

