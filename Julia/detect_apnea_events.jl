# Optional low-variability heuristic from the reference, not clinical diagnosis.
function apnea_events(data,time,fs;thresh=.3)
    n=round(Int,10*fs); k=length(data)÷(3*n); out=DataFrame(start_ms=Float64[],end_ms=Float64[])
    for i in 1:k
        starts=[(i-1)*3*n+j*n+1 for j in 0:2]
        s=[begin x=data[j:j+n-1]; m=sum(x)/n; sqrt(sum((x.-m).^2)/(n-1)) end for j in starts]
        for j in starts[s.<=thresh*sum(s)/3]; push!(out,(time[j],time[j+n-1])); end
    end
    out
end
