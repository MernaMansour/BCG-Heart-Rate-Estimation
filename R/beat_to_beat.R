compute_rate <- function(beats,time,mpd=1) {
  idx <- detect_peaks(beats,mpd=mpd)
  if(length(idx)<2) return(NA_real_)
  intervals <- diff(time[idx]); m <- sum(intervals)/length(intervals)
  if(!is.finite(m)||m<=0) return(NA_real_)
  round(60000/m,2)
}
