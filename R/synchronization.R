# Average positive reference HR within each half-open window [start,start+duration).
match_reference <- function(starts,ref,seconds=10) {
  out <- rep(NA_real_,length(starts)); if(is.null(ref)) return(out)
  good <- is.finite(ref$time)&is.finite(ref$hr)&ref$hr>0
  t <- ref$time[good]; h <- ref$hr[good]; if(!length(t)) return(out)
  ord <- order(t); t <- t[ord]; h <- h[ord]
  # findInterval with left.open counts values strictly less than boundary.
  a <- findInterval(starts,t,left.open=TRUE); b <- findInterval(starts+seconds*1000,t,left.open=TRUE)
  cs <- c(0,cumsum(h)); ok <- b>a
  out[ok] <- (cs[b[ok]+1]-cs[a[ok]+1])/(b[ok]-a[ok]); out
}
