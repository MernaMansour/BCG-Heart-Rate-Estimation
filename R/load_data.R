load_sample_data <- function(path) {
  d <- read.csv(path, check.names=FALSE)
  t <- as.numeric(d$epoch)
  list(signal=as.numeric(d$raw_data_sleepMat), time=t, fs=1000/median(diff(t)),
       reference=data.frame(time=t, hr=as.numeric(d$PulseOximeter_results)))
}
load_bcg_data <- function(path) {
  d <- read.csv(path, fill=TRUE, check.names=FALSE)
  fs <- as.numeric(d$fs[1]); t0 <- as.numeric(d$Timestamp[1]); x <- as.numeric(d$BCG)
  stopifnot(is.finite(fs), fs>10, is.finite(t0), all(is.finite(x)))
  list(signal=x, time=t0+(seq_along(x)-1)*1000/fs, fs=fs, reference=NULL)
}
load_reference_data <- function(path) {
  d <- read.csv(path, check.names=FALSE)
  t <- as.POSIXct(d$Timestamp, format='%Y/%m/%d %H:%M:%S', tz='Asia/Shanghai')
  data.frame(time=as.numeric(t)*1000, hr=as.numeric(d[['Heart Rate']]))
}
