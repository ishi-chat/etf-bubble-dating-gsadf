# Bubble Detection in Thematic ETFs (PSY / GSADF)

Can we statistically detect, and date, speculative bubbles in narrative-driven "megatrend" funds? This project applies the **Phillips, Shi and Yu (2015) PSY procedure**, a recursive right-tailed unit root test, to monthly log prices of four thematic ETFs from 2015 to 2025, and compares them with the MSCI ACWI global equity index.

| Ticker | Fund | Theme | Sample |
| --- | --- | --- | --- |
| ARKG | ARK Genomic Revolution ETF | Genomics | Jan 2015 to Dec 2025 |
| BLOK | Amplify Blockchain Technology ETF | Blockchain | Feb 2018 to Dec 2025 |
| ICLN | iShares Global Clean Energy ETF | Clean energy | Jan 2015 to Dec 2025 |
| ROBO | Robo Global Robotics and Automation Index ETF | Robotics and automation | Jan 2015 to Dec 2025 |
| MSCI ACWI | MSCI All Country World Index | Broad-market benchmark | Jan 2015 to Dec 2025 |

![PSY test on ARKG](figures/psy_arkg.png)

## Key findings

Explosive months are those where the backward sup ADF (BSADF) statistic exceeds its 90% wild-bootstrap critical value.

| | GSADF stat | 90% CV | Main explosive episodes |
| --- | --- | --- | --- |
| ARKG | **1.70** | 1.66 | Jul 2020 to Aug 2021 (14 months) |
| BLOK | 2.30 | 2.32 | Dec 2020 to Apr 2021; Nov 2024 to Jan 2025; single months in late 2025 |
| ICLN | **3.39** | 1.80 | Jul 2020 to Apr 2021 (10 months); short signals in early 2020 and late 2021 |
| ROBO | 1.62 | 1.63 | Dec 2017 to Sep 2018; Dec 2020 to Dec 2021 |
| MSCI ACWI | 0.71 | 1.74 | Brief, low-intensity signals in late 2017 to 2018 and one month in 2021 |

Bold GSADF statistics exceed the 90% critical value. Full results are in [`output/`](output/).

- All four thematic ETFs show explosive regimes concentrated in **2020 to 2021**, during the low-rate, post-pandemic liquidity boom, followed by sharp reversals as rates rose in 2022.
- **ICLN** and **ARKG** have the strongest evidence: the whole-sample GSADF test rejects the unit root at 10%, and ICLN's statistic is close to twice its critical value.
- **BLOK** and **ROBO** are borderline on the whole-sample test (GSADF just below the 90% critical value), although their date-stamping sequences still flag clear episodes. BLOK is the only series with a second wave, in late 2024 to 2025.
- The **MSCI ACWI** benchmark only touches its critical values briefly and never shows the vertical take-off seen in the thematic funds, which suggests the episodes were sector-specific rather than market-wide.

These are statistical findings about explosive price dynamics. They do not on their own prove mispricing relative to fundamentals.

The full write-up is in [`report/thematic_etf_bubble_report.docx`](report/thematic_etf_bubble_report.docx).

## Method

1. **Data:** monthly closing prices, transformed to natural logs.
2. **Model:** right-tailed ADF regression on log prices, `Δp_t = μ + ρ p_{t-1} + Σ φ_i Δp_{t-i} + ε_t`, testing H0: ρ = 0 (unit root) against H1: ρ > 0 (explosive).
3. **Recursive testing:** minimum window r0 = 25% of the sample. The GSADF statistic tests for any explosiveness in the full sample, and the BSADF sequence date-stamps when it starts and ends.
4. **Inference:** wild-bootstrap critical values (Phillips and Shi, 2020) with 1,000 replications and a fixed seed.
5. **Dating:** a month is explosive when BSADF > 90% critical value.
6. **Lag length:** fixed per series (ARKG 0, BLOK 7, ICLN 2, ROBO 2, MSCI ACWI 0).

## Repository structure

```
.
├── R/
│   ├── 01_build_dataset.R      # download monthly prices -> data/prices_monthly.csv
│   └── 02_psy_bubble_tests.R   # GSADF/BSADF, bootstrap CVs, dating, charts, tables
├── data/                       # created locally, not committed (see data/README.md)
├── figures/                    # price charts and two-panel PSY charts per series
├── output/                     # GSADF summary, dated episodes, full BSADF sequences (CSV)
└── report/
    └── thematic_etf_bubble_report.docx
```

## How to run

Requires R 4.x with these packages:

```r
install.packages(c("exuber", "quantmod"))
```

From the repository root:

```bash
Rscript R/01_build_dataset.R
```

```bash
Rscript R/02_psy_bubble_tests.R
```

The first script downloads the data. The second writes the tables to `output/` and the charts to `figures/`. The rebuilt benchmark uses an ETF proxy for the MSCI ACWI index (see `data/README.md`), so benchmark results can differ slightly from those shown here.

## Limitations

- Price-only tests cannot separate speculative exuberance from rational repricing (for example falling discount rates or genuine earnings growth).
- ETFs are arbitraged towards NAV, so an explosive ETF price usually reflects exuberance in the underlying theme rather than in the fund wrapper.
- Monthly data and a 25% minimum window mean the test cannot flag episodes in roughly the first three years of each sample.
- Results are sensitive to the lag length and, at 90%, to bootstrap noise near the critical value.

## References

- Phillips, P.C.B., Shi, S. and Yu, J. (2015). Testing for multiple bubbles: historical episodes of exuberance and collapse in the S&P 500. *International Economic Review*, 56(4), 1043-1078.
- Phillips, P.C.B. and Shi, S. (2020). Real time monitoring of asset markets: bubbles and crises. *Handbook of Statistics*, 42, 61-80.
- Vasilopoulos, K., Pavlidis, E. and Martínez-García, E. (2022). exuber: recursive right-tailed unit root testing with R. *Journal of Statistical Software*, 103(10), 1-26.

## Notes

Originally completed as a team project. This repository contains a cleaned, reproducible version of the analysis. It is for educational purposes only and is not investment advice.
