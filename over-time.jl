using Pkg
Pkg.activate(@__DIR__)

using DataFrames, JSON, Dates, Plots, GLM, Statistics

include("load.jl")

df = load_df(true)

plt = plot(df.epoch, df.onlinePlayers,
    xlabel = "Hours passed",
    ylabel = "Online players",
    title = "Online players over time",
    label = "Online players",
    legend = :topright,
    linewidth = 2,
    color = :blue
)

display(plt)

