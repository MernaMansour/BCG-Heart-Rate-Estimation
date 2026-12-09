function compute_rate(beats,time;mpd=1)
    idx=detect_peaks(beats;mpd=mpd); length(idx)<2&&return NaN
    intervals=diff(time[idx]); m=sum(intervals)/length(intervals)
    isfinite(m)&&m>0 ? round(60000/m;digits=2) : NaN
end
