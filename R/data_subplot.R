# Optional illustrative plot of the original four signal streams.
data_subplot <- function(raw,cardiac,breathing,smooth,fs,outfile,start=50,end=100) {
  n <- min(length(raw),length(cardiac),length(breathing),length(smooth)); i <- seq.int(max(1,round(start*fs)+1),min(n,round(end*fs)))
  if(!length(i)||max(i)>n||min(i)<1||end<=start||start*fs>=n) return(invisible(NULL))
  norm <- function(x) {s <- sqrt(sum(x^2)); if(s>0) x/s else x}
  t <- (i-1)/fs; a <- norm(raw); b <- norm(cardiac); br <- norm(breathing); d <- norm(smooth)
  png(outfile,1200,900); par(mfrow=c(3,1),mar=c(4,4,2,1))
  plot(t,a[i],type='l',xlab='Seconds',ylab='Raw'); plot(t,b[i],type='l',xlab='Seconds',ylab='Cardiac',ylim=range(c(b[i],d[i]))); lines(t,d[i],col='red'); plot(t,br[i],type='l',xlab='Seconds',ylab='Respiratory'); dev.off()
}
