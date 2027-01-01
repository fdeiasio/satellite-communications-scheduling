= Simulator Design

The simulator is a discrete-event simulator built with OMNeT++, which provides the event queue, random number generators and statistics collection. The system is a network of modules that interact only by exchanging messages. The structure of the modules is described in NED files, their behaviour is written in C++, and the values of parameters and factors are set in a configuration file (`omnetpp.ini`). This way, modifying the behaviour of a module requires recompiling, but simulating a different scenario does not.

This chapter describes modules and messages of the simulation, events that take place in a slot, frame composition, random number generation and statistics collection.

== Modules

@fig:simulator-modules shows the modules of the network and their connections, and @tab:modules lists their behaviours. The GS is a compound module: it contains one packet generator for each terminal and the scheduler. All the other modules are simple modules.

#figure(
  include "../figures/simulator-modules.typ",
  caption: [Modules of the simulator and their connections],
) <fig:simulator-modules>

#figure(
  include "../tables/modules.typ",
  caption: [Simple modules and their behaviours],
) <tab:modules>

Every terminal has a dedicated packet generator. This design choice ensures that each terminal has its own arrival process, with its own random number streams. This way, increasing $N$ does not alter the random number streams of the existing terminals.

== Messages

The modules exchange three types of messages, listed in @tab:messages.

#figure(
  include "../tables/messages.typ",
  caption: [Messages exchanged by the modules],
) <tab:messages>

Coding rate reports and frames go through the satellite. As a frame is broadcast, the satellite sends a copy of it to every terminal, and each terminal considers only the blocks assigned to it.

A `DataPacket` never leaves the GS: when a packet is scheduled, it is removed from its queue and only its size and arrival time are written in the frame. This keeps the frames small. For the same reason a frame contains only the blocks in use (between $0$ and $M$).

== Slot execution

The simulation is driven by two timers (implemented as self-messages). The first one belongs to the packet generators: when it expires, the generator sends a new packet to the scheduler (which enqueues it) and schedules the next arrival after an exponential time. The second one belongs to the terminals and expires every 80 ms, at the beginning of each slot.

The latter triggers the sequence of events in @fig:slot-sequence:
+ Each terminal draws its coding rate and reports it to the GS.
+ When the scheduler has received the reports of all the $N$ terminals, it composes the frame and sends it to the satellite.
+ The satellite sends a copy of the frame to every terminal, which records the statistics on the packets it receives.

#figure(
  include "../figures/slot-sequence.typ",
  caption: [Events in a slot, for a generic terminal],
  placement: auto,
) <fig:slot-sequence>

The scheduler does not need a timer of its own: it is triggered by the arrival of the last of the $N$ coding rate reports. This guarantees that a frame is never composed with incomplete information, whatever the order in which the reports arrive.

As the model has no transmission or propagation delays, all these events take place at the same simulated time. A packet that arrives during a slot waits at least until the beginning of the next one.

== Frame composition

When all the reports have arrived, the scheduler composes the frame as in @alg:frame-composition.

#figure(
  kind: "algorithm",
  supplement: [Algorithm],
  align(left, block(stroke: 0.5pt, inset: 10pt, width: 100%)[
    ```
    shuffle the terminals
    sort them by decreasing coding rate (stable sort)
    for each terminal t, in this order:
        capacity = floor(frame bytes at the coding rate of t / M)
        while the queue of t is not empty:
            p = first packet in the queue of t
            b = first block for t with enough free bytes for p
            if there is no such block:
                if p is larger than capacity, or M blocks are in use:
                    break      // p and the packets behind it wait
                b = new block for t, with capacity free bytes
            move p from the queue to b
    ```
  ]),
  caption: [Composition of a frame],
) <alg:frame-composition>

Shuffling the terminals before a stable sort (one that preserves the order of equal elements) breaks the ties at random.

The inner loop implements the first fit policy: the blocks of a terminal are examined in the order in which they were opened, and a new one is opened only if the packet fits in none of them. The loop always considers the packet at the head of the queue, so if this cannot be sent, the ones behind it wait as well, even if they are small enough to fit. The scheduler then moves on to the next terminal, which can be served if there are still unused blocks.

== Random number streams

Random numbers are generated by the Mersenne Twister, the default generator of #box[OMNeT++]. Each random variable of the model has its own stream, that is, a separate instance of the generator with its own seed, as shown in @tab:rng-streams.

#figure(
  include "../tables/rng-streams.typ",
  caption: [Random number streams, with $i = 0, ..., N - 1$],
) <tab:rng-streams>

With separate streams, changing a factor does not alter the random variables that do not depend on it. In particular, the same replication uses the same seeds in all scenarios (#box[`seed-set = ${repetition}`]), so different values of $M$ are compared on exactly the same arrivals, packet sizes, coding rates and ties. The differences in the results are due to $M$, and not to a different random input.

The seeds assigned by #box[OMNeT++] also depend on the total number of streams. This is therefore fixed at 61, the number required by the largest $N$ considered (20), so that the streams of a terminal do not change with $N$.

== Collected statistics

Statistics are collected through the signal mechanism of #box[OMNeT++]: a module emits a value when an event occurs, and the way it is recorded is declared in the NED file. @tab:statistics lists the recorded quantities.

#figure(
  include "../tables/statistics.typ",
  caption: [Statistics recorded by the simulator],
) <tab:statistics>

The response time of a packet is the difference between the time at which its terminal receives the frame and the arrival time of the packet at the GS.

The throughput of a terminal is the sum of the bytes it receives divided by the duration of the simulation, excluding the warm-up period, whose samples are discarded. In the same way, the sum of the sizes of the generated packets gives the offered load.

The length of a queue is a time-dependent quantity, so its average weighs each value by the time for which it holds. Response times and queue lengths can also be recorded as vectors, to observe their evolution over time. This is enabled only where it is needed, as it produces large output files.