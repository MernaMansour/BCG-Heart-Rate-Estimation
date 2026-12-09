# Reference SD/MAD rule; preserve window positions rather than concatenate samples.
detect_patterns <- function(data, fs, seconds=10) {
  n <- round(fs*seconds); k <- floor(length(data)/n)
  if(k<1) stop('Recording shorter than one window')
  s <- numeric(k)
  for(i in seq_len(k)) {
    x <- data[((i-1)*n+1):(i*n)]; m <- sum(x)/n
    s[i] <- sqrt(sum((x-m)^2)/(n-1))
  }
  mad <- sum(abs(s-sum(s)/k))/k
  flags <- ifelse(round(s)<15,3L,ifelse(round(s)>2*mad,2L,1L))
  list(flags=flags, sd=s, thresholds=c(15,2*mad), n=n)
}
