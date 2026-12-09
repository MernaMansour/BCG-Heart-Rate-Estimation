vitals <- function(sig,time,fs,seconds=10,mpd=1) {
  n <- round(fs*seconds); k <- floor(length(sig)/n)
  hr <- rep(NA_real_,k)
  for(i in seq_len(k)) {
    idx <- ((i-1)*n+1):(i*n); hr[i] <- compute_rate(sig[idx],time[idx],mpd)
  }
  data.frame(start=time[seq_len(k)*n-n+1],hr=hr)
}
