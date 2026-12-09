# Chebyshev-I analog prototype, frequency prewarping, bilinear transform.
rootpoly <- function(roots) {
  p <- 1+0i
  for(r in roots) p <- c(p,0)-r*c(0,p)
  Re(p)
}
cheby_manual <- function(n,ripple,cutoff,fs,high=FALSE) {
  stopifnot(cutoff>0, cutoff<fs/2)
  eps <- sqrt(10^(ripple/10)-1); mu <- asinh(1/eps)/n
  theta <- pi*(2*seq_len(n)-1)/(2*n)
  poles <- -sinh(mu)*sin(theta)+1i*cosh(mu)*cos(theta)
  w <- 2*fs*tan(pi*cutoff/fs)
  poles <- if(high) w/poles else w*poles
  p <- (2*fs+poles)/(2*fs-poles)
  z <- rep(if(high) 1 else -1,n)
  a <- rootpoly(p); b <- rootpoly(z)
  q <- if(high) (-1)^(0:n) else rep(1,n+1)
  gain <- if(n%%2==0) 10^(-ripple/20) else 1
  b <- b*gain*sum(a*q)/sum(b*q)
  list(b=b,a=a)
}
# Direct-form II transposed recurrence; initialize at constant-input steady state.
iir_pass <- function(x,b,a) {
  n <- length(a)-1; b <- b/a[1]; a <- a/a[1]
  y0 <- x[1]*sum(b)/sum(a); z <- numeric(n)
  for(k in n:1) z[k] <- b[k+1]*x[1]-a[k+1]*y0+if(k<n) z[k+1] else 0
  y <- numeric(length(x))
  for(i in seq_along(x)) {
    u <- x[i]; v <- b[1]*u+z[1]; y[i] <- v
    if(n>1) for(k in seq_len(n-1)) z[k] <- z[k+1]+b[k+1]*u-a[k+1]*v
    z[n] <- b[n+1]*u-a[n+1]*v
  }
  y
}
filtfilt_manual <- function(x,b,a) {
  p <- 3*max(length(a),length(b)); n <- length(x)
  if(n<=p) stop('Signal too short for padding')
  u <- c(2*x[1]-x[(p+1):2],x,2*x[n]-x[(n-1):(n-p)])
  y <- rev(iir_pass(rev(iir_pass(u,b,a)),b,a))
  y[(p+1):(p+n)]
}
band_pass_filtering <- function(data,fs,filter_type='bcg') {
  cut <- switch(filter_type,bcg=c(2.5,5),breath=c(.01,.4),NULL)
  if(is.null(cut)) return(data)
  h <- cheby_manual(2,.5,cut[1],fs,TRUE); l <- cheby_manual(4,.5,cut[2],fs)
  filtfilt_manual(filtfilt_manual(data,h$b,h$a),l$b,l$a)
}
