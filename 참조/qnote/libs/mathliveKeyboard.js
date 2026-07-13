function setMathliveKeyboard(){
    var mathfields = document.querySelectorAll('math-field');

    if(mathfields) {
        mathfields.forEach(function(mathfield){
            console.log('mathfield menuItem 1', mathfield.menuItems);

            mathfield.menuItems = mathfield.menuItems.filter(item =>
                [
                    // 'add-row-above',
                    // 'add-row-below',
                    // 'add-column-before',
                    // 'add-column-after',
                    // 'delete-row',
                    // 'delete-column',
                    'insert-matrix',
                    // 'insert',
                    // 'mode',
                    // 'variant',
                    // 'color',
                    // 'background-color',
                    // 'accent',
                    // 'decoration',
                    // 'ce-evaluate',
                    // 'ce-simplify',
                    // 'ce-solve',
                    'cut',
                    'copy',
                    'paste',
                    'select-all'
                ].includes(item.id)
            );

            console.log('mathfield menuItem 2', mathfield.menuItems);
            // mathfield.menuItems = mathfield.menuItems.find(item => item.id === "insert-matrix");

            mathfield.addEventListener('focus', (e) => {
                setupMathLiveKeyboardLayout();
            });

            setMathliveStyle(mathfield);

            mathfield.addEventListener("focusout", ((e) => {
                setTimeout((() => {
                    document.querySelector('.ic_page').style.paddigBottom = '0px';
                    document.querySelector('.ic_page').style.boxSizing = "border-box";
                }), 200);
            }));
        });
    }
}

function setupCustomSymbolsSvgShadowDOMMutationObserver(shadowRoot) {
    if (!shadowRoot) return;

    console.log('[ShadowDOMMutationObserver] set up shadow dom observer');

    const symbolMap = {
        '∼': 'custom-symbol-sim',
        '→': 'custom-symbol-right-arrow',
        '⇒': 'custom-symbol-big-right-arrow',
        '⇔': 'custom-symbol-big-left-right-arrow',
        '⇏': 'custom-symbol-not-big-right-arrow',
        '↛': 'custom-symbol-not-right-arrow',
        '⫽': 'custom-symbol-sslash',
        '¬': 'custom-symbol-tilde',
    };

    function isNotElement(element) {
        const siblings = element.previousSibling;
        if(!siblings) return false;

        const tempNot = siblings.querySelector('span.ML__cmr');
        const notElement = siblings && tempNot;
        if(notElement && notElement.textContent === '' && siblings) {
            siblings.remove();
            return true;
        }
        return false;
        // return notElement && notElement.textContent === '';
    }

    // 클래스별 SVG 파일 경로 맵
    const svgReplacementMap = {
        'slice-1-of-1': './assets/math/arrow_right.svg',
        'slice-1-of-2': './assets/math/arrow_left.svg',
        'slice-2-of-2': './assets/math/arrow_right.svg',
    };

    // 특정 클래스를 가진 요소의 SVG를 교체하는 함수
    const replaceSvgByClass = (element) => {
        //이번 배포에서 막는다.
        return;
        // 모든 클래스 로그 출력
        if (element.classList && element.classList.length > 0) {
            const classList = Array.from(element.classList);
            if (classList.some(c => c.startsWith('slice-'))) {
                console.log('[ShadowDOMMutationObserver] Found element with classes:', classList, 'replaced:', element.hasAttribute('data-svg-replaced'));
            }
        }

        // slice-1-of-1 클래스는 SVG path로 구분
        if (element.classList.contains('slice-1-of-1')) {
            const existingSvg = element.querySelector('svg');
            console.log('[ShadowDOMMutationObserver] slice-1-of-1 element, has svg:', !!existingSvg, 'replaced:', element.hasAttribute('data-svg-replaced'));

            // 이미 교체되었지만 원본 SVG인 경우 다시 체크
            if (existingSvg && element.hasAttribute('data-svg-replaced')) {
                const path = existingSvg.querySelector('path');
                if (path) {
                    const pathData = path.getAttribute('d');
                    // 원본 path 데이터를 확인 (교체된 SVG는 path가 동일)
                    if (pathData && (pathData.includes('M0 241v40h399891') || pathData.includes('M400000 241H110'))) {
                        console.log('[ShadowDOMMutationObserver] Already replaced, skipping');
                        return;
                    }
                }
            }

            if (existingSvg && !element.hasAttribute('data-svg-replaced')) {
                const path = existingSvg.querySelector('path');
                console.log('[ShadowDOMMutationObserver] svg has path:', !!path);
                let svgPath = null;

                if (path) {
                    const pathData = path.getAttribute('d');
                    console.log('[ShadowDOMMutationObserver] Found path data:', pathData ? pathData.substring(0, 50) : 'null');

                    // path의 시작 부분으로 화살표 방향 구분 (공백 정규화)
                    if (pathData) {
                        const normalizedPath = pathData.replace(/\s+/g, ' ').trim();
                        if (normalizedPath.startsWith('M0 241v40h399891') || normalizedPath.startsWith('M0 241v40h399900')) {
                            // 오른쪽 화살표
                            svgPath = './assets/math/arrow_right.svg';
                            console.log('[ShadowDOMMutationObserver] Detected right arrow');
                        } else if (normalizedPath.startsWith('M400000 241H110')) {
                            // 왼쪽 화살표
                            svgPath = './assets/math/arrow_left.svg';
                            console.log('[ShadowDOMMutationObserver] Detected left arrow');
                        } else {
                            console.log('[ShadowDOMMutationObserver] No match for path:', normalizedPath.substring(0, 50));
                        }
                    }
                }

                if (svgPath) {
                    // 즉시 플래그 설정하여 중복 교체 방지
                    element.setAttribute('data-svg-replaced', 'true');

                    // 기존 SVG의 속성 저장
                    const originalWidth = existingSvg.getAttribute('width');
                    const originalHeight = existingSvg.getAttribute('height');
                    const originalViewBox = existingSvg.getAttribute('viewBox');
                    const originalPreserveAspectRatio = existingSvg.getAttribute('preserveAspectRatio');

                    fetch(svgPath)
                        .then(response => response.text())
                        .then(svgContent => {
                            const tempDiv = document.createElement('div');
                            tempDiv.innerHTML = svgContent;
                            const newSvg = tempDiv.querySelector('svg');
                            if (newSvg && existingSvg.parentNode) {
                                // width만 적용, height는 em 단위로 고정
                                if (originalWidth) newSvg.setAttribute('width', originalWidth);
                                newSvg.setAttribute('height', '0.5em');
                                // preserveAspectRatio를 none으로 설정하여 가로로만 늘어나도록
                                newSvg.setAttribute('preserveAspectRatio', 'none');

                                // path의 fill 속성을 currentcolor로 변경
                                const paths = newSvg.querySelectorAll('path');
                                paths.forEach(path => {
                                    path.setAttribute('fill', 'currentcolor');
                                });

                                existingSvg.parentNode.replaceChild(newSvg, existingSvg);
                                console.log(`[ShadowDOMMutationObserver] Replaced SVG for slice-1-of-1: ${svgPath}`);
                            }
                        })
                        .catch(error => {
                            console.error(`[ShadowDOMMutationObserver] Failed to load SVG: ${svgPath}`, error);
                            // 실패 시 플래그 제거
                            element.removeAttribute('data-svg-replaced');
                        });
                }
            }
        }

        // 기타 클래스는 svgReplacementMap으로 처리
        Object.keys(svgReplacementMap).forEach(className => {
            if (element.classList.contains(className) && !element.hasAttribute('data-svg-replaced')) {
                const existingSvg = element.querySelector('svg');
                if (existingSvg) {
                    const svgPath = svgReplacementMap[className];

                    // 즉시 플래그 설정하여 중복 교체 방지
                    element.setAttribute('data-svg-replaced', 'true');

                    // SVG 파일을 fetch로 불러와서 교체
                    fetch(svgPath)
                        .then(response => response.text())
                        .then(svgContent => {
                            const tempDiv = document.createElement('div');
                            tempDiv.innerHTML = svgContent;
                            const newSvg = tempDiv.querySelector('svg');
                            if (newSvg && existingSvg.parentNode) {
                                existingSvg.parentNode.replaceChild(newSvg, existingSvg);
                                console.log(`[ShadowDOMMutationObserver] Replaced SVG for class: ${className}`);
                            }
                        })
                        .catch(error => {
                            console.error(`[ShadowDOMMutationObserver] Failed to load SVG: ${svgPath}`, error);
                            // 실패 시 플래그 제거
                            element.removeAttribute('data-svg-replaced');
                        });
                }
            }
        });
    };

    const addCustomSvgClass = (element, specifyClassName = 'default') => {
        const textContent = element.textContent.trim();
        const fromMathExpressButton = '';

        Object.keys(symbolMap).forEach(symbol => {
            if (textContent.includes(symbol)) {
                if(isNotElement(element)) {
                    if(textContent === '⇒') {
                        element.classList.add('custom-symbol-not-big-right-arrow');
                    } else if(textContent === '→') {
                        element.classList.add('custom-symbol-not-right-arrow');
                    }
                } else {
                    element.classList.add(symbolMap[symbol]);
                }

                element.classList.add(symbolMap[symbol]);
                element.classList.add(`dynamic-element${fromMathExpressButton ? `-${fromMathExpressButton}` : ''}`);
                element.classList.add(specifyClassName);
                // console.log(`[ShadowDOMMutationObserver] Added class ${symbolMap[symbol]} to element with text: ${textContent}`);
            }
        });
    };

    function findSecondSpanWithDataAtomId(element) {
        if (!element) {
            return null;
        }

        let currentElement = element;
        let previousElement = element;
        let count = 0;

        while (currentElement.parentElement) {
            previousElement = currentElement;
            currentElement = currentElement.parentElement;

            if (currentElement.tagName.toLowerCase() === 'span' &&
                currentElement.classList.contains('ML__base')) {

                return previousElement;
            }
        }

        return null;
    }

    const observer = new MutationObserver((mutations) => {
        mutations.forEach((mutation) => {
            if (mutation.type === 'childList') {
                mutation.addedNodes.forEach((node) => {
                    /*if(node.tagName.toLowerCase() === 'span' && node.hasAttribute('style')) {
                        node.remove();
                    } else if (node.nodeType === Node.ELEMENT_NODE && node.tagName.toLowerCase() === 'span') {*/
                    if (node.nodeType === Node.ELEMENT_NODE) {
                        if (node.classList &&
                            (node.classList.contains('ML__cmr') ||
                                node.classList.contains('ML__ams'))) {
                            addCustomSvgClass(node, 'first');
                        }
                        const childElements = node.querySelectorAll('.ML__cmr, .ML__ams');
                        childElements.forEach(child => {
                            addCustomSvgClass(child, 'second');
                        });

                        // 모든 요소에 대해 SVG 교체 체크
                        replaceSvgByClass(node);
                        const allElements = node.querySelectorAll('*');
                        allElements.forEach(el => replaceSvgByClass(el));
                    }
                });
            }

            if (mutation.type === 'characterData') {
                const parentElement = mutation.target.parentElement;
                if (parentElement && (parentElement.classList.contains('ML__cmr') || parentElement.classList.contains('ML__ams'))) {
                    addCustomSvgClass(parentElement);
                }
            }
        });
    });
    observer.observe(shadowRoot, {
        childList: true,
        subtree: true,
        characterData: true
    });
    const existingElements = shadowRoot.querySelectorAll('.ML__cmr');
    existingElements.forEach(element => {
        addCustomSvgClass(element);
    });

    // 초기 로드 시 모든 요소에 대해 SVG 교체 체크
    const allExistingElements = shadowRoot.querySelectorAll('*');
    allExistingElements.forEach(element => {
        replaceSvgByClass(element);
    });
}

function setupShadowDOMCSS(shadowRoot) {
    console.log(`setupShadowDOMCSS shadowRoot: ${shadowRoot}`);
    if (!shadowRoot) return;

    function loadCustomSymbolsSvgCSS(shadowRoot) {
        const styleElement = document.createElement('style');
        styleElement.type = 'text/css';
        styleElement.textContent = getMathLiveCustomLatexCssString();
        shadowRoot.appendChild(styleElement);
        console.log(`math css for shadowRoot loaded!!`);
    }

    const pageCss = player?.getPlayerServices().getPageCss();
    if(pageCss && pageCss.includes('MIRAENMATH')) {
        //미래엔 커스텀 수식 폰트 변경을 위해 css 삽입, mathfield용
        const existingStyle = document.getElementById('miraen-custom-latex-styles-for-mathfield');
        if (existingStyle) {
            return;
        }
        // CSS 추가
        const css = `
                .custom-symbol-g,
                .custom-symbol-omega {
                    font-family: STIXMathJax_Main, STIXMathJax_Latin, STIXMathJax_Operators, STIXMathJax_Misc, STIXMathJax_Normal !important;
                }
                `;

        const style = document.createElement('style');
        style.innerHTML = css;
        style.id = 'miraen-custom-latex-styles-for-mathfield';
        shadowRoot.appendChild(style);

        // mathit에서 g와 ω를 찾아 클래스 추가 (mathrm 제외)
        const addMathitSymbolClass = (element) => {
            if (element.classList.contains('ML__mathrm')) {
                return;
            }
            const textContent = element.textContent.trim();
            if (textContent === 'g') {
                element.classList.add('custom-symbol-g');
            } else if (textContent === 'ω') {
                element.classList.add('custom-symbol-omega');
            }
        };

        // MutationObserver로 동적 요소 감지
        const observer = new MutationObserver((mutations) => {
            mutations.forEach((mutation) => {
                if (mutation.type === 'childList') {
                    mutation.addedNodes.forEach((node) => {
                        if (node.nodeType === Node.ELEMENT_NODE) {
                            if (node.classList && node.classList.contains('ML__mathit')) {
                                addMathitSymbolClass(node);
                            }
                            const mathitElements = node.querySelectorAll('.ML__mathit');
                            mathitElements.forEach(child => addMathitSymbolClass(child));
                        }
                    });
                }
                if (mutation.type === 'characterData') {
                    const parentElement = mutation.target.parentElement;
                    if (parentElement && parentElement.classList.contains('ML__mathit')) {
                        addMathitSymbolClass(parentElement);
                    }
                }
            });
        });

        observer.observe(shadowRoot, {
            childList: true,
            subtree: true,
            characterData: true
        });

        // 기존 요소에도 적용
        const existingMathitElements = shadowRoot.querySelectorAll('.ML__mathit');
        existingMathitElements.forEach(element => addMathitSymbolClass(element));
    }

    if(pageCss && pageCss.includes('MIRAENSVGMATH')) {
        //닮은 SVG 수식
        loadCustomSymbolsSvgCSS(shadowRoot);
        setupCustomSymbolsSvgShadowDOMMutationObserver(shadowRoot);
    }
};

function setMathliveStyle(mf) {
    mf.inlineShortcuts = {
        //dx 변환 막음
        'diff': '',
        //lim 치면 원하는 latex 입력해 달라고 요청
        'lim': '\\displaystyle\\lim_{#0\\to#0}}',
        //prime구문 처리
        '\'\'' : '^{\\prime\\prime}',
        '\'\'\'' : '^{\\prime\\prime\\prime}',
        '\'\'\'\'' : '^{\\prime\\prime\\prime\\prime}',
        ' ' : '\\,',
    };

    mf.macros = {
        rightarrowNotholder: '\\rightarrow',
        mrm: {
            def: '\\mathrm{#1}',
            args: 1
        },
    };

    // 기존 keybindings 보존하면서 특정 키만 수정
    const originalKeybindings = mf.keybindings || [];

    // /, |, \ 키만 필터링해서 제거하고 새로 추가
    const filteredKeybindings = originalKeybindings.filter(binding =>
        binding.key !== '/' && binding.key !== '|' && binding.key !== '\\'
    );

    mf.keybindings = [
        ...filteredKeybindings,
        {
            // 1/2 이런식으로 입력시 frac 으로 변환 되는 것 막음
            key: '/',
            command: ['insert', '/']
        },
        {
            key: '|',
            command: ['insert', '|']  // 일반 | 문자로 삽입
        },
        {
            key: '\\',
            command: ['insert', '\\']  // 일반 \ 문자로 삽입 (명령어 모드 진입 방지)
        }
    ];

    mf.addEventListener('input', (event) => {
        // 숫자가 들어갔는데 그것이 dot에 들어갔다면 커서가 수식 입력 밖으로 나오게 수정
        if (event.data && /^[0-9]$/.test(event.data)) {
            const latex = mf.getValue();

            // \dot{숫자} 패턴이 있는지 확인
            if (latex.includes(`\\dot{${event.data}}`)) {
                setTimeout(() => {
                    mf.executeCommand('moveAfterParent');
                }, 0);
            }
        }
    });

    currentMathfield = mf;
}

let currentMathfield = null;

document.addEventListener('keydown', (event) => {
    if (currentMathfield && event.key === 'Tab' && event.target.tagName === 'MATH-FIELD') {
        event.stopImmediatePropagation(); // 다른 리스너 차단
        event.preventDefault();
        currentMathfield.executeCommand('moveToNextWord');
    }
}, true);