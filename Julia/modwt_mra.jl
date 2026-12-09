function modwt_mra(w;smooth_only=false)
    J=length(w)-1; h=wavelet_filters(); s=w[end]
    for j in J:-1:1; s=circular_filter(s,h.lo,2^(j-1);adjoint=true); end
    smooth_only&&return s
    out=Vector{Vector{Float64}}()
    for j in 1:J
        v=circular_filter(w[j],h.hi,2^(j-1);adjoint=true)
        for k in j-1:-1:1; v=circular_filter(v,h.lo,2^(k-1);adjoint=true); end
        push!(out,v)
    end
    push!(out,s); out
end
