# Run from this R directory: Rscript main.R sample ../data/sample_data.csv
for(f in c('load_data','detect_body_movements','band_pass_filtering','modwt','modwt_mra','detect_peaks','beat_to_beat','compute_vitals','synchronization','evaluation','visualization','remove_nonlinear_trend','detect_apnea_events','data_subplot')) source(paste0(f,'.R'))
process_recording <- function(d,subject,recording,ref=d$reference,mpd=1) {
  t0 <- proc.time()[3]; x <- d$signal; fs <- d$fs
  stopifnot(all(is.finite(x)),all(is.finite(d$time)),all(diff(d$time)>0))
  movement <- detect_patterns(x,fs)
  cardiac <- band_pass_filtering(x,fs,'bcg')
  # Filter at native rate, then interpolate band-limited cardiac signal to 50 Hz.
  time <- d$time[1]+seq(0,floor((tail(d$time,1)-d$time[1])/20))*20
  cardiac <- approx(d$time,cardiac,xout=time)$y
  smooth <- modwt_mra(modwt(cardiac,4),TRUE)
  rates <- vitals(smooth,time,50,mpd=mpd)
  k <- nrow(rates); flags <- movement$flags[seq_len(k)]
  rates$hr[is.na(flags)|flags!=1] <- NA_real_
  data.frame(subject=subject,recording=recording,start_ms=rates$start,estimated_hr=rates$hr,reference_hr=match_reference(rates$start,ref),flag=flags,elapsed_seconds=unname(proc.time()[3]-t0))
}
args <- commandArgs(TRUE); if(length(args)<2) stop('Usage: Rscript main.R sample CSV | full DATA_ROOT [output_dir]')
out <- if(length(args)>=3) args[3] else '../results/R'; dir.create(out,recursive=TRUE,showWarnings=FALSE)
if(args[1]=='sample') {
  res <- process_recording(load_sample_data(args[2]),'sample','sample')
} else if(args[1]=='full') {
  files <- list.files(args[2],pattern='_BCG\\.csv$',recursive=TRUE,full.names=TRUE)
  if(!length(files)) stop('No BCG recordings found')
  rows <- list(); errors <- character()
  for(f in files) {
    id <- sub('_BCG\\.csv$','',basename(f)); subject <- sub('_.*','',id)
    rr <- file.path(dirname(dirname(f)),'Reference','RR',paste0(id,'_RR.csv'))
    cat('Processing',id,'\n')
    tryCatch({d <- load_bcg_data(f); ref <- if(file.exists(rr)) load_reference_data(rr) else NULL; rows[[length(rows)+1]] <- process_recording(d,subject,id,ref)},error=function(e) errors <<- c(errors,paste(id,conditionMessage(e))))
  }
  writeLines(errors,file.path(out,'errors.txt')); if(!length(rows)) stop('No recordings processed'); res <- do.call(rbind,rows)
} else stop('Unknown mode')
write.csv(res,file.path(out,'window_results.csv'),row.names=FALSE)
summary <- do.call(rbind,lapply(split(res,res$subject),function(d) metrics(d$reference_hr,d$estimated_hr)))
write.csv(summary,file.path(out,'subject_metrics.csv')); write.csv(t(metrics(res$reference_hr,res$estimated_hr)),file.path(out,'pooled_metrics.csv'),row.names=FALSE)
plot_agreement(res$reference_hr,res$estimated_hr,out); print(summary)
