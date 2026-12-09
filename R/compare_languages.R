# Execute after both languages have processed the same dataset and configuration.
source('evaluation.R')
args <- commandArgs(TRUE); stopifnot(length(args)>=2)
a <- read.csv(args[1],colClasses=c(subject='character',recording='character')); b <- read.csv(args[2],colClasses=c(subject='character',recording='character'))
keys <- c('subject','recording','start_ms'); d <- merge(a,b,by=keys,suffixes=c('_R','_Julia'))
keep <- is.finite(d$estimated_hr_R)&is.finite(d$estimated_hr_Julia)&is.finite(d$reference_hr_R)&is.finite(d$reference_hr_Julia)&abs(d$reference_hr_R-d$reference_hr_Julia)<1e-6
v <- d[keep,]; print(rbind(R=metrics(v$reference_hr_R,v$estimated_hr_R),Julia=metrics(v$reference_hr_R,v$estimated_hr_Julia)))
cat('Matched valid windows:',nrow(v),'\n')
if(nrow(v)) cat('Maximum absolute difference between languages:',max(abs(v$estimated_hr_R-v$estimated_hr_Julia)),'BPM\n')
for(z in list(R=a,Julia=b)) print(sum(unique(z[c('recording','elapsed_seconds')])$elapsed_seconds))
