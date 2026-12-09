using CSV, DataFrames, Dates
function load_sample_data(path)
    d=CSV.read(path,DataFrame); t=Float64.(d.epoch); x=Float64.(d.raw_data_sleepMat)
    dt=sort(diff(t)); n=length(dt); med=(dt[(n+1)÷2]+dt[(n+2)÷2])/2
    (signal=x,time=t,fs=1000/med,reference=DataFrame(time=t,hr=Float64.(coalesce.(d.PulseOximeter_results,NaN))))
end
function load_bcg_data(path)
    x=Float64[]; t0=NaN; fs=NaN
    open(path) do io
        readline(io)
        for (i,line) in enumerate(eachline(io))
            fields=split(strip(line),','); push!(x,parse(Float64,fields[1]))
            if i==1; t0=parse(Float64,fields[2]); fs=parse(Float64,fields[3]); end
        end
    end
    @assert isfinite(fs)&&fs>10&&isfinite(t0)&&all(isfinite,x)
    (signal=x,time=t0 .+ (0:length(x)-1).*(1000/fs),fs=fs,reference=nothing)
end
function load_reference_data(path)
    d=CSV.read(path,DataFrame; types=Dict(:Timestamp=>String))
    # The reference timestamps are local UTC+08:00, without daylight saving.
    t=[datetime2unix(DateTime(s,dateformat"y/m/d H:M:S")-Hour(8))*1000 for s in d.Timestamp]
    DataFrame(time=t,hr=Float64.(coalesce.(d[!,"Heart Rate"],NaN)))
end
