function detect_patterns(data,fs;seconds=10)
    n=round(Int,fs*seconds); k=length(data)÷n; k>0||error("Recording shorter than one window")
    s=zeros(k)
    for i in 1:k
        x=@view data[(i-1)*n+1:i*n]; m=sum(x)/n; s[i]=sqrt(sum((x.-m).^2)/(n-1))
    end
    mad=sum(abs.(s.-sum(s)/k))/k
    flags=[round(v)<15 ? 3 : round(v)>2*mad ? 2 : 1 for v in s]
    (flags=flags,sd=s,thresholds=(15,2*mad),n=n)
end
