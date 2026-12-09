# Adjoint reconstruction as used in the supplied Python MRA (not a claim of perfect reconstruction).
modwt_mra <- function(w,smooth_only=FALSE) {
  J <- length(w)-1; h <- wavelet_filters()
  s <- w[[J+1]]
  for(j in J:1) s <- circular_filter(s,h$lo,2^(j-1),TRUE)
  if(smooth_only) return(s)
  out <- vector('list',J+1)
  for(j in seq_len(J)) {
    v <- circular_filter(w[[j]],h$hi,2^(j-1),TRUE)
    if(j>1) for(k in (j-1):1) v <- circular_filter(v,h$lo,2^(k-1),TRUE)
    out[[j]] <- v
  }
  out[[J+1]] <- s; out
}
