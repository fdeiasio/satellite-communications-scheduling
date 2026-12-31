#table(
  columns: (auto, auto, 1fr),
  align: (left, center, left),
  stroke: 0.5pt,
  [*Module*], [*Instances*], [*Behaviour*],
  [`PacketGenerator`], [$N$], [Generates the packets destined to one terminal, with exponential interarrival times and uniform sizes],
  [`PacketScheduler`], [1], [Keeps one FIFO queue for each terminal, as an internal data structure, and composes a frame in every slot],
  [`Satellite`], [1], [Acts as a simple relay node between the GS and the terminals, without delay],
  [`Terminal`], [$N$], [Draws and reports its coding rate in every slot, receives the frames and records its statistics],
)
