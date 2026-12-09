function wavelet_filters()
    lo=vcat(zeros(8),[.1767766952966369,.5303300858899106,.5303300858899106,.1767766952966369],zeros(8))
    dec=[-.000679744372783699,.002039233118351097,.005060319219611981,-.020618912641105536,-.014112787930175844,.09913478249423216,.012300136269419315,-.32019196836077857,.002050022711569886,.9421257006782068,.9421257006782068,.002050022711569886,-.32019196836077857,.012300136269419315,.09913478249423216,-.014112787930175844,-.020618912641105536,.005060319219611981,.002039233118351097,-.000679744372783699]
    (lo=lo./sqrt(2),hi=dec.*(-1).^(0:19)./sqrt(2))
end
function circular_filter(x,h,step;adjoint=false)
    n=length(x); out=zeros(n)
    for k in eachindex(h)
        h[k]==0&&continue; shift=(k-1)*step*(adjoint ? -1 : 1)
        for i in 1:n; out[i]+=h[k]*x[mod1(i-shift,n)]; end
    end
    out
end
function modwt(x,J=4)
    @assert length(x)>=20&&1<=J<=floor(log2(length(x)))
    h=wavelet_filters(); v=x; w=Vector{Vector{Float64}}()
    for j in 1:J
        push!(w,circular_filter(v,h.hi,2^(j-1))); v=circular_filter(v,h.lo,2^(j-1))
    end
    push!(w,v); w
end
