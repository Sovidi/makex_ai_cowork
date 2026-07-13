# AGENTS.md

## 반드시 먼저 읽을 문서

작업을 시작하기 전에 프로젝트 루트의 `MAKEX_MX_GUIDE.md`를 반드시 읽어라.

이 프로젝트의 핵심 작업은 `원고/` 폴더의 PPT를 분석하고, `저작물/` 폴더에 있는 기존 MakeX/mx 코드 스타일을 참고하여 새 슬라이드를 draw.io / diagrams.net 호환 `mxGraphModel` 코드로 만드는 것이다.

## 핵심 규칙

- MakeX, makex, mx는 모두 draw.io / diagrams.net용 `mxGraphModel` XML을 의미한다.
- `저작물/` 폴더의 txt/xml 파일들은 기존 정답 예시다.
- 새 PPT를 변환할 때 기존 저작물 코드의 구조, 좌표, 스타일, 텍스트 셀 형식을 우선 참고한다.
- 슬라이드 전체를 하나의 `shape=image` 셀로 변환하는 것은 절대 금지한다.
- 텍스트는 가능한 한 편집 가능한 `Text` mxCell로 만든다.
- 도형, 선, 카드, 말풍선, 표는 개별 mxCell로 만든다.
- 사진, 캐릭터, 복잡한 삽화만 개별 `shape=image` mxCell로 허용한다.
- 최종 결과는 뷰어에서 Ctrl+V 했을 때 객체로 복원되는 페이지별 mxGraphModel 코드여야 한다.
