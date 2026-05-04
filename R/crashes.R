#' Crash episodes
#'
#' Treats each consecutive run of `Crash` days as one episode and labels
#' it by run length (mild = 1 day, moderate = 2-3 days, severe = 4+).
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param mild Maximum length (inclusive) for a "Mild" episode. Defaults
#'   to 1.
#' @param moderate Maximum length (inclusive) for a "Moderate" episode.
#'   Defaults to 3.
#' @param window One of `"recent"` (default) or `"all"`.
#'
#' @return A data frame with columns `start` (Date), `length` (integer
#'   days) and `severity` (ordered factor with levels `"Mild"`,
#'   `"Moderate"`, `"Severe"`). Empty if no crash episodes are logged.
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' crash_episodes(v)
#'
#' @export
crash_episodes <- function(
  visible,
  mild = 1L,
  moderate = 3L,
  window = c("recent", "all")
) {
  require_visible(visible)
  window <- match.arg(window)
  obs <- if (window == "recent") visible$recent else visible$observations
  cr <- obs[obs$tracker == "Crash" & !is.na(obs$value), , drop = FALSE]
  if (nrow(cr) == 0L) {
    return(empty_crashes())
  }

  daily <- aggregate(value ~ odate, cr, max)
  full <- merge(
    data.frame(odate = seq.Date(min(cr$odate), max(cr$odate), by = 1L)),
    daily,
    by = "odate",
    all.x = TRUE
  )
  full <- full[order(full$odate), , drop = FALSE]
  full$crashed <- !is.na(full$value) & full$value > 0
  if (!any(full$crashed)) {
    return(empty_crashes())
  }

  episodes <- rle_episodes(full$crashed, full$odate)
  episodes$severity <- cut(
    episodes$length,
    breaks = c(0L, mild, moderate, .Machine$integer.max),
    labels = c("Mild", "Moderate", "Severe"),
    right = TRUE
  )
  episodes <- episodes[, c("start", "length", "severity"), drop = FALSE]
  rownames(episodes) <- NULL
  episodes
}

empty_crashes <- function() {
  data.frame(
    start = as.Date(character()),
    length = integer(),
    severity = factor(character(), levels = c("Mild", "Moderate", "Severe"))
  )
}
