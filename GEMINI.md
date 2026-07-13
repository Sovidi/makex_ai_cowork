# Project: MakeX / mx Conversion Guide

This document defines the core standards and workflows for converting PPT slides into MakeX/mxGraphModel XML. It takes precedence over all other instructions.

## 1. Project Goal

The primary objective is to transform PPT slides into **editable, object-based mxGraphModel XML** (MakeX/mx). The output must be a string that, when pasted (Ctrl+V) into the MakeX/draw.io viewer, restores individual, editable objects.

## 2. Core Mandates

- **NO FULL-SLIDE IMAGES:** Never capture an entire slide as a single `shape=image` mxCell.
- **OBJECT SEPARATION:** Every visual element (titles, body text, icons, shapes, lines) must be a separate `mxCell`.
- **EDITABILITY:** Text must be in `Text` or `Title` cells, not baked into images.
- **IMAGES:** Use `shape=image` ONLY for actual photos, complex characters, or intricate illustrations that cannot be recreated with shapes.

## 3. Folder & File Conventions

- **Source:** `원고/<Subject>/<Filename>.pptx`
- **Output:** `저작물/<Subject>/<Filename_without_extension>/<Page_Name>.txt`
- **Page Naming (Standard Flow):**
  - `학습주제.txt` (First slide)
  - `도입1.txt`, `도입2.txt`...
  - `활동_1-1.txt`, `활동_1-2.txt`... (Activity slides)
  - `마무리1.txt`... (Summary/Closing)
  - `수고.txt` (Last slide)

## 4. Technical Standards (mxGraphModel)

### 4.1 Common Cell Types

- `Title`: Header labels, activity numbers, main titles.
- `Text`: Body text, questions, descriptions, list items.
- `Image`: Photos, characters, complex icons, header background strips.
- `StandardShapes`: White boxes, borders, card backgrounds.
- `DoubleStateButton`: Clickable areas for answer reveals (id usually starts with `CkImg`).
- `AdvancedConnector`: Logic/scripts for showing/hiding answers (id usually starts with `AdCon`).

### 4.2 Styling & Fonts

- **Fonts:**
  - Headers/Numbers: `TmoneyRoundWindExtraBold`
  - Body/Questions: `SUIT-SemiBold` (Primary), `SUIT-Medium`, `SUIT-Bold`
- **Colors:**
  - Default Text: `#000000`
  - Answer/Highlight: `#0066CC` (Blue)
  - Labels/Emphasis: `#FFFF33`, `#FFFFFF`, `#6398D1`
- **Text Attributes:** `langAttribute=ko-KR`, `html=1`, `spacing=2`, `verticalAlign=middle`.

### 4.3 Standard Coordinates (1000x600 scale)

- **Header Strip:** `x=20`, `y=30`, `width=960`, `height=80`
- **Activity Label (Title1):** `x=34`, `y=32`, `fontSize=20`
- **Activity Number (Title2):** `x=42`, `y=50`, `fontSize=32`
- **Activity Title (Title3):** `x=130`, `y=39`, `fontSize=33`
- **Main Question (Text1):** `x=80`, `y=115`, `width=880`, `fontSize=36`
- **Sub-Question (Text2):** `x=80`, `y=175~180`, `fontSize=33`

## 5. Interaction Patterns

For slides with answers:

1.  Place blue answer text (`#0066CC`) in the target location.
2.  Overlay a `DoubleStateButton` (DSB) with a white background over the answer.
3.  Add an `AdvancedConnector` with a script to `select()`/`deselect()` the DSB and toggle its background transparency on `ShowAnswers`/`HideAnswers` events.
4.  Include mandatory functional modules: `ShowAnswer`, `ResetButton`, `CompletionProgress`.

## 6. Workflow

1.  **Analyze PPT:** Extract text, layout, and identify interactive parts.
2.  **Reference:** Check `저작물/` for similar existing pages (especially `_new` folders) to use as templates.
3.  **Template First:** Use standardized coordinates for headers and questions rather than raw PPT conversions.
4.  **Decompose:** Break down tables and lists into individual `StandardShapes` and `Text` cells.
5.  **Encode:** The final output in `.txt` files must be the URL-encoded `mxGraphModel` XML.

## Critical Reference Priority

Always read these first:

1. `MAKEX_MX_GUIDE.md`
2. `MAKEX_STYLE_LEARNED.md`

`MAKEX_STYLE_LEARNED.md` contains old/new comparison results. In those comparisons, `_new` folders are the correct user-authored reference,
and `_old` folders are previous automatic outputs.

Do not treat XML validity as visual correctness. A file can paste successfully but still be wrong if layout, table structure, answer buttons,
or editable text separation differ from `_new`.

## Current Output Status

Non-science subjects have been batch-generated as first-pass outputs:

- `5-1_매체+사회`
- `5-1_매체+창체(진로)`
- `6-1_매체+국어`
- `6-1_매체+실과`
- `6-1_매체+창체(자율)`

These outputs passed XML validation and contain no full-slide image cells, but they are not yet fully refined against user-authored `_new`
references.

## Important Correction

Use a 1000px-width coordinate system. Do not assume fixed page height. Some pages extend beyond 600px.

For `DoubleStateButton`, the module name is usually in `org="CkImg1"` rather than the XML `id`.
