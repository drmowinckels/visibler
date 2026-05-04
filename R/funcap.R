#' Daily Funcap-27 values by domain
#'
#' Extracts FUNCAP-27 entries (categories prefixed `"Funcap_"`), strips the
#' prefix to give a clean domain label, and averages by day. Optionally
#' returns the domains ordered by recent mean (most-limited first).
#'
#' @param visible A `visible` object from [prepare_visible()].
#' @param recent_days Window in days for the "recent mean" used to order
#'   domains. Defaults to 30.
#'
#' @return A data frame with columns `odate`, `domain` (ordered factor by
#'   recent mean) and `value` (numeric daily mean). Empty data frame if
#'   no Funcap entries are present.
#'
#' @examples
#' v <- prepare_visible(visible_data)
#' head(funcap_daily(v))
#'
#' @export
funcap_daily <- function(visible, recent_days = 30L) {
  require_visible(visible)
  obs <- visible$observations
  fc <- obs[grepl("^Funcap_", obs$category) & !is.na(obs$value), , drop = FALSE]
  if (nrow(fc) == 0L) {
    return(data.frame(
      odate = as.Date(character()),
      domain = factor(character()),
      value = numeric()
    ))
  }
  fc$domain <- sub("^Funcap_", "", fc$category)
  daily <- aggregate(value ~ domain + odate, fc, mean)

  recent_cut <- max(daily$odate) - recent_days
  recent_means <- aggregate(
    value ~ domain,
    daily[daily$odate >= recent_cut, , drop = FALSE],
    mean
  )
  recent_means <- recent_means[order(-recent_means$value), , drop = FALSE]

  daily$domain <- factor(daily$domain, levels = recent_means$domain)
  daily <- daily[
    order(daily$domain, daily$odate),
    c("domain", "odate", "value"),
    drop = FALSE
  ]
  rownames(daily) <- NULL
  daily
}
