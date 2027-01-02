= Fit Policy <app:fit-policy>

In the system's description an explicit fitting policy required for the blocks
is never stated. However, different approaches to handle a similar problem are
available and they offer different performance based on various use cases. In
this case we will analyse the following policies:

- *First Fit*: a new packet is placed in the first block that has enough residual capacity;
- *Best Fit*: a new packet is placed in the block whose residual capacity is closest to the packet's own size;
- *Worst Fit*: a new packet is placed in the block with greater residual capacity.

In all cases, a new block is allocated only when no block has enough space to
hold the incoming packet.

In order to evaluate their performance, a small simulation has been set up: 
a constant flux of packets with packet size S distributed uniformly between 40
and 200 is allocated in a frame with M blocks of sizes as specified in the 
design documentation (the coding rate is assumed to be R, as it is the average
case).

Since the setup is incredibly simple, using a fully equipped framework such as #box[OMNeT++] would be oversized relative to this task. A small Python script was
enough to model this system in a few lines and produced the results as 
shown in @fig:fit-policy.

#figure(
  include "../figures/fit-policy.typ",
  caption: [Mean frame utilization for $M = 1, 3, 6, 9, 12, 18$ over 100,000
  simulations; error bars show 99% confidence intervals],
) <fig:fit-policy>

As shown, Worst Fit is clearly the least efficient for
intermediate values of $M$. First Fit
and Best Fit are comparable, with the latter having a slight edge. The policy that
has been chosen in the end is First Fit due to it being simpler to implement and
because the edge isn't meaningful enough to consider (at most 1 percentage point,
for $M = 9$).

The drop from $M = 12$ onwards does not depend on the policy: the blocks become
smaller than the largest packets (188 bytes for $M = 12$), and the frame is closed
at the first packet that does not fit.