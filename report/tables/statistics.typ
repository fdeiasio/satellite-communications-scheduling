#table(
  columns: (auto, 1fr, auto),
  align: left,
  stroke: 0.5pt,
  [*Module*], [*Quantity*], [*Recorded as*],
  [`Terminal`], [Response time of each packet received], [count, mean, max],
  [`Terminal`], [Bytes received], [sum],
  [`Terminal`], [Blocks received in each slot], [sum, mean],
  [`Terminal`], [Coding rate reported in each slot], [count, mean, histogram],
  [`PacketScheduler`], [Packets in each queue and in all the queues], [time average, max],
  [`PacketGenerator`], [Size of each packet generated], [count, mean, min, max, sum],
)
