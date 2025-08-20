using Pkg
Pkg.activate(@__DIR__)

using DataFrames, JSON, Dates, Plots, GLM, Statistics

include("load.jl")

df = load_df(true)

plt = scatter(df.diversity, df.onlinePlayers,
    xlabel = "Class Diversity",
    ylabel = "Online Players",
    title = "Online players as a function of class diversity",
    label = "Diversity",
    legend = :topright,
    linewidth = 2,
    color = :blue
)
model = lm(@formula(onlinePlayers ~ diversity), df)

# Add best-fit line
plot!(plt, df.diversity, predict(model), label="Fit", color=:red)

display(plt)

println(df)

r = sqrt(r2(model))
println(r)
t = r * sqrt((n-2) / (1 - r^2))
p = 2 * ccdf(TDist(n-2), abs(t))

print("p-value: $p\n")