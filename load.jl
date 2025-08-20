data = JSON.parsefile("main.analytics.filtered.json")

function load_df()
    df = DataFrame(
        timestamp = DateTime[],
        deathPerPlayer = Float64[],
        class = Dict{String, Int}[],
        onlinePlayers = Int[]
    )

    for obj in data 
        #if (obj["onlinePlayers"] != 0) 
            push!(df, (
                timestamp = DateTime(obj["timestamp"]["\$date"], "yyyy-mm-ddTHH:MM:SS.sssZ"),
                deathPerPlayer = (obj["totalDeaths"] / obj["onlinePlayers"]),
                class = obj["classPopularity"],
                onlinePlayers = obj["onlinePlayers"]
            ))
        #end
    end

    df.sumOfClasses = df.class .|> d -> sum(values(d))
    df.class = df.class .|> d -> begin
        s = sum(values(d))
        Dict(k => v/s for (k, v) in d)
    end
    df.diversity = df.class .|> x -> begin
        vals = filter(!iszero, collect(values(x)))
        isempty(vals) ? 0.0 : -sum(p -> p*log(p), vals)/log(length(vals))
    end

    df = select(df, :timestamp, :deathPerPlayer, :diversity, :onlinePlayers)
    # Assuming your df already has the :timestamp column as DateTime
    first_time = df.timestamp[1]  # first timestamp

    # Convert to epoch relative to first timestamp (in seconds, for example)
    df.epoch = df.timestamp .|> t -> convert(Int, Dates.value(t - first_time)) / (3600 * 1000)

    df = sort(df, :epoch)
    df = filter(row -> row.epoch > 5, df)

    df.deathChange = [0; diff(df.deathPerPlayer) ./ diff(df.epoch) ./ df.deathPerPlayer[1:end-1]]

    return df
end

function load_df(removeNulls::Bool)
    df = load_df()
    if removeNulls
        df = filter(row -> !(row.onlinePlayers == 0), df)
    end
    return df
end
