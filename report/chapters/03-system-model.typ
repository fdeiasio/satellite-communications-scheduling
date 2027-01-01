= System Model

The system is modelled as a discrete-event, multi-queue communication network composed of four types of entities:

- *$N$ traffic sources*, one for each terminal $i = 0, ..., N - 1$. Source $i$ generates packets destined to terminal $i$ according to a Poisson process of rate $lambda$. Packet sizes are integers uniformly distributed between $S_"min"$ and $S_"max"$ bytes.
- *Ground Station (GS)*, which holds one dedicated FIFO queue per terminal and schedules packets at the beginning of every time slot.
- *Satellite*, a transparent relay node that forwards coding rate reports to the GS and broadcasts frames to all terminals.
- *$N$ terminals*, each of which reports its coding rate to the GS and receives its packets from the broadcast frame.

At the start of each slot, each terminal draws a coding rate from the levels L3 through H3 and reports it to the GS. The GS then sorts the terminals by decreasing reported coding rate, breaking ties randomly. Terminals are served one at a time. Each block assigned to terminal $i$ has integer capacity $floor(C("CR"_i) \/ M)$ bytes, where $C("CR"_i)$ is the frame capacity for its reported coding rate (@tab:block-size).

Because queues are FIFO, the scheduler always considers the packet at the head of the queue. It places the packet in the first block already open for that terminal with enough free space (_first fit_), or tries to open a new block if none fits. The choice of the first-fit policy is justified and compared with alternatives in @app:fit-policy. Opening a new block fails if the packet exceeds the block capacity or if all $M$ blocks are already in use. In that case, the packet waits for a later slot together with the packets behind it (_head-of-line blocking_), and the scheduler moves to the next terminal.

== Assumptions 

The model relies on the following assumptions:

- *Zero propagation, transmission, and processing delays.* Coding rate reporting, frame composition, and frame delivery all occur instantaneously at the start of the slot. Packets arriving during a slot wait at least until the next one. Processing times are negligible, and propagation only adds a constant delay. Transmission is an approximation: sending a real frame can take up to a whole slot, so its packets would be received up to 80 ms later. None of these delays changes which packets are sent in each slot, so they do not affect throughput. In the model, the response time is therefore equal to the queueing time, and does not include these delays.
- *Infinite queues.* Every queue at the GS has unlimited capacity, so packets are never dropped. This allows studying stability, saturation, and delay without introducing buffer sizing or drop policies.
- *Independent random variables.* Interarrival times, packet sizes, and coding rates are mutually independent across terminals and over time. The model thus assumes a memoryless channel.
- *Causal channel knowledge.* The GS only knows the coding rates reported in the current slot and cannot predict future channel states.
- *No block headers.* The entire capacity $floor(C("CR"_i) \/ M)$ of a block is available for packets, with no bytes reserved for headers.
- *Equal arrival rates.* All terminals share the same Poisson arrival rate $lambda$ and packet size distribution.

== Parameters and factors

@tab:model-parameters reports the quantities that define the model, distinguishing between fixed parameters and factors varied in the experiments.

#figure(
  include "../tables/model-parameters.typ",
  caption: [Model parameters and study factors],
) <tab:model-parameters>

Fixed parameters are either given by the specifications or chosen beforehand and kept constant throughout the study. Factors are varied systematically to assess their impact on system performance.

Two scenarios are considered for the coding rate distribution:
- *Uniform.* In every slot, each terminal draws its coding rate uniformly from the seven levels L3 through H3. All levels have the same probability $1\/7$, so every terminal experiences the same average channel quality.
- *Binomial.* Each terminal $i$ is assigned a fixed probability $p_i$, evenly spaced between $p_"min"$ and $p_"max"$:
  $ p_i = p_"min" + (i + 1/2) (p_"max" - p_"min") / N, quad i = 0, ..., N - 1. $
  In every slot, terminal $i$ draws an integer from $"Bin"(6, p_i)$, which is mapped onto the seven ordered levels from L3 to H3. Since each terminal has its own $p_i$, their mean coding rates are different, modelling varying channel conditions across terminals. The average $p_i$ across all terminals is always $(p_"min" + p_"max") \/ 2$.

The specific values of these parameters and of the factor levels are detailed in the experimental design.
