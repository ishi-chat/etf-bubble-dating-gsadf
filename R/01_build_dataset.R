# Build data/prices_monthly.csv: month-end closing prices, one column per series
#
# The analysis in the report used monthly closing prices downloaded from
# Investing.com, which cannot be redistributed. This script rebuilds an
# equivalent file from Yahoo Finance via quantmod:
#   - ARKG, BLOK, ICLN, ROBO: monthly closes (these match the original files)
#   - MSCI_ACWI: the iShares MSCI ACWI ETF (ticker ACWI) as a proxy for the
#     MSCI ACWI price index. Levels differ from the index, and dividends and
#     fees make the paths differ slightly, so benchmark results can move a little.
#
# Run from the repository root:  Rscript R/01_build_dataset.R

suppressPackageStartupMessages(library(quantmod))

start_date <- "2015-01-01"
end_date   <- "2025-12-31"
tickers    <- c(ARKG = "ARKG", BLOK = "BLOK", ICLN = "ICLN", ROBO = "ROBO",
                MSCI_ACWI = "ACWI")

monthly_close <- function(sym) {
  x <- getSymbols(sym, src = "yahoo", from = start_date, to = end_date,
                  auto.assign = FALSE)
  m <- to.monthly(Cl(x), indexAt = "firstof", OHLC = FALSE)
  data.frame(Date = as.Date(index(m)), value = round(as.numeric(m), 2))
}

out <- NULL
for (nm in names(tickers)) {
  d <- monthly_close(tickers[[nm]])
  names(d)[2] <- nm
  out <- if (is.null(out)) d else merge(out, d, by = "Date", all = TRUE)
}

# BLOK launched in January 2018; the report sample starts in February 2018
out$BLOK[out$Date < as.Date("2018-02-01")] <- NA

dir.create("data", showWarnings = FALSE)
write.csv(out, "data/prices_monthly.csv", row.names = FALSE, na = "")
cat("Wrote data/prices_monthly.csv with", nrow(out), "months\n")
