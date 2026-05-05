#' Default exertion-tag tracker names
#'
#' The four daily "demand" tags Visible logs as 0-3 ratings.
#'
#' @return Character vector.
#' @examples
#' exertion_trackers()
#' @export
exertion_trackers <- function() {
  c(
    "Physically active",
    "Mentally demanding",
    "Socially demanding",
    "Emotionally stressful"
  )
}

#' PEM lag correlations
#'
#' For each demand tracker, correlates today's demand value with the
#' Stability Score `lag` days later. The lag with the strongest negative
#' correlation is the personal "PEM window" for that kind of strain.
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param trackers Demand trackers to scan. Defaults to [exertion_trackers()].
#' @param lags Integer vector of lags (in days) to evaluate. Defaults to
#'   `0:4`.
#' @param min_pairs Minimum overlapping day-pairs required. Defaults to 15.
#' @param window One of `"recent"` (default; uses `visible$recent`) or
#'   `"all"` (all observations).
#'
#' @return A data frame with columns `tracker`, `lag`, `r` (correlation),
#'   `n` (overlapping pairs). Empty if no lag has enough data.
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' pem_lag_correlations(v)
#'
#' @export
pem_lag_correlations <- function(
  visible,
  trackers = exertion_trackers(),
  lags = 0:4,
  min_pairs = 15L,
  window = c("recent", "all")
) {
  require_visible(visible)
  window <- match.arg(window)
  obs <- if (window == "recent") visible$recent else visible$observations
  available <- intersect(trackers, unique(obs$tracker))
  if (length(available) == 0L) {
    return(empty_pem())
  }

  ex <- obs[obs$tracker %in% available, , drop = FALSE]
  ex <- aggregate(value ~ odate + tracker, ex, max)
  ex_wide <- pivot_wider_simple(ex, names_from = "tracker", values_from = "value")

  stab <- obs[obs$tracker == "Stability Score", , drop = FALSE]
  if (nrow(stab) == 0L) {
    return(empty_pem())
  }
  stab <- aggregate(value ~ odate, stab, mean)
  names(stab)[2L] <- "stab"

  d_range <- range(obs$odate, na.rm = TRUE)
  all_days <- data.frame(odate = seq.Date(d_range[1L], d_range[2L], by = 1L))
  joined <- merge(all_days, ex_wide, by = "odate", all.x = TRUE)
  joined <- merge(joined, stab, by = "odate", all.x = TRUE)
  joined <- joined[order(joined$odate), , drop = FALSE]

  grid <- expand.grid(
    tracker = available,
    lag = as.integer(lags),
    stringsAsFactors = FALSE
  )
  results <- Map(
    function(tr, L) {
      x <- joined[[tr]]
      y <- shift_lead(joined$stab, L)
      ok <- !is.na(x) & !is.na(y)
      n <- sum(ok)
      if (n < min_pairs) {
        return(c(r = NA_real_, n = n))
      }
      r <- suppressWarnings(stats::cor(x[ok], y[ok]))
      c(r = r, n = n)
    },
    grid$tracker,
    grid$lag
  )
  stats <- do.call(rbind, results)
  out <- data.frame(
    tracker = grid$tracker,
    lag = grid$lag,
    r = stats[, "r"],
    n = as.integer(stats[, "n"]),
    stringsAsFactors = FALSE
  )
  out <- out[!is.na(out$r), , drop = FALSE]
  if (nrow(out) == 0L) {
    return(empty_pem())
  }
  rownames(out) <- NULL
  out
}

shift_lead <- function(x, n) {
  if (n == 0L) {
    return(x)
  }
  c(x[-seq_len(n)], rep(NA, n))
}

empty_pem <- function() {
  data.frame(
    tracker = character(),
    lag = integer(),
    r = numeric(),
    n = integer(),
    stringsAsFactors = FALSE
  )
}

#' Personal exertion envelope
#'
#' Bins each day by total demand (sum of demand-tag values) into exertion
#' levels and computes the mean of the *next day's* Stability Score in
#' each bin.
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param trackers Demand trackers. Defaults to [exertion_trackers()].
#' @param breaks Numeric breaks for binning total demand. Default of
#'   `c(-0.5, 0.5, 3.5, 6.5, 9.5, 12.5)` mirrors the Visible Explorer site
#'   (Quiet / Light / Moderate / Busy / Very busy).
#' @param labels Bin labels. Must be one shorter than `breaks`.
#' @param min_n Minimum day-pairs per bin to retain. Defaults to 3.
#' @param window One of `"recent"` (default) or `"all"`.
#'
#' @return A data frame with columns `ex_bin`, `n`, `mean_stab`, `se`.
#'   Empty if fewer than two bins meet `min_n`.
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' exertion_envelope(v)
#'
#' @export
exertion_envelope <- function(
  visible,
  trackers = exertion_trackers(),
  breaks = c(-0.5, 0.5, 3.5, 6.5, 9.5, 12.5),
  labels = c(
    "Quiet (0)",
    "Light (1-3)",
    "Moderate (4-6)",
    "Busy (7-9)",
    "Very busy (10-12)"
  ),
  min_n = 3L,
  window = c("recent", "all")
) {
  require_visible(visible)
  window <- match.arg(window)
  obs <- if (window == "recent") visible$recent else visible$observations
  available <- intersect(trackers, unique(obs$tracker))
  if (length(available) < 2L) {
    return(empty_envelope(labels))
  }

  ex <- obs[obs$tracker %in% available, , drop = FALSE]
  ex <- aggregate(value ~ odate + tracker, ex, max)
  ex_wide <- pivot_wider_simple(ex, names_from = "tracker", values_from = "value")

  stab <- obs[obs$tracker == "Stability Score", , drop = FALSE]
  if (nrow(stab) == 0L) {
    return(empty_envelope(labels))
  }
  stab <- aggregate(value ~ odate, stab, mean)
  names(stab)[2L] <- "stab"

  joined <- merge(ex_wide, stab, by = "odate", all.x = TRUE)
  joined <- joined[order(joined$odate), , drop = FALSE]

  joined$total_ex <- rowSums(joined[, available, drop = FALSE], na.rm = FALSE)
  joined$next_stab <- shift_lead(joined$stab, 1L)

  env <- joined[
    !is.na(joined$total_ex) & !is.na(joined$next_stab),
    ,
    drop = FALSE
  ]
  if (nrow(env) == 0L) {
    return(empty_envelope(labels))
  }
  env$ex_bin <- cut(env$total_ex, breaks = breaks, labels = labels)

  parts <- lapply(split(env, env$ex_bin, drop = FALSE), function(df) {
    n <- nrow(df)
    if (n < min_n) {
      return(NULL)
    }
    data.frame(
      ex_bin = df$ex_bin[1L],
      n = n,
      mean_stab = mean(df$next_stab, na.rm = TRUE),
      se = stats::sd(df$next_stab, na.rm = TRUE) / sqrt(n),
      stringsAsFactors = FALSE
    )
  })
  parts <- parts[!vapply(parts, is.null, logical(1L))]
  if (length(parts) < 2L) {
    return(empty_envelope(labels))
  }
  out <- do.call(rbind, parts)
  rownames(out) <- NULL
  out
}

empty_envelope <- function(labels) {
  data.frame(
    ex_bin = factor(character(), levels = labels),
    n = integer(),
    mean_stab = numeric(),
    se = numeric(),
    stringsAsFactors = FALSE
  )
}

#' Rolling pacing score
#'
#' For each day, compares a `k`-day rolling mean of total demand against a
#' `k`-day rolling mean of Stability Score, both standardised. Negative
#' values mean "pushing past the envelope"; positive values mean "resting
#' within it".
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param trackers Demand trackers. Defaults to [exertion_trackers()].
#' @param k Window length in days. Defaults to 7.
#' @param min_k Minimum non-missing observations within a window. Defaults
#'   to 4.
#' @param window One of `"recent"` (default) or `"all"`.
#'
#' @return A data frame with columns `odate`, `total_ex`, `stab`, `load_k`,
#'   `cap_k`, `pacing` (numeric, scaled). Empty if fewer than two demand
#'   trackers or no Stability Score is available.
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' head(pacing_score(v))
#'
#' @export
pacing_score <- function(
  visible,
  trackers = exertion_trackers(),
  k = 7L,
  min_k = 4L,
  window = c("recent", "all")
) {
  require_visible(visible)
  window <- match.arg(window)
  obs <- if (window == "recent") visible$recent else visible$observations
  available <- intersect(trackers, unique(obs$tracker))
  if (length(available) < 2L || !"Stability Score" %in% obs$tracker) {
    return(empty_pacing())
  }

  ex <- obs[obs$tracker %in% available, , drop = FALSE]
  ex <- aggregate(value ~ odate + tracker, ex, max)
  ex_wide <- pivot_wider_simple(ex, names_from = "tracker", values_from = "value")

  stab <- obs[obs$tracker == "Stability Score", , drop = FALSE]
  stab <- aggregate(value ~ odate, stab, mean)
  names(stab)[2L] <- "stab"

  d_range <- range(obs$odate, na.rm = TRUE)
  all_days <- data.frame(odate = seq.Date(d_range[1L], d_range[2L], by = 1L))
  daily <- merge(all_days, ex_wide, by = "odate", all.x = TRUE)
  daily <- merge(daily, stab, by = "odate", all.x = TRUE)
  daily <- daily[order(daily$odate), , drop = FALSE]

  daily$total_ex <- rowSums(daily[, available, drop = FALSE], na.rm = FALSE)
  daily$load_k <- roll_mean(daily$total_ex, k = k, min_k = min_k)
  daily$cap_k <- roll_mean(daily$stab, k = k, min_k = min_k)
  daily$pacing <- z_scale(daily$cap_k) - z_scale(daily$load_k)

  out <- daily[,
    c("odate", available, "stab", "total_ex", "load_k", "cap_k", "pacing"),
    drop = FALSE
  ]
  rownames(out) <- NULL
  out
}

roll_mean <- function(x, k = 7L, min_k = 4L) {
  n <- length(x)
  if (n == 0L) {
    return(numeric())
  }
  finite <- !is.na(x)
  zero_filled <- replace(x, !finite, 0)
  cs_sum <- c(0, cumsum(zero_filled))
  cs_n <- c(0, cumsum(finite))
  hi <- seq_len(n)
  lo <- pmax(1L, hi - k + 1L)
  sums <- cs_sum[hi + 1L] - cs_sum[lo]
  counts <- cs_n[hi + 1L] - cs_n[lo]
  out <- rep(NA_real_, n)
  ok <- counts >= min_k
  out[ok] <- sums[ok] / counts[ok]
  out
}

z_scale <- function(x) {
  m <- mean(x, na.rm = TRUE)
  s <- stats::sd(x, na.rm = TRUE)
  if (is.na(s) || s == 0) rep(0, length(x)) else (x - m) / s
}

empty_pacing <- function() {
  data.frame(
    odate = as.Date(character()),
    stab = numeric(),
    total_ex = numeric(),
    load_k = numeric(),
    cap_k = numeric(),
    pacing = numeric()
  )
}
