# MakeX / mx 변환 작업 정의서

이 문서는 Codex AI가 프로젝트를 열 때 항상 먼저 읽어야 하는 작업 기준 문서입니다.  
이 프로젝트에서 `MakeX`, `makex`, `mx`는 모두 같은 의미로 사용합니다.

---

## 1. 프로젝트 폴더 구조

현재 프로젝트는 보통 다음 구조를 가집니다.

```txt
프로젝트/
├─ 원고/
│  └─ <과목 또는 단원 폴더>/
│     └─ *.pptx
├─ 저작물/
│  └─ <과목 또는 단원 폴더>/
│     └─ <원고 파일명에서 확장자 제거>/
│        └─ 슬라이드별 mx 코드 또는 txt 파일들
└─ MAKEX_MX_GUIDE.md
```

과거에는 `원고/`와 `저작물/` 바로 아래에 원고/산출 폴더가 놓인 평면 구조도 사용했지만, 앞으로는 과목별 폴더를 우선한다.

예:

```txt
원고/5-1_매체+과학/5-1_매체+과학_3~4차시_PPT.pptx
저작물/5-1_매체+과학/5-1_매체+과학_3~4차시_PPT/
```

다른 과목도 같은 규칙을 따른다.

### 원고 폴더

`원고` 폴더에는 과목별 하위 폴더가 있고, 그 안에 원본 PPT 파일이 들어 있습니다.

이 PPT는 변환의 원본입니다.  
슬라이드의 제목, 본문, 이미지, 도형, 말풍선, 표, 카드, 아이콘, 캐릭터, 배경 등을 분석해야 합니다.

### 저작물 폴더

`저작물` 폴더에는 `원고`와 같은 과목별 하위 폴더를 만들고, 그 안에 원고별 하위 폴더를 만든다. 원고별 하위 폴더명은 원고 PPT 파일명에서 `.pptx` 확장자만 제거한 이름을 그대로 사용한다.

예:

```txt
원고/5-1_매체+과학/5-1_매체+과학_3~4차시_PPT.pptx
저작물/5-1_매체+과학/5-1_매체+과학_3~4차시_PPT/
```

각 원고별 하위 폴더에는 해당 PPT 슬라이드들을 draw.io 기반 MakeX 저작툴의 페이지로 쪼갠 뒤,  
저작물 뷰어에서 각 페이지 객체를 선택하고 `Ctrl + C`로 복사해 긁어온 코드들이 들어 있습니다.

이 코드들은 다시 같은 뷰어에서 `Ctrl + V` 하면 저작물 객체로 복원됩니다.

즉, `저작물` 폴더의 파일들은 단순 참고 텍스트가 아니라  
**PPT 슬라이드가 MakeX/draw.io 객체로 변환된 정답 예시 데이터**입니다.

---

## 2. MakeX / mx 의 의미

이 프로젝트에서 다음 표현은 모두 같은 뜻입니다.

```txt
MakeX
makex
mx
```

의미는 다음과 같습니다.

```txt
draw.io / diagrams.net 에서 사용할 수 있는 mxGraphModel 기반 XML 코드
```

사용자가 “mx로 뽑아줘”, “makex 해줘”, “MakeX 코드로 만들어줘”라고 하면  
React, HTML, SVG, 일반 XML, 이미지 파일을 만들라는 뜻이 아닙니다.

반드시 draw.io / diagrams.net / MakeX 뷰어가 이해할 수 있는  
`mxGraphModel` 구조의 코드를 만들어야 합니다.

---

## 3. 기준 출력 형태

기본 출력은 아래 구조를 따릅니다.

```xml
<mxGraphModel>
  <root>
    <mxCell id="0"/>
    <mxCell id="1" parent="0"/>
    ...
  </root>
</mxGraphModel>
```

실제 저작물 폴더의 샘플은 URL 인코딩된 형태일 수 있습니다.

```txt
%3CmxGraphModel%3E%3Croot%3E%3CmxCell%20id%3D%220%22%2F%3E...
```

둘 다 같은 의미입니다.  
다만 MakeX 뷰어에 붙여넣을 목적이면 기존 샘플과 동일하게 URL-encoded `<mxGraphModel>` 형태를 우선합니다.

---

## 4. 기존 저작물 코드의 생성 방식

`저작물` 폴더 안의 코드들은 다음 방식으로 만들어진 것으로 봅니다.

1. PPT 슬라이드를 MakeX 저작툴 또는 draw.io 기반 뷰어에서 페이지 단위로 엽니다.
2. 뷰어 화면에 보이는 객체들을 선택 상태로 만듭니다.
3. `Ctrl + C`로 복사합니다.
4. 클립보드에 들어간 `mxGraphModel` 코드를 텍스트로 저장합니다.
5. 이 코드는 다시 뷰어에서 `Ctrl + V` 하면 저작물 객체로 복원됩니다.

따라서 변환 결과는 “비슷하게 보이는 이미지”가 아니라  
**뷰어에서 객체로 다시 붙여넣을 수 있는 mx 코드**여야 합니다.

---

## 5. 가장 중요한 금지 사항

### 슬라이드 전체를 하나의 이미지로 변환하는 행위는 절대 금지

아래 방식은 금지합니다.

```txt
PPT 슬라이드 전체를 캡처
→ base64 이미지 하나로 변환
→ shape=image mxCell 하나로 출력
```

금지 예시:

```xml
<mxCell
  id="Image1"
  value=""
  style="shape=image;image=data:image/png,..."
  vertex="1"
  parent="1">
  ...
</mxCell>
```

위 방식이 “슬라이드 전체 화면”을 하나의 이미지로 넣는 경우라면 절대 사용하면 안 됩니다.

이 프로젝트의 mx 변환은 전체 페이지 캡처가 아닙니다.  
반드시 화면의 구성 요소를 객체 단위로 분리해야 합니다.

---

## 6. 올바른 변환 원칙

슬라이드는 가능한 한 다음처럼 객체별로 분리합니다.

| PPT/화면 요소            | mx 변환 방식                                   |
| ------------------------ | ---------------------------------------------- |
| 제목                     | 편집 가능한 `Text` mxCell                      |
| 본문                     | 편집 가능한 `Text` mxCell                      |
| 활동 번호 / 라벨         | Text + 원/라운드 도형                          |
| 말풍선                   | rounded rectangle, triangle, line 등 개별 도형 |
| 카드 프레임              | rectangle / rounded rectangle                  |
| 선 / 구분선              | edge mxCell 또는 shape=line                    |
| 표                       | 선과 텍스트 셀의 조합                          |
| 단순 아이콘              | 가능하면 도형으로 재구성                       |
| 복잡한 아이콘            | 개별 `shape=image` mxCell 허용                 |
| 사진                     | 개별 `shape=image` mxCell 허용                 |
| 캐릭터 / 복잡한 일러스트 | 개별 `shape=image` mxCell 허용                 |
| 배경 격자 / 패턴         | 가능한 한 도형 또는 반복 선으로 재구성         |

핵심은 다음입니다.

```txt
전체 슬라이드 이미지 1개는 금지
실제 사진/캐릭터/복잡한 삽화만 개별 이미지 셀 허용
텍스트와 도형은 최대한 편집 가능한 mxCell로 분리
```

다만 실제 정식 저작툴 결과에서는 PPT의 모든 원본 객체를 기계적으로 1:1 변환하지 않는다.  
검색 화면, 캐릭터, 말풍선, 복잡한 카드 묶음, 화면 일부 캡처처럼 편집 필요성이 낮고 시각 복원이 중요한 요소는 개별 `Image` 객체로 둘 수 있다.  
반대로 상단 제목, 핵심 질문, 학습자가 확인하거나 수정해야 하는 답변 텍스트, 정답 표시용 문장은 `Text`/`Title` 객체로 유지한다.

즉, 올바른 기준은 다음에 가깝다.

```txt
편집/정답/재사용 가치가 높은 텍스트 = Text 또는 Title
시각 복원이 중요한 복잡한 묶음 = 개별 Image
응답 박스/선택 영역 = StandardShapes + DoubleStateButton + AdvancedConnector
전체 슬라이드 이미지 1개 = 금지
```

빈칸, 표, O/X 퀴즈처럼 정답 표시가 중요한 페이지는 더 세밀하게 나눈다.

```txt
표의 행/열 배경 = StandardShapes
표 제목/행 제목 = Text
정답 문장 = 파란 Text
빈칸 정답 1개 = DoubleStateButton 1개
큰 정리 박스 전체 공개 = 큰 DoubleStateButton 1개
여러 정답을 동시에 보이기/숨기기 = AdvancedConnector 1개에서 여러 CkImg* 제어
```

빈칸 정답 텍스트는 기존 정답 코드처럼 다음 형태를 자주 사용한다.

```txt
(&nbsp; &nbsp;정답&nbsp; &nbsp;)
```

비교표나 정리표의 목록은 글머리표 `-` 또는 `•`를 문장과 별도 `Text` 셀로 분리할 수 있다.

---

## 7. 텍스트 셀 스타일 기준

기존 저작물 샘플에는 다음과 같은 스타일의 텍스트 셀이 자주 등장합니다.

```xml
<mxCell
  id="2"
  value="&lt;div&gt;매체와 매체 자료의 뜻을 정리해 봅시다.&lt;/div&gt;"
  style="text;langAttribute=ko-KR;fontSize=36;strokeColor=none;fillColor=none;spacing=2;fontStyle=0;align=left;verticalAlign=middle;whiteSpace=wrap;rounded=0;isActivity=0;autosize=0;fontColor=#000000;fontFamily=SUIT-SemiBold;allowArrows=0;connectable=0;shape=text;html=1;"
  vertex="1"
  type="Text"
  editFirst="1"
  parent="1">
  <mxGeometry x="80" y="115" width="880" height="60" as="geometry"/>
</mxCell>
```

새로 생성하는 텍스트도 이 스타일을 우선 참고합니다.

특히 한국어 텍스트는 다음 속성을 적극 사용합니다.

```txt
langAttribute=ko-KR
fontFamily=SUIT-SemiBold
fontSize=36 또는 원본에 맞는 크기
fontColor=#000000
shape=text
html=1
type="Text"
allowArrows=0
connectable=0
```

---

## 8. 이미지 셀 스타일 기준

개별 사진, 아이콘, 캐릭터, 복잡한 일러스트는 이미지 셀로 둘 수 있습니다.

예시는 다음과 같습니다.

```xml
<mxCell
  id="Image8"
  value=""
  style="shape=image;verticalLabelPosition=bottom;labelBackgroundColor=default;verticalAlign=top;imageAspect=0;image=data:image/png,..."
  vertex="1"
  parent="1">
  <mxGeometry x="100" y="300" width="320" height="220" as="geometry"/>
</mxCell>
```

하지만 이 이미지 셀이 슬라이드 전체 캡처가 되면 안 됩니다.  
반드시 “사진 한 장”, “캐릭터 하나”, “아이콘 하나”처럼 개별 객체 단위여야 합니다.

---

## 9. 좌표와 크기 기준

mxCell의 `mxGeometry`는 원본 슬라이드의 시각적 배치를 최대한 유지해야 합니다.

```xml
<mxGeometry x="80" y="115" width="880" height="60" as="geometry"/>
```

작업 시 다음을 지켜야 합니다.

- x, y는 원본 화면상 위치에 맞춥니다.
- width, height는 원본 객체 크기와 비율에 맞춥니다.
- 텍스트 줄바꿈은 원본과 최대한 비슷하게 유지합니다.
- 카드, 사진, 말풍선, 배지, 아이콘의 상대 위치를 유지합니다.
- 기존 저작물 샘플의 좌표 스케일을 우선 참고합니다.

---

## 10. 새 PPT를 변환할 때 작업 절차

다른 PPT가 들어오면 다음 순서로 작업합니다.

1. `원고` 폴더의 PPT를 분석합니다.
2. 같은 과목 폴더의 같은 차시 또는 가장 비슷한 유형의 `저작물/<과목 또는 단원 폴더>/<원고명>/` 정답 txt를 먼저 읽습니다.
3. 슬라이드별 공통 레이아웃, 폰트, 색상, 배경, 좌표 스케일, 기능 객체 구성을 파악합니다.
4. 새 PPT의 각 슬라이드를 정답 txt의 페이지 유형에 맞춰 분류합니다.
5. 상단 제목/활동 라벨/핵심 질문/답변처럼 편집 가치가 높은 텍스트는 Text 또는 Title mxCell로 만듭니다.
6. 복잡한 화면 묶음, 캐릭터, 말풍선, 검색 화면, 삽화는 필요하면 개별 Image mxCell로 둡니다.
7. 응답 박스나 정답 표시 영역은 StandardShapes, DoubleStateButton, AdvancedConnector 패턴을 기존 정답 코드와 맞춥니다.
8. 절대 슬라이드 전체를 image mxCell 하나로 만들지 않습니다.
9. 최종 결과는 기존 샘플처럼 붙여넣기 가능한 mxGraphModel 코드로 만듭니다.
10. 슬라이드 페이지별로 파일을 분리합니다.

---

## 11. 출력 파일 규칙

출력은 반드시 다음 폴더 규칙을 따른다.

```txt
저작물/<과목 또는 단원 폴더>/<원고 파일명에서 확장자 제거>/
```

예:

```txt
저작물/5-1_매체+과학/5-1_매체+과학_1~2차시_PPT/
저작물/5-1_매체+과학/5-1_매체+과학_3~4차시_PPT/
```

원고가 `원고/<과목폴더>/<파일명>.pptx`에 있으면, 출력도 반드시 `저작물/<과목폴더>/<파일명에서 확장자 제거>/`에 둔다. 평면 구조의 과거 파일은 참고할 수 있지만, 새 산출물은 과목 폴더 구조를 우선한다.

원본 저작물의 수업 흐름 파일명이 있거나 새 원고의 흐름을 추정할 수 있으면 다음처럼 의미 있는 페이지명을 우선한다.

```txt
학습주제.txt
도입1.txt
도입2.txt
활동_1-1.txt
활동_1-2.txt
활동_2-1.txt
...
마무리1.txt
수고.txt
```

흐름을 안정적으로 추정하기 어려운 경우에만 다음 방식으로 저장한다.

```txt
slide_001_mx.txt
slide_002_mx.txt
slide_003_mx.txt
...
```

각 파일에는 해당 슬라이드 한 페이지의 mx 코드만 넣습니다.

---

## 12. 품질 기준

좋은 결과물의 기준은 다음입니다.

```txt
뷰어에서 Ctrl+V 했을 때 객체로 복원된다.
텍스트를 개별 선택하고 수정할 수 있다.
도형, 선, 카드, 말풍선을 개별 선택할 수 있다.
사진/캐릭터는 필요한 범위에서만 이미지 객체로 들어간다.
원본 PPT와 시각적 배치가 최대한 유사하다.
기존 저작물 폴더의 코드 스타일과 최대한 비슷하다.
```

나쁜 결과물의 기준은 다음입니다.

```txt
슬라이드 전체가 이미지 한 장으로 붙는다.
텍스트를 수정할 수 없다.
모든 요소가 한 이미지에 합쳐져 있다.
draw.io / MakeX 뷰어에서 붙여넣기가 되지 않는다.
기존 저작물 샘플과 구조가 전혀 다르다.
```

---

## 13. Codex AI 작업 지시 요약

Codex AI는 이 프로젝트에서 다음 규칙을 항상 따른다.

```txt
1. MakeX / makex / mx는 draw.io mxGraphModel XML이다.
2. 원고 폴더의 PPT가 원본이다.
3. 저작물 폴더의 txt/xml 코드는 기존 변환 정답 예시다.
4. 기존 저작물 코드는 뷰어에서 Ctrl+C로 긁어온 붙여넣기 가능한 mx 코드다.
5. 새 PPT를 변환할 때 기존 저작물 코드 스타일을 반드시 학습하고 따른다.
6. 전체 슬라이드를 이미지 한 장으로 넣는 것은 절대 금지다.
7. 텍스트는 편집 가능한 Text mxCell로 만든다.
8. 도형, 선, 표, 말풍선, 카드 등은 개별 mxCell로 만든다.
9. 사진/캐릭터/복잡한 삽화만 개별 image mxCell로 허용한다.
10. 최종 출력은 페이지별 mxGraphModel 코드여야 한다.
```

---

## 14. 한 줄 정의

```txt
이 프로젝트의 목표는 PPT 슬라이드를 전체 캡처 이미지가 아니라, MakeX/draw.io 뷰어에서 다시 붙여넣어 편집 가능한 객체형 mxGraphModel 코드로 변환하는 것이다.
```
