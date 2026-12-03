#!/usr/bin/env bash
# 측도론적 확률론 사이드바를 부(1부~5부) 라벨 + "지금 보는 부만 펼침" 방식으로 바꾸는 스크립트
# 레포 루트에서 실행: bash measure-prob-sidebar.sh
set -euo pipefail

[ -f _quarto.yml ] && [ -f custom.scss ] || { echo "레포 루트(_quarto.yml이 있는 폴더)에서 실행하세요."; exit 1; }

BLOCK_FILE=$(mktemp)
cat > "$BLOCK_FILE" <<'YAML'
    - id: "stats-measure-prob"
      title: "측도론적 확률론"
      style: "docked"
      collapse-level: 2
      search: true
      contents:
        - href: stats/measure-prob/index.qmd
          contents:
            - section: "1부 측도와 적분"
              contents:
                - auto: "stats/measure-prob/01-sigma-algebras-and-measures"
                - auto: "stats/measure-prob/02-construction-of-measures"
                - auto: "stats/measure-prob/03-measurable-functions-integration"
                - auto: "stats/measure-prob/04-densities-image-measures"
                - auto: "stats/measure-prob/05-product-measures-fubini"
                - auto: "stats/measure-prob/06-lp-spaces"
            - section: "2부 확률공간과 확률변수"
              contents:
                - auto: "stats/measure-prob/07-probability-spaces"
                - auto: "stats/measure-prob/08-random-variables-distributions"
                - auto: "stats/measure-prob/09-expectation-moments"
                - auto: "stats/measure-prob/10-important-distributions"
                - auto: "stats/measure-prob/11-independence"
            - section: "3부 극한정리"
              contents:
                - auto: "stats/measure-prob/12-inequalities-zero-one"
                - auto: "stats/measure-prob/13-convergence-of-random-variables"
                - auto: "stats/measure-prob/14-laws-of-large-numbers"
                - auto: "stats/measure-prob/15-weak-convergence"
                - auto: "stats/measure-prob/16-characteristic-functions"
                - auto: "stats/measure-prob/17-central-limit-theorem"
                - auto: "stats/measure-prob/18-uniform-integrability"
                - auto: "stats/measure-prob/19-large-deviations"
            - section: "4부 조건부 기대값과 마틴게일"
              contents:
                - auto: "stats/measure-prob/20-radon-nikodym"
                - auto: "stats/measure-prob/21-conditional-expectation"
                - auto: "stats/measure-prob/22-regular-conditional-distributions"
                - auto: "stats/measure-prob/23-stochastic-processes-basics"
                - auto: "stats/measure-prob/24-martingales"
            - section: "5부 마르코프 연쇄와 확률과정"
              contents:
                - auto: "stats/measure-prob/25-markov-chains"
                - auto: "stats/measure-prob/26-ergodic-theory"
                - auto: "stats/measure-prob/27-poisson-brownian"
YAML

# 1) _quarto.yml: stats-measure-prob 사이드바 블록 교체 (이미 바뀌어 있으면 건너뜀)
if grep -q '"1부 측도와 적분"' _quarto.yml; then
  echo "[_quarto.yml] 이미 부 구성으로 바뀌어 있어 건너뜁니다."
else
  cp _quarto.yml _quarto.yml.bak
  awk -v blockfile="$BLOCK_FILE" '
    BEGIN { while ((getline line < blockfile) > 0) block = block line "\n" }
    /^    - id: "stats-measure-prob"/ { printf "%s", block; skipping = 1; next }
    skipping && /^    - id: / { skipping = 0 }
    skipping && /^[^ ]/ { skipping = 0 }
    !skipping { print }
  ' _quarto.yml.bak > _quarto.yml
  rm _quarto.yml.bak
  echo "[_quarto.yml] stats-measure-prob 사이드바 블록을 교체했습니다."
fi
rm "$BLOCK_FILE"

# 2) custom.scss: 부 라벨용 스타일 추가 (이미 있으면 건너뜀)
if grep -q '부(part) 라벨이 있는 과목 사이드바' custom.scss; then
  echo "[custom.scss] 부 라벨 스타일이 이미 있어 건너뜁니다."
else
  cat >> custom.scss <<'SCSS'

/* ---------------------------------------------------------------
   부(part) 라벨이 있는 과목 사이드바 (측도론적 확률론)
   과목명 > 1부 (링크 없는 작은 머리말) > 1 장 > 1.1 절
   아직 장이 없는 부는 옅은 색으로 표시합니다.
   사이드바에 링크 없는 부 라벨이 있을 때만 적용되므로
   다른 과목의 사이드바에는 영향이 없습니다.
   --------------------------------------------------------------- */
#quarto-sidebar:has(.sidebar-section.depth1 > li > .sidebar-item-container > a.sidebar-item-text:not([href]), .sidebar-section.depth1 > li > span.sidebar-item-text) {
  /* 부 */
  .sidebar-section.depth1 > li {
    margin-top: 0.9rem;
  }
  .sidebar-section.depth1 > li > .sidebar-item-container .menu-text {
    font-size: 0.78rem;
    font-weight: 700;
    letter-spacing: 0.04em;
    color: #2b7a78;
  }
  /* 아직 장이 하나도 없는 부: 같은 모양, 옅은 색 */
  .sidebar-section.depth1 > li > span.sidebar-item-text {
    display: block;
    padding-top: 0.1rem;
    padding-bottom: 0.1rem;
  }
  .sidebar-section.depth1 > li > span.sidebar-item-text .menu-text {
    font-size: 0.78rem;
    font-weight: 700;
    letter-spacing: 0.04em;
    color: #9bbfbd;
  }

  /* 장 */
  .sidebar-section.depth2 {
    margin: 0.2rem 0 0 0;
    padding-left: 0;
    border-left: none;
  }
  .sidebar-section.depth2 > li {
    margin-top: 0.35rem;
  }
  .sidebar-section.depth2 > li > .sidebar-item-container .menu-text {
    font-size: 0.92rem;
    font-weight: 600;
    color: #17252a;
  }

  /* 절 */
  .sidebar-section.depth3 {
    margin: 0.2rem 0 0.4rem 0.2rem;
    padding-left: 0.8rem;
    border-left: 2px solid #cfe6e5;
  }
  .sidebar-section.depth3 .menu-text {
    font-size: 0.87rem;
    font-weight: 400;
    color: #4a5a5e;
  }
  .sidebar-section.depth3 .sidebar-link.active .menu-text {
    font-weight: 600;
  }
}
SCSS
  echo "[custom.scss] 부 라벨 스타일을 추가했습니다."
fi

echo "완료. quarto preview로 사이드바를 확인하세요."
