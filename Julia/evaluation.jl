function beta_cf(a,b,x)
    guard(v)=abs(v)<1e-300 ? 1e-300 : v
    c=1.; d=1/guard(1-(a+b)*x/(a+1)); h=d
    for m in 1:10000
        aa=m*(b-m)*x/((a+2*m-1)*(a+2*m)); d=1/guard(1+aa*d); c=guard(1+aa/c); h*=d*c
        aa=-(a+m)*(a+b+m)*x/((a+2*m)*(a+2*m+1)); d=1/guard(1+aa*d); c=guard(1+aa/c); delta=d*c; h*=delta
        abs(delta-1)<1e-12&&break
    end
    h
end
function log_gamma(z)
    p=[676.5203681218851,-1259.1392167224028,771.3234287776531,-176.6150291621406,12.507343278686905,-.13857109526572012,9.984369578019572e-6,1.5056327351493116e-7]
    z<.5&&return log(pi)-log(sin(pi*z))-log_gamma(1-z)
    z-=1; x=.99999999999980993+sum(p./(z.+(1:length(p)))); t=z+7.5
    .5*log(2*pi)+(z+.5)*log(t)-t+log(x)
end
function ibeta(x,a,b)
    x<=0&&return 0.; x>=1&&return 1.
    f=exp(log_gamma(a+b)-log_gamma(a)-log_gamma(b)+a*log(x)+b*log1p(-x))
    x<(a+1)/(a+b+2) ? f*beta_cf(a,b,x)/a : 1-f*beta_cf(b,a,1-x)/b
end
function metrics(ref,est)
    ok=isfinite.(ref).&isfinite.(est).&(ref.>0).&(est.>0); x=ref[ok]; y=est[ok]; n=length(x)
    MAE=RMSE=MAPE=r=p=bias=loa_lower=loa_upper=slope=intercept=NaN
    if n>0
        d=y.-x; bias=sum(d)/n; MAE=sum(abs.(d))/n; RMSE=sqrt(sum(d.^2)/n); MAPE=100*sum(abs.(d./x))/n
        if n>1
            s=sqrt(sum((d.-bias).^2)/(n-1)); loa_lower=bias-1.96*s; loa_upper=bias+1.96*s
            mx=sum(x)/n; my=sum(y)/n; xx=sum((x.-mx).^2); yy=sum((y.-my).^2); xy=sum((x.-mx).*(y.-my))
            if xx>0; slope=xy/xx; intercept=my-slope*mx; end
            if xx>0&&yy>0; r=clamp(xy/sqrt(xx*yy),-1.,1.); if n>2; p=ibeta(1-r*r,(n-2)/2,.5); end; end
        end
    end
    (;n,MAE,RMSE,MAPE,r,p,bias,loa_lower,loa_upper,slope,intercept)
end
