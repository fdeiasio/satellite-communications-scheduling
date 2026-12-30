= System Description

== Overview

We model a communication system having $N$ terminals exchanging packets with a 
Ground Station (GS) through a satellite, which broadcasts the frames sent by the GS to all terminals and forwards the terminals' packets to the GS. The GS has one dedicated FIFO queue for each terminal holding outgoing packets, as seen in @fig:system-overview. 

#figure(
  include "../figures/system-overview.typ",
  caption: [System overview],
) <fig:system-overview>

Packet sizes are uniformly distributed, while the distribution of the packets' interarrival time is exponential.

== Transmission

During each time slot, whose duration is fixed at 80ms, the following happens:
1. Each terminal randomly selects a coding rate from the set of ones available and sends a packet to the GS with this information;
2. The GS creates a frame by scheduling packets in the FIFO queues and sends it to the terminals.

== Scheduling

A frame is composed of $M$ blocks. A block can be owned by one and only one terminal, but a terminal can own multiple blocks. A packet cannot be split among blocks. A block can hold multiple packets as long as the sum of their sizes des not exceed the block's size, which is determined by the coding rate of its owner according to the following table:

#figure(
  table(
    columns: 8,
    align: center,
    stroke: 0.5pt,
    [*CR*], [L3], [L2], [L1], [R], [H1], [H2], [H3],
    [*Bytes*], $904 \/ M$, $1356 \/ M$, $1808 \/ M$, $2260 \/ M$, $2712 \/ M$, $3164 \/ M$, $3616 \/ M$,
  ),
  caption: [Block size for each coding rate (CR)],
) <tab:block-size>

Whenever a terminal's packets are being scheduled, the GS tries to empty its queue before proceeding to the next one; if a packet cannot be scheduled in the current time slot it waits in the queue. The terminals with higher coding rate have priority over the others, ties are broken randomly.
