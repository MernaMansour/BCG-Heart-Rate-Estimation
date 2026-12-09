# Adapted from uploaded Marcos Duarte detect_peaks v1.0.4 (MIT).
function detect_peaks(x;mph=nothing,mpd=1,threshold=0,edge="rising",kpsh=false,valley=false)
    length(x)<3&&return Int[]; valley&&(x=-x); idx=Int[]
    for i in 2:length(x)-1
        all(isfinite,@view x[i-1:i+1])||continue
        l=x[i]-x[i-1]; r=x[i+1]-x[i]
        good=edge=="rising" ? l>0&&r<=0 : edge=="falling" ? l>=0&&r<0 : edge=="both" ? (l>0&&r<=0)||(l>=0&&r<0) : edge=="strict" ? l>0&&r<0 : error("Invalid edge")
        good||continue; !isnothing(mph)&&x[i]<mph&&continue
        threshold>0&&min(l,-r)<threshold&&continue; push!(idx,i)
    end
    if mpd>1&&!isempty(idx)
        sort!(idx;by=i->(x[i],i),rev=true); removed=falses(length(idx))
        for k in eachindex(idx)
            removed[k]&&continue
            for j in eachindex(idx)
                if abs(idx[j]-idx[k])<=mpd&&(!kpsh||x[idx[j]]<x[idx[k]]); removed[j]=true; end
            end
            removed[k]=false
        end
        idx=sort(idx[.!removed])
    end
    idx
end
