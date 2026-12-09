# bior3.9 reconstruction filters (PyWavelets convention), scaled by sqrt(2).
wavelet_filters <- function() {
  lo <- c(rep(0,8),.1767766952966369,.5303300858899106,.5303300858899106,.1767766952966369,rep(0,8))
  dec <- c(-.000679744372783699,.002039233118351097,.005060319219611981,-.020618912641105536,-.014112787930175844,.09913478249423216,.012300136269419315,-.32019196836077857,.002050022711569886,.9421257006782068,.9421257006782068,.002050022711569886,-.32019196836077857,.012300136269419315,.09913478249423216,-.014112787930175844,-.020618912641105536,.005060319219611981,.002039233118351097,-.000679744372783699)
  list(lo=lo/sqrt(2),hi=dec*(-1)^(0:19)/sqrt(2))
}
# Circular convolution is equivalent to the reference FFT multiplication.
circular_filter <- function(x,h,step,adjoint=FALSE) {
  n <- length(x); j <- seq_len(n)-1; out <- numeric(n)
  for(k in which(h!=0)) {
    shift <- (k-1)*step*if(adjoint) -1 else 1
    out <- out+h[k]*x[(j-shift)%%n+1L]
  }
  out
}
modwt <- function(x,J=4) {
  stopifnot(length(x)>=20,J>=1,J<=floor(log2(length(x))))
  h <- wavelet_filters(); v <- x; w <- vector('list',J+1)
  for(j in seq_len(J)) {
    w[[j]] <- circular_filter(v,h$hi,2^(j-1))
    v <- circular_filter(v,h$lo,2^(j-1))
  }
  w[[J+1]] <- v; w
}
