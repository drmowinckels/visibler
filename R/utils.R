pivot_wider_simple <- function(data, names_from, values_from) {
  data <- as.data.frame(data)
  id_cols <- setdiff(names(data), c(names_from, values_from))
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
