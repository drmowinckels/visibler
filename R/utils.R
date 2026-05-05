#' Centred rolling mean with a minimum coverage requirement
#'
#' Window is `2 * half + 1` wide, centred on each position. Returns `NA`
#' for positions whose window has fewer than `min_n` non-missing values.
#' Vectorised via cumulative sums.
#'
#' @noRd
centred_smooth <- function(x, half = 3L, min_n = 4L) {
  n <- length(x)
  if (n == 0L) {
    return(numeric())
  }
  finite <- !is.na(x)
  zero_filled <- replace(x, !finite, 0)
  cs_sum <- c(0, cumsum(zero_filled))
  cs_n <- c(0, cumsum(finite))
  i <- seq_len(n)
  lo <- pmax(1L, i - half)
  hi <- pmin(n, i + half)
  sums <- cs_sum[hi + 1L] - cs_sum[lo]
  counts <- cs_n[hi + 1L] - cs_n[lo]
  out <- rep(NA_real_, n)
  ok <- counts >= min_n
  out[ok] <- sums[ok] / counts[ok]
  out
}

#' Minimal wide pivot built on stats::reshape
#'
#' Internal `tidyr::pivot_wider` replacement. Caller is responsible for
#' ensuring `(id_cols, names_from)` is unique; otherwise `stats::reshape`
#' silently keeps the first matching row.
#'
#' Differs from `tidyr::pivot_wider` in two ways: (1) duplicates are not
#' aggregated, (2) new columns are returned in alphabetical order of the
#' `names_from` values, not in order of first appearance.
#'
#' @noRd
pivot_wider_simple <- function(data, names_from, values_from) {
  data <- as.data.frame(data)
  if (!names_from %in% names(data)) {
    cli::cli_abort("Column {.field {names_from}} not found in {.arg data}.")
  }
  if (!values_from %in% names(data)) {
    cli::cli_abort("Column {.field {values_from}} not found in {.arg data}.")
  }
  id_cols <- setdiff(names(data), c(names_from, values_from))
  if (length(id_cols) == 0L) {
    cli::cli_abort(
      "{.arg data} needs at least one column besides \\
       {.field {names_from}} and {.field {values_from}} to act as id."
    )
  }
  if (anyDuplicated(data[, c(id_cols, names_from), drop = FALSE]) > 0L) {
    cli::cli_abort(
      "Duplicate {.field {c(id_cols, names_from)}} combinations; \\
       aggregate before pivoting."
    )
  }
  out <- stats::reshape(
    data,
    idvar = id_cols,
    timevar = names_from,
    v.names = values_from,
    direction = "wide"
  )
  prefix <- paste0(values_from, ".")
  nm <- names(out)
  hit <- startsWith(nm, prefix)
  nm[hit] <- substring(nm[hit], nchar(prefix) + 1L)
  names(out) <- nm
  attr(out, "reshapeWide") <- NULL
  rownames(out) <- NULL
  out
}
