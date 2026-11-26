# Data

The input file is not committed to this repository (see `.gitignore`):

| File | Contents |
| --- | --- |
| `prices_monthly.csv` | Monthly closing prices, one column per series: `Date`, `ARKG`, `BLOK`, `ICLN`, `ROBO`, `MSCI_ACWI`. January 2015 to December 2025 (132 months). BLOK starts in February 2018 (95 months) and is blank before that. |

The report used monthly prices downloaded from Investing.com, whose terms do not allow redistribution. Recreate an equivalent file from Yahoo Finance with:

```bash
Rscript R/01_build_dataset.R
```

Notes on the rebuilt file:

- The four ETF series match the original files to the cent for every month except December 2025, which was a partial month when the original data were downloaded.
- Yahoo Finance does not carry the MSCI ACWI price index used in the report, so the script uses the iShares MSCI ACWI ETF (ticker `ACWI`) as a proxy. Its monthly log changes have a correlation of about 0.99 with the index, and the benchmark conclusions do not change, but individual flagged months can shift.
