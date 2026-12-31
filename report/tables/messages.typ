#table(
  columns: (auto, auto, auto, 1fr),
  align: left,
  stroke: 0.5pt,
  [*Message*], [*From*], [*To*], [*Content*],
  [`DataPacket`], [`PacketGenerator`], [`PacketScheduler`], [Destination terminal, size and arrival time of a packet],
  [`CodingRateReport`], [`Terminal`], [`PacketScheduler`], [Terminal and coding rate it reports for the current slot],
  [`Frame`], [`PacketScheduler`], [`Terminal`], [Blocks in use, each with its terminal, its coding rate, and the size and arrival time of the packets it carries],
)
