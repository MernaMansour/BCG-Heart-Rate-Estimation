for f in ["load_data","detect_body_movements","band_pass_filtering","modwt","modwt_mra","detect_peaks","beat_to_beat","compute_vitals","synchronization","evaluation","visualization","remove_nonlinear_trend","detect_apnea_events","data_subplot"]
    include(joinpath(@__DIR__,f*".jl"))
end
function interpolate_linear(t,x,target)
    y=zeros(length(target)); j=1
    for i in eachindex(target)
        while j<length(t)-1&&t[j+1]<target[i]; j+=1; end
        q=(target[i]-t[j])/(t[j+1]-t[j]); y[i]=x[j]+q*(x[j+1]-x[j])
    end
    y
end
function process_recording(d,subject,recording,ref=d.reference;mpd=1)
    t0=time_ns(); x=d.signal; fs=d.fs
    @assert all(isfinite,x)&&all(isfinite,d.time)&&all(diff(d.time).>0)
    movement=detect_patterns(x,fs); cardiac=band_pass_filtering(x,fs,"bcg")
    t=d.time[1].+(0:floor(Int,(d.time[end]-d.time[1])/20)).*20
    cardiac=interpolate_linear(d.time,cardiac,t); smooth=modwt_mra(modwt(cardiac,4);smooth_only=true)
    rates=vitals(smooth,t,50;mpd=mpd); k=nrow(rates); flags=[i<=length(movement.flags) ? movement.flags[i] : 0 for i in 1:k]; rates.hr[flags.!=1].=NaN
    DataFrame(subject=fill(subject,k),recording=fill(recording,k),start_ms=rates.start,estimated_hr=rates.hr,reference_hr=match_reference(rates.start,ref),flag=flags,elapsed_seconds=fill((time_ns()-t0)/1e9,k))
end
length(ARGS)>=2||error("Usage: julia main.jl sample CSV | full DATA_ROOT [output_dir]")
out=length(ARGS)>=3 ? ARGS[3] : joinpath(@__DIR__,"..","results","Julia"); mkpath(out)
if ARGS[1]=="sample"
    res=process_recording(load_sample_data(ARGS[2]),"sample","sample")
elseif ARGS[1]=="full"
    files=sort([joinpath(root,f) for (root,dirs,names) in walkdir(ARGS[2]) for f in names if endswith(f,"_BCG.csv")]); isempty(files)&&error("No BCG recordings found")
    rows=DataFrame[]; errors=String[]
    for f in files
        id=replace(basename(f),r"_BCG\.csv$"=>""); subject=first(split(id,'_')); rr=joinpath(dirname(dirname(f)),"Reference","RR",id*"_RR.csv")
        println("Processing ",id)
        try
            d=load_bcg_data(f); ref=isfile(rr) ? load_reference_data(rr) : nothing; push!(rows,process_recording(d,subject,id,ref))
        catch e
            push!(errors,id*" "*sprint(showerror,e))
        end
    end
    write(joinpath(out,"errors.txt"),join(errors,"\n")); isempty(rows)&&error("No recordings processed"); res=vcat(rows...)
else
    error("Unknown mode")
end
CSV.write(joinpath(out,"window_results.csv"),res)
summary=combine(groupby(res,:subject),[:reference_hr,:estimated_hr]=>((x,y)->metrics(x,y))=>AsTable)
CSV.write(joinpath(out,"subject_metrics.csv"),summary); CSV.write(joinpath(out,"pooled_metrics.csv"),DataFrame([metrics(res.reference_hr,res.estimated_hr)]))
plot_agreement(res.reference_hr,res.estimated_hr,out); println(summary)
