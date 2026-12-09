# Polynomial least squares, using base linear algebra (no ready-made detrending).
remove_nonlinear_trend <- function(x,order=3) {
  t <- seq(-1,1,length.out=length(x)); A <- outer(t,0:order,'^')
  x-as.vector(A %*% qr.solve(A,x))
}
# Local polynomial smoothing with centered windows and polynomial edge fits.
savgol_manual <- function(x,window=11,order=3) {
  stopifnot(window%%2==1,window>order,length(x)>=window)
  n <- length(x); h <- (window-1)/2; t <- -h:h
  A <- outer(t,0:order,'^'); weights <- qr.solve(crossprod(A),base::t(A))
  y <- numeric(n)
  for(i in seq_len(n)) {
    s <- max(1,min(i-h,n-window+1)); idx <- s:(s+window-1)
    y[i] <- sum(as.vector(((i-s-h)^(0:order)) %*% weights)*x[idx])
  }; y
}
