#table(
  columns: (auto, 1fr, auto),
  align: (left, left, left),
  stroke: 0.5pt,
  [*Quantity*], [*Description*], [*Role*],
  [Slot duration], [Fixed at 80 ms], [Parameter],
  [$C("CR")$], [Frame capacity in bytes for each coding rate ], [Parameter],
  [$S_"min", S_"max"$], [Minimum and maximum packet size ], [Parameter],
  [Fit policy], [First fit across open blocks of the same terminal ], [Parameter],
  [$N$], [Number of terminals], [Factor],
  [$M$], [Number of blocks per frame], [Factor],
  [$lambda$], [Per-terminal packet arrival rate], [Factor],
  [CR distribution], [Uniform or binomial ], [Factor],
)
