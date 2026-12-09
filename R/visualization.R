plot_agreement <- function(ref,est,outdir) {
  ok <- is.finite(ref)&is.finite(est)&ref>0&est>0; x <- ref[ok]; y <- est[ok]
  if(length(x)<2) return(invisible(NULL)); m <- metrics(x,y)
  png(file.path(outdir,'regression.png'),1000,800); plot(x,y,pch=16,cex=.4,xlab='Reference HR (BPM)',ylab='Estimated HR (BPM)'); abline(0,1,lty=2); if(is.finite(m['slope'])) abline(m['intercept'],m['slope'],col='blue'); dev.off()
  png(file.path(outdir,'bland_altman.png'),1000,800); plot((x+y)/2,y-x,pch=16,cex=.4,xlab='Mean HR (BPM)',ylab='Estimated - reference (BPM)'); abline(h=m[c('bias','loa_lower','loa_upper')],lty=c(1,2,2)); dev.off()
}
