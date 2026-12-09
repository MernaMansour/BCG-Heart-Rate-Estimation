function data_subplot(raw,cardiac,breathing,smooth,fs,outfile;start=50,stop=100)
    n=min(length(raw),length(cardiac),length(breathing),length(smooth)); i=max(1,round(Int,start*fs)+1):min(n,round(Int,stop*fs)); isempty(i)&&return
    normsig(x)=begin s=sqrt(sum(x.^2)); s>0 ? x./s : x end
    t=(i.-1)./fs; a=normsig(raw); b=normsig(cardiac); c=normsig(breathing); d=normsig(smooth)
    p1=plot(t,a[i];label="Raw",xlabel="Seconds"); p2=plot(t,b[i];label="Cardiac",xlabel="Seconds"); plot!(p2,t,d[i];label="Smooth"); p3=plot(t,c[i];label="Respiratory",xlabel="Seconds")
    savefig(plot(p1,p2,p3;layout=(3,1),size=(1000,800)),outfile)
end
