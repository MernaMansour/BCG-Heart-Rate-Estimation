function vitals(sig,time,fs;seconds=10,mpd=1)
    n=round(Int,fs*seconds); k=length(sig)÷n; hr=fill(NaN,k)
    for i in 1:k
        idx=(i-1)*n+1:i*n; hr[i]=compute_rate(sig[idx],time[idx];mpd=mpd)
    end
    DataFrame(start=time[1:n:k*n],hr=hr)
end
