# Regularized incomplete beta via continued fraction; two-sided Pearson p-value.
beta_cf <- function(a,b,x) {
  tiny <- 1e-300; guard <- function(v) if(abs(v)<tiny) tiny else v
  c <- 1; d <- 1/guard(1-(a+b)*x/(a+1)); h <- d
  for(m in 1:10000) {
    aa <- m*(b-m)*x/((a+2*m-1)*(a+2*m))
    d <- 1/guard(1+aa*d); c <- guard(1+aa/c); h <- h*d*c
    aa <- -(a+m)*(a+b+m)*x/((a+2*m)*(a+2*m+1))
    d <- 1/guard(1+aa*d); c <- guard(1+aa/c); delta <- d*c; h <- h*delta
    if(abs(delta-1)<1e-12) break
  }; h
}
log_gamma <- function(z) {
  p <- c(676.5203681218851,-1259.1392167224028,771.3234287776531,-176.6150291621406,12.507343278686905,-.13857109526572012,9.984369578019572e-6,1.5056327351493116e-7)
  if(z<.5) return(log(pi)-log(sin(pi*z))-log_gamma(1-z))
  z <- z-1; x <- .99999999999980993+sum(p/(z+seq_along(p))); t <- z+7.5
  .5*log(2*pi)+(z+.5)*log(t)-t+log(x)
}
ibeta <- function(x,a,b) {
  if(x<=0) return(0); if(x>=1) return(1)
  f <- exp(log_gamma(a+b)-log_gamma(a)-log_gamma(b)+a*log(x)+b*log1p(-x))
  if(x<(a+1)/(a+b+2)) f*beta_cf(a,b,x)/a else 1-f*beta_cf(b,a,1-x)/b
}
metrics <- function(ref,est) {
  ok <- is.finite(ref)&is.finite(est)&ref>0&est>0; x <- ref[ok]; y <- est[ok]; n <- length(x)
  out <- c(n=n,MAE=NA,RMSE=NA,MAPE=NA,r=NA,p=NA,bias=NA,loa_lower=NA,loa_upper=NA,slope=NA,intercept=NA)
  if(!n) return(out)
  d <- y-x; bias <- sum(d)/n; out[c('MAE','RMSE','MAPE','bias')] <- c(sum(abs(d))/n,sqrt(sum(d^2)/n),100*sum(abs(d/x))/n,bias)
  if(n>1) {
    s <- sqrt(sum((d-bias)^2)/(n-1)); out[c('loa_lower','loa_upper')] <- bias+c(-1,1)*1.96*s
    mx <- sum(x)/n; my <- sum(y)/n; xx <- sum((x-mx)^2); yy <- sum((y-my)^2); xy <- sum((x-mx)*(y-my))
    if(xx>0) {out['slope'] <- xy/xx; out['intercept'] <- my-out['slope']*mx}
    if(xx>0&&yy>0) {r <- max(-1,min(1,xy/sqrt(xx*yy))); out['r'] <- r; if(n>2) out['p'] <- ibeta(1-r*r,(n-2)/2,.5)}
  }; out
}
