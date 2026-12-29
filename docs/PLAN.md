# Satellite communications scheduling: Phase 1 plan

PECSN project (OMNeT++). `specs.pdf` is authoritative. Decisions as of 2026-12-29; anything marked **[proposed]** or **[open]** still needs the team's approval.

## System (from the specs)
- A ground station (GS) keeps one FIFO queue per terminal and sends packets to N terminals through a relay satellite. Interarrival times are exponential, packet sizes uniform.
- Every 80 ms slot, each terminal reports a random coding rate (CR) and the GS sends a frame of M blocks.
- MaxCR policy: serve terminals by decreasing CR, trying to empty each queue before the next one.
- A block serves one terminal, at the CR it reported, and can carry several packets. A terminal may get several blocks. Packets are never split.
- To evaluate: at least per-terminal throughput for various N and M, with uniform CR and with binomial CR (different mean per terminal).

| CR | L3 | L2 | L1 | R | H1 | H2 | H3 |
|---|---|---|---|---|---|---|---|
| Block bytes | 904/M | 1356/M | 1808/M | 2260/M | 2712/M | 3164/M | 3616/M |

## Objective
> Find the number of blocks M that lets the system sustain the highest load for a given number of terminals N, and explain what makes smaller and larger values of M worse.

Values of M are compared by their **maximum sustainable load** λ*(N, M): the largest per-terminal arrival rate below which every terminal has finite expected queue length and delay. Values of M that cannot be told apart statistically are all reported as optimal.

We do not compare throughput directly because, below λ*, it equals the offered load whatever M is.

## Scheduler
In each slot:
1. Sort terminals by decreasing CR, breaking ties at random with a new draw every slot.
2. For each terminal in order, take packets from the front of its queue. Put each one in a block already open for that terminal if it fits, otherwise in a new block.
3. If the front packet fits in neither, or no block is left for it, it waits for a later slot **and so do the packets behind it**. Move to the next terminal if there are blocks left.

Block capacity is rounded down to whole bytes. Fit policy (which open block to use): **[open]**.

## Assumptions
- All terminals have the same load. They are statistically identical under uniform CR; only their mean CR differs under binomial CR.
- Interarrival times, packet sizes and CRs are independent of each other, across terminals and over time (real channels are correlated: state it in the report).
- The GS knows only the CRs reported in the current slot.
- Infinite queues, no losses, no per-block overhead.
- Zero propagation, processing and transmission delay: the frame is composed and delivered at the start of the slot, all packets together. Later arrivals wait at least until the next slot.
  - Hence delay is only the time spent in the queue. At very low load its mean tends to 40 ms if M <= 4, and to more for larger M, as some packets must wait for a better CR.

## Study
**1. Uniform CR (first).** Metrics: λ* (main), aggregate throughput, per-terminal throughput (aggregate / N by symmetry, verified in simulation), trend of queue length and delay.

**2. Binomial CR (after the uniform study).** Focus on per-terminal behaviour and fairness. Metrics **[open]**; candidates: per-terminal and worst-terminal throughput, Lorenz curve and its gap, delivered fraction, per-terminal delay.
- CR level ~ Bin(6, p_i), with a different p_i per terminal, evenly spaced: p_i = p_min + (i + 0.5)(p_max - p_min)/N, i = 0..N-1. The average channel is then the same for every N.

## Factors (uniform study)
- **M:** every value from 1 to 18. Every packet fits at any CR for M <= 4; above 18 the largest could never be sent.
- **N:** 1, 2, 3, 4, 5, 6, 8, 10, 12, 15, 20.
- **Load** (total over all terminals): chosen by bisection to find λ* **[proposed]**; for plots, 40% to 100% of B(N) in steps of 5%.
- **Packet size, fixed:** U(40, 200) bytes, integers, to mimic realistic small internet packets: 40 is a TCP ACK without data, 200 a G.711 VoIP packet (headers included).

B(N) is the mean capacity of a frame given entirely to the terminal with the best CR. It is an upper bound on the sustainable load, and barely grows beyond N = 20.

| N | 1 | 2 | 3 | 4 | 5 | 6 | 8 | 10 | 12 | 15 | 20 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| B(N), bytes/slot | 2260 | 2777 | 3035 | 3188 | 3288 | 3358 | 3448 | 3502 | 3536 | 3568 | 3595 |

## Stability test [proposed]
Averages from a finite run are always finite, so we look at the trend over time.
1. After the warm-up, fit a line to total queue length and to packet delay against time.
2. Queue length slope / total arrival rate, and the delay slope as it is, both estimate the fraction of traffic never served.
3. Over independent replications, the system is **stable** if the 95% confidence interval is entirely below 1%, **unstable** if entirely above; otherwise run longer. Queue length decides, delay confirms.

Example: 250 packets/s arrive and 229 are delivered. The queue grows by 21 packets/s (8.3%): unstable.

## Open points
- [ ] Approve the linear regression on queue length and delay.
- [ ] Approve the stability criterion, then set run length, warm-up and number of replications.
- [ ] Approve bisection to find λ*.
- [ ] Decide the fit policy.
- [ ] Binomial, after the uniform study: metrics, p_min and p_max, and whether the objective also applies.
