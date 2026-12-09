# Adapted from uploaded Marcos Duarte detect_peaks v1.0.4 (MIT).
detect_peaks <- function(x,mph=NULL,mpd=1,threshold=0,edge='rising',kpsh=FALSE,valley=FALSE) {
  if(length(x)<3) return(integer()); if(valley) x <- -x
  i <- 2:(length(x)-1); l <- x[i]-x[i-1]; r <- x[i+1]-x[i]
  good <- switch(edge,rising=l>0&r<=0,falling=l>=0&r<0,both=(l>0&r<=0)|(l>=0&r<0),strict=l>0&r<0,stop('Invalid edge'))
  i <- i[which(good & is.finite(x[i-1]) & is.finite(x[i]) & is.finite(x[i+1]))]
  if(!is.null(mph)) i <- i[x[i]>=mph]
  if(threshold>0) i <- i[pmin(x[i]-x[i-1],x[i]-x[i+1])>=threshold]
  if(mpd>1 && length(i)) {
    i <- i[order(x[i],i,decreasing=TRUE)]; removed <- rep(FALSE,length(i))
    for(k in seq_along(i)) if(!removed[k]) {
      close <- abs(i-i[k])<=mpd
      if(kpsh) close <- close & x[i]<x[i[k]]
      removed <- removed|close; removed[k] <- FALSE
    }
    i <- sort(i[!removed])
  }
  i
}
