function match_reference(starts,ref;seconds=10)
    out=fill(NaN,length(starts)); isnothing(ref)&&return out
    ok=isfinite.(ref.time).&isfinite.(ref.hr).&(ref.hr.>0); t=ref.time[ok]; h=ref.hr[ok]
    isempty(t)&&return out; ord=sortperm(t); t=t[ord]; h=h[ord]; cs=vcat(0.,cumsum(h))
    for i in eachindex(starts)
        a=searchsortedfirst(t,starts[i]); b=searchsortedfirst(t,starts[i]+seconds*1000)
        if b>a; out[i]=(cs[b]-cs[a])/(b-a); end
    end
    out
end
