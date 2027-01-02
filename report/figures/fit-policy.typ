#import "@preview/lilaq:0.6.0" as lq

#let x = range(5)
#let m-labels = ("1", "3", "6", "12", "18")
#let first = (0.969687, 0.945767, 0.902767, 0.448527, 0.042141)
#let best = (0.969687, 0.945883, 0.904657, 0.449708, 0.042141)
#let worst = (0.969687, 0.896167, 0.777165, 0.397463, 0.042141)
#let first-margin = (0.000169, 0.000208, 0.000293, 0.002510, 0.000479)
#let best-margin = (0.000169, 0.000208, 0.000293, 0.002524, 0.000479)
#let worst-margin = (0.000169, 0.000370, 0.000595, 0.002047, 0.000479)

#lq.diagram(
  width: 100%,
  height: 6.5cm,
  xlabel: [Number of blocks per frame ($M$)],
  ylabel: [Mean frame utilization],
  xlim: (-0.6, 4.6),
  ylim: (0, 1.05),
  xaxis: (
    ticks: m-labels.enumerate(),
    subticks: none,
    mirror: false,
  ),
  yaxis: (
    ticks: (0, 0.2, 0.4, 0.6, 0.8, 1.0),
    subticks: none,
    mirror: false,
  ),
  legend: (position: top + right),
  grid: (stroke: 0.4pt + luma(85%)),

  lq.bar(
    x, first,
    offset: -0.24,
    width: 0.24,
    fill: rgb("#4c78a8"),
    stroke: 0.5pt + black,
    label: [First Fit],
  ),
  lq.bar(
    x, best,
    width: 0.24,
    fill: rgb("#59a14f"),
    stroke: 0.5pt + black,
    label: [Best Fit],
  ),
  lq.bar(
    x, worst,
    offset: 0.24,
    width: 0.24,
    fill: rgb("#e15759"),
    stroke: 0.5pt + black,
    label: [Worst Fit],
  ),
  lq.plot(
    x.map(v => v - 0.24), first,
    yerr: first-margin,
    stroke: none,
    mark: none,
    color: black,
  ),
  lq.plot(
    x, best,
    yerr: best-margin,
    stroke: none,
    mark: none,
    color: black,
  ),
  lq.plot(
    x.map(v => v + 0.24), worst,
    yerr: worst-margin,
    stroke: none,
    mark: none,
    color: black,
  ),
)
