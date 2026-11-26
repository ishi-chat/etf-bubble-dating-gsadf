# PSY (Phillips, Shi and Yu, 2015) bubble detection on thematic ETFs
#
# For each series this script:
#   1. takes log monthly prices,
#   2. computes the backward sup ADF (BSADF) sequence and the GSADF statistic,
#   3. builds wild-bootstrap critical values,
#   4. dates explosive episodes where BSADF > 90% critical value,
#   5. saves a two-panel chart (BSADF vs critical value, dated episodes on log price).
#
# Input : data/prices_monthly.csv   (see data/README.md, or run R/01_build_dataset.R)
# Output: figures/psy_<series>.png, figures/prices_*.png,
#         output/gsadf_summary.csv, output/bubble_episodes.csv, output/bsadf_sequences.csv
#
# Run from the repository root:  Rscript R/02_psy_bubble_tests.R

suppressPackageStartupMessages(library(exuber))

# ---- Settings ---------------------------------------------------------------
min_window_share <- 0.25   # minimum window r0 as a share of the sample
n_boot           <- 1000   # wild bootstrap replications
alpha_col        <- 1      # 1 = 90%, 2 = 95%, 3 = 99% critical value
seed             <- 2025

# ADF lag length per series (fixed lags, as used for the report figures)
adf_lags <- c(ARKG = 0, BLOK = 7, ICLN = 2, ROBO = 2, MSCI_ACWI = 0)
labels   <- c(ARKG = "ARKG", BLOK = "BLOK", ICLN = "ICLN", ROBO = "ROBO",
              MSCI_ACWI = "MSCI ACWI")

dir.create("figures", showWarnings = FALSE)
dir.create("output",  showWarnings = FALSE)

prices <- read.csv("data/prices_monthly.csv", stringsAsFactors = FALSE)
prices$Date <- as.Date(prices$Date)

# ---- Helpers ----------------------------------------------------------------
# Collapse a logical vector of flagged months into start/end episodes
date_episodes <- function(flag, dates) {
  if (!any(flag)) return(data.frame(start = as.Date(character()), end = as.Date(character()),
                                    months = integer()))
  r      <- rle(flag)
  ends   <- cumsum(r$lengths)
  starts <- ends - r$lengths + 1
  keep   <- r$values
  data.frame(start = dates[starts[keep]], end = dates[ends[keep]],
             months = r$lengths[keep])
}

# ---- Price charts -----------------------------------------------------------
etfs <- c("ICLN", "ROBO", "ARKG", "BLOK")
cols <- c(ICLN = "#1f9bf0", ROBO = "#52c234", ARKG = "#8c8c8c", BLOK = "#f2b100")

png("figures/prices_thematic_etfs.png", width = 1400, height = 900, res = 150)
par(mar = c(4, 4.5, 2, 1))
matplot(prices$Date, prices[, etfs], type = "l", lty = 1, lwd = 2.5, col = cols[etfs],
        xlab = "", ylab = "ETF price (USD)", main = "Monthly prices of four thematic ETFs")
legend("topleft", legend = etfs, col = cols[etfs], lwd = 2.5, bty = "n", horiz = TRUE)
dev.off()

png("figures/prices_msci_acwi.png", width = 1400, height = 900, res = 150)
par(mar = c(4, 4.5, 2, 1))
plot(prices$Date, prices$MSCI_ACWI, type = "l", lwd = 2.5, col = "#c2185b",
     xlab = "", ylab = "Index level", main = "MSCI ACWI, monthly")
dev.off()

# ---- PSY tests --------------------------------------------------------------
summary_rows <- list()
episode_rows <- list()
bsadf_rows   <- list()

for (s in names(adf_lags)) {
  ok    <- !is.na(prices[[s]])
  p     <- log(prices[[s]][ok])
  date  <- prices$Date[ok]
  N     <- length(p)
  minw  <- round(min_window_share * N)
  lag   <- adf_lags[[s]]
  idx   <- (minw + lag + 1):N          # dates covered by the BSADF sequence

  est <- radf(p, minw = minw, lag = lag)
  cv  <- radf_wb_cv2(p, minw = minw, nboot = n_boot, adflag = lag,
                     type = "fixed", seed = seed)

  bsadf    <- as.numeric(est$bsadf)
  bsadf_cv <- cv$bsadf_cv[(lag + 1):dim(cv$bsadf_cv)[1], , 1]
  crit     <- bsadf_cv[, alpha_col]
  flag     <- bsadf > crit

  summary_rows[[s]] <- data.frame(
    series = labels[[s]], first_obs = min(date), last_obs = max(date), n_obs = N,
    min_window = minw, adf_lag = lag,
    gsadf = round(as.numeric(est$gsadf), 3),
    cv90 = round(cv$gsadf_cv[1], 3), cv95 = round(cv$gsadf_cv[2], 3),
    cv99 = round(cv$gsadf_cv[3], 3),
    explosive_at_10pct = as.numeric(est$gsadf) > cv$gsadf_cv[1],
    months_flagged = sum(flag))

  ep <- date_episodes(flag, date[idx])
  if (nrow(ep)) episode_rows[[s]] <- cbind(series = labels[[s]], ep)

  bsadf_rows[[s]] <- data.frame(series = labels[[s]], date = date[idx],
                                bsadf = round(bsadf, 4), cv90 = round(crit, 4),
                                explosive = flag)

  # Two-panel chart: BSADF vs critical value, and dated episodes on log price
  png(sprintf("figures/psy_%s.png", tolower(s)), width = 2000, height = 760, res = 150)
  par(mfrow = c(1, 2), mar = c(3, 4.5, 3, 1))
  plot(date[idx], bsadf, type = "p", pch = 15, col = "blue",
       ylim = range(c(bsadf, crit)), xlab = "",
       ylab = "BSADF statistic vs critical value",
       main = sprintf("ADF test on %s", labels[[s]]))
  lines(date[idx], crit, col = "red")
  plot(date[idx], p[idx], type = "n", xlab = "", ylab = "Log(Price)",
       main = sprintf("PSY Test on %s", labels[[s]]))
  abline(v = date[idx][flag], col = "blue")
  lines(date[idx], p[idx], lwd = 3)
  dev.off()
}

summary_tbl <- do.call(rbind, summary_rows)
episode_tbl <- if (length(episode_rows)) do.call(rbind, episode_rows) else data.frame()
bsadf_tbl   <- do.call(rbind, bsadf_rows)

write.csv(summary_tbl, "output/gsadf_summary.csv",   row.names = FALSE)
write.csv(episode_tbl, "output/bubble_episodes.csv", row.names = FALSE)
write.csv(bsadf_tbl,   "output/bsadf_sequences.csv", row.names = FALSE)

print(summary_tbl, row.names = FALSE)
cat("\nExplosive episodes (BSADF > 90% bootstrap critical value):\n")
print(episode_tbl, row.names = FALSE)
