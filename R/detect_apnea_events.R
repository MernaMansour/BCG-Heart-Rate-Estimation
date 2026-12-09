# Optional replication of the supplied low-variability heuristic, not a clinical diagnosis.
apnea_events <- function(data,time,fs,thresh=.3) {
  n <- round(10*fs); k <- floor(length(data)/(3*n)); out <- list()
  for(i in seq_len(k)) {
    starts <- (i-1)*3*n+(0:2)*n+1
    s <- sapply(starts,function(j) {x <- data[j:(j+n-1)]; m <- sum(x)/n; sqrt(sum((x-m)^2)/(n-1))})
    for(j in starts[s<=thresh*sum(s)/3]) out[[length(out)+1]] <- data.frame(start_ms=time[j],end_ms=time[j+n-1])
  }
  if(!length(out)) return(data.frame(start_ms=numeric(),end_ms=numeric()))
  do.call(rbind,out)
}
