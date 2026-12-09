using LinearAlgebra
function remove_nonlinear_trend(x,order=3)
    t=range(-1.,1.;length=length(x)); A=[v^j for v in t,j in 0:order]; x-A*(A\x)
end
function savgol_manual(x,window=11,order=3)
    @assert isodd(window)&&window>order&&length(x)>=window
    n=length(x); h=(window-1)÷2; A=[Float64(v)^j for v in -h:h,j in 0:order]; weights=(A'*A)\A'; y=zeros(n)
    for i in 1:n
        s=clamp(i-h,1,n-window+1); q=[Float64(i-s-h)^j for j in 0:order]
        y[i]=sum((q'*weights)[:].*x[s:s+window-1])
    end
    y
end
