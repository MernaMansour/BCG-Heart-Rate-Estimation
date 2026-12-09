function rootpoly(roots)
    p=ComplexF64[1]
    for r in roots; p=vcat(p,0).-r.*vcat(0,p); end
    real.(p)
end
function cheby_manual(n,ripple,cutoff,fs;high=false)
    @assert 0<cutoff<fs/2
    eps=sqrt(10^(ripple/10)-1); mu=asinh(1/eps)/n
    theta=pi.*(2 .* (1:n).-1)./(2*n)
    poles=-sinh(mu).*sin.(theta).+im*cosh(mu).*cos.(theta)
    w=2*fs*tan(pi*cutoff/fs); poles=high ? w./poles : w.*poles
    p=(2*fs.+poles)./(2*fs.-poles); z=fill(high ? 1 : -1,n)
    a=rootpoly(p); b=rootpoly(z); q=high ? (-1).^(0:n) : ones(n+1)
    gain=iseven(n) ? 10^(-ripple/20) : 1.; b .*= gain*sum(a.*q)/sum(b.*q)
    (b=b,a=a)
end
function iir_pass(x,b,a)
    n=length(a)-1; b=b./a[1]; a=a./a[1]; y0=x[1]*sum(b)/sum(a); z=zeros(n)
    for k in n:-1:1; z[k]=b[k+1]*x[1]-a[k+1]*y0+(k<n ? z[k+1] : 0.); end
    y=zeros(length(x))
    for i in eachindex(x)
        u=x[i]; v=b[1]*u+z[1]; y[i]=v
        for k in 1:n-1; z[k]=z[k+1]+b[k+1]*u-a[k+1]*v; end
        z[n]=b[n+1]*u-a[n+1]*v
    end
    y
end
function filtfilt_manual(x,b,a)
    p=3*max(length(a),length(b)); n=length(x); n>p||error("Signal too short")
    u=vcat(2*x[1].-x[p+1:-1:2],x,2*x[n].-x[n-1:-1:n-p])
    y=reverse(iir_pass(reverse(iir_pass(u,b,a)),b,a)); y[p+1:p+n]
end
function band_pass_filtering(data,fs,filter_type="bcg")
    cut=filter_type=="bcg" ? (2.5,5.) : filter_type=="breath" ? (.01,.4) : nothing
    isnothing(cut)&&return data
    h=cheby_manual(2,.5,cut[1],fs;high=true); l=cheby_manual(4,.5,cut[2],fs)
    filtfilt_manual(filtfilt_manual(data,h.b,h.a),l.b,l.a)
end
