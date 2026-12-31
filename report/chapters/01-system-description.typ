= System Description

== Overview

We model a communication system in which $N$ terminals receive packets from a Ground Station (GS) through a satellite. The satellite acts as a simple relay node: it broadcasts the frames sent by the GS to all the terminals, and forwards the coding rates reported by the terminals to the GS. The GS has one dedicated FIFO queue for each terminal, holding the packets destined to it, as seen in @fig:system-overview.

#figure(
  include "../figures/system-overview.typ",
  caption: [System overview],
) <fig:system-overview>

Packet sizes are uniformly distributed, while the distribution of the packets' interarrival time is exponential.

== Transmission

During each time slot, whose duration is fixed at 80 ms, the following happens:
1. Each terminal randomly selects a coding rate (CR) from the set of ones available and reports it to the GS;
2. The GS creates a frame by scheduling packets in the FIFO queues and sends it to the terminals.

== Scheduling

A frame is composed of $M$ blocks. A block can be owned by one and only one terminal, but a terminal can own multiple blocks. A packet cannot be split among blocks. A block can hold multiple packets as long as the sum of their sizes does not exceed the block's size, which is determined by the coding rate of its owner according to the following table:

#figure(
  include "../tables/block-size.typ",
  caption: [Block size for each coding rate (CR)],
) <tab:block-size>

The coding rates are listed in increasing order, from L3 to H3. A terminal can only be scheduled in blocks with a coding rate smaller than or equal to the one it reported.

Whenever a terminal's packets are being scheduled, the GS tries to empty its queue before proceeding to the next one; if a packet cannot be scheduled in the current time slot it waits in the queue. The terminals with higher coding rate have priority over the others (MaxCR policy); ties are broken randomly.
