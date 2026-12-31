# Satellite communications scheduling: Phase 1 plan

PECSN project (OMNeT++). `specs.pdf` is authoritative. Decisions as of 2026-12-30; anything marked **[proposed]** or **[open]** still needs the team's approval.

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
> For a given number of terminals N, find the number of blocks M that sustains the highest load while keeping the mean response time E[R] at or below a limit X, and explain what makes smaller and larger values of M worse.

Values of M are compared by two loads, both expressed as per-terminal arrival rates λ:
- **λ_X(N, M), main:** the largest λ for which E[R] <= X. If E[R] exceeds X even at very low load, M cannot meet the limit and λ_X = 0.
- **λ\*(N, M), reference:** the maximum sustainable load, below which every terminal has finite expected queue length and response time. It is the limit of λ_X when X grows to infinity, i.e. the capacity when delay does not matter.

The optimal M is the one with the largest λ_X. Values of M that cannot be told apart statistically are all reported as optimal.

**Why not throughput.** Below λ*, throughput equals the offered load whatever M is.

**Why not λ\* alone** (the previous objective). Under uniform CR we expect M = 1 to have the highest capacity for every N, as with full queues one terminal fills the frame and more blocks only waste space. The answer would be almost trivial, and misleading: near λ* queues are very long, and at intermediate loads M = 1 can make packets wait far longer than a larger M. The interesting result is the trade-off between capacity and response time.

## Scheduler
In each slot:
1. Sort terminals by decreasing CR, breaking ties at random with a new draw every slot.
2. For each terminal in order, take packets from the front of its queue. Put each one in the first block already open for that terminal where it fits (first fit, in opening order), otherwise in a new block.
3. If the front packet fits in neither, or no block is left for it, it waits for a later slot **and so do the packets behind it**. Move to the next terminal if there are blocks left.

Block capacity is rounded down to whole bytes. The fit policy is always first fit. Optionally, at the end of the project, an appendix compares it by simulation with best fit (expected similar) and worst fit (expected slightly worse).

## Assumptions
- All terminals have the same load. They are statistically identical under uniform CR; only their mean CR differs under binomial CR.
- Interarrival times, packet sizes and CRs are independent of each other, across terminals and over time (real channels are correlated: state it in the report).
- The GS knows only the CRs reported in the current slot.
- Infinite queues, no losses, no per-block overhead.
- Zero propagation, processing and transmission delay: the frame is composed and delivered at the start of the slot, all packets together. Later arrivals wait at least until the next slot.
  - Hence the response time R (delivery time minus arrival time at the GS) is only the time spent in the queue. At very low load E[R] tends to 40 ms if M <= 4, and to more for larger M, as some packets must wait for a better CR.

## Study
**1. Uniform CR (first).**
1. For each (N, M), simulate increasing loads and plot E[R] against load.
2. Read λ_X where the curve crosses X, adding loads around the crossing to locate it precisely.
3. Compare λ_X across M, then see how the optimal M moves with N.
4. Show λ* next to λ_X, to make the trade-off visible.

N = 1 has no trade-off, as there is nobody to share the frame with: it is a verification case more than a result.

Metrics: λ_X (main), E[R] against load, λ*, aggregate throughput, per-terminal throughput (aggregate / N by symmetry, verified in simulation), trend of queue length and response time (stability).

**2. Binomial CR (after the uniform study).** Focus on per-terminal behaviour and fairness. Metrics **[open]**; candidates: per-terminal and worst-terminal throughput, Lorenz curve and its gap, delivered fraction, per-terminal response time.
- CR level ~ Bin(6, p_i), with a different p_i per terminal, evenly spaced: p_i = p_min + (i + 0.5)(p_max - p_min)/N, i = 0..N-1. The average channel is then the same for every N.
- **[proposed]** p_min = 0.2 and p_max = 0.8, the values now in `omnetpp.ini`. They are symmetric around 0.5, so the average CR level is 3 (R), as in the uniform scenario. With N = 10 the mean level goes from 1.38 to 4.62.

## Factors (uniform study)
- **M:** every value from 1 to 18. Every packet fits at any CR for M <= 4; above 18 the largest could never be sent.
- **N:** 1, 2, 3, 4, 5, 6, 8, 10, 12, 15, 20.
- **Load** (total over all terminals, as a percentage of B(N)) **[proposed]**: 5% to 95% in steps of 5%, plus extra loads around the crossing with X. Low loads are needed because M = 1 may exceed X already there. Close to saturation E[R] varies a lot between replications, so expect wide confidence intervals.
- **Response time limit X** **[proposed]**: 150 ms (main) and 300 ms (looser). ITU-T G.114 sets 400 ms as the maximum one-way delay: 150 ms in the queue respects it even with the propagation of a geostationary satellite (about 240 ms), 300 ms only with a low orbit one.
- **Packet size, fixed:** U(40, 200) bytes, integers, to mimic realistic small internet packets: 40 is a TCP ACK without data, 200 a G.711 VoIP packet (headers included).

B(N) is the mean capacity of a frame given entirely to the terminal with the best CR. It is an upper bound on the sustainable load, and barely grows beyond N = 20.

| N | 1 | 2 | 3 | 4 | 5 | 6 | 8 | 10 | 12 | 15 | 20 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| B(N), bytes/slot | 2260 | 2777 | 3035 | 3188 | 3288 | 3358 | 3448 | 3502 | 3536 | 3568 | 3595 |

## Capacity λ* [proposed]
Two ways to estimate it:
- **Bisection** on the load, using the stability test below. The 1% threshold also accepts slightly overloaded systems, so it overestimates λ* by about 1%.
- **Saturation** (uniform CR only): keep all queues always full and measure throughput, one simulation per (N, M). It should agree with bisection, once corrected for that 1%: check it on a few cases. Not automatically valid under binomial CR, where terminals differ.

## Stability test [proposed]
It checks that E[R] is meaningful at the loads we use, and supports the bisection on λ*. It is no longer the main method, as λ_X is normally well below λ*.

Averages from a finite run are always finite, so we look at the trend over time.
1. After the warm-up, fit a line to total queue length against time, and to packet response time against **delivery** time (not arrival time).
2. Queue length slope / total arrival rate, and the response time slope as it is, both estimate the fraction of traffic never served.
3. Over independent replications, the system is **stable** if the 95% confidence interval is entirely below 1%, **unstable** if entirely above; otherwise run longer. Queue length decides, response time confirms.

Example: 250 packets/s arrive and 229 are delivered. The queue grows by 21 packets/s (8.4%): unstable.

## Prototype findings (internal: not to be mentioned anywhere)
From a throwaway prototype outside the repo, with uniform CR, first fit and Poisson arrivals (full queues for the capacity). **These are expectations to verify in OMNeT++, not results for the report.**

- **Capacity:** M = 1 has the highest saturation throughput for all 11 values of N, but only 0.6% to 1.3% above M = 2. With full queues one terminal fills the frame, and more blocks only waste more space.
- **Response time, too few blocks:** few terminals are served per slot, so the others wait even if the frame is mostly empty.
- **Response time, too many blocks:** for M > 4 large packets do not fit at low CRs, and they hold back the packets behind them until a better CR comes.
- **Example,** N = 20 at 50% of B(N): E[R] is about 1870 ms with M = 1, 130 ms with M = 10, 400 ms with M = 18.
- **M = 1 is not always the slowest:** it is the fastest for N = 1, and with N = 5 at 50% it is faster than M = 18.

Best M, with the load it sustains as a percentage of B(N):

| N | 1 | 2 | 3 | 5 | 8 | 10 | 15 | 20 |
|---|---|---|---|---|---|---|---|---|
| X = 150 ms | 1 (89%) | 4 (78%) | 5 (74%) | 7 (68%) | 9 (62%) | 9-10 (60%) | 11 (56%) | 13 (55%) |
| X = 300 ms | 1 (93%) | 3 (86%) | 4 (84%) | 6 (80%) | 8 (75%) | 8-9 (73%) | 10 (70%) | 13-14 (67%) |

- The optimal M tends to grow with N. This held for all 8 limits tried, from 80 to 600 ms; the exact values change with X.
- The optimum is flat: with N = 20 and X = 150 ms, M = 10 sustains 52% and M = 13 sustains 55%. Report a range of good values rather than a single one.

## Open points
- [ ] Approve X = 150 ms and X = 300 ms.
- [ ] Approve the linear regression on queue length and response time.
- [ ] Approve the stability criterion, then set run length, warm-up and number of replications.
- [ ] Choose between bisection and saturation to find λ*.
- [ ] Approve the load levels. The full grid is large (18 M x 11 N x 19 loads = 3762 configurations, times the replications): run a pilot first to reduce it.
- [ ] Random numbers: separate streams for arrivals, sizes, CRs and ties, per terminal where it applies, and the same seeds for every M, so that values of M are compared on the same input.
- [ ] Binomial, after the uniform study: metrics, approval of p_min = 0.2 and p_max = 0.8, and whether the objective also applies (E[R] <= X for every terminal, or on average?).
