using Plots
function plot_agreement(ref,est,outdir)
    ok=isfinite.(ref).&isfinite.(est).&(ref.>0).&(est.>0); x=ref[ok]; y=est[ok]; length(x)<2&&return
    m=metrics(x,y); a,b=extrema(x)
    fig=scatter(x,y;markersize=2,label="Paired windows",xlabel="Reference HR (BPM)",ylabel="Estimated HR (BPM)"); plot!(fig,[a,b],[a,b];label="Identity",linestyle=:dash)
    if isfinite(m.slope); plot!(fig,[a,b],m.intercept.+m.slope.*[a,b];label="Regression"); end
    savefig(fig,joinpath(outdir,"regression.png"))
    fig=scatter((x.+y)./2,y.-x;markersize=2,label="Paired windows",xlabel="Mean HR (BPM)",ylabel="Estimated - reference (BPM)")
    hline!(fig,[m.bias];label="Bias"); hline!(fig,[m.loa_lower,m.loa_upper];label="95% limits",linestyle=:dash); savefig(fig,joinpath(outdir,"bland_altman.png"))
end
