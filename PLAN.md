# Satellite communications scheduling: Phase 1 plan

PECSN project (OMNeT++). Draft for team discussion. `specs.pdf` is authoritative.
**Nothing marked "proposed" or "open" is decided: it must be discussed with the team.**

## Fixed by the specs
- N terminals, one FIFO queue each at the ground station (GS); exponential interarrivals, uniform packet sizes.
- Every 80 ms slot, each terminal reports its coding rate (CR) and the GS sends one frame of M blocks.
- Block capacity in bytes: L3 904/M, L2 1356/M, L1 1808/M, R 2260/M, H1 2712/M, H2 3164/M, H3 3616/M.
- A block serves one terminal only; a terminal may get several blocks. Packets are never split across blocks.
- A block's CR must be <= the CR reported by its terminal.
- MaxCR: serve terminals by decreasing CR, trying to empty each queue before moving on.
- Minimum KPI: per-terminal throughput, for various N and M.
- Mandatory CR scenarios: uniform over L3..H3; binomial with a different mean per terminal.

## Scheduler rules (proposed)
1. Take only the head-of-line (HOL) packet. FIFO decides *which packet* is next, not *which open block* receives it. Packets behind the HOL one are never inspected, so a HOL packet that does not fit blocks its queue for that slot.
2. Place it in a block already open for that terminal, chosen by `fitPolicy`:
   - `next`: last opened block only (baseline)
   - `first`: first block where it fits
   - `best` (closest): block left with the least free space
   - `worst` (largest): block with the most free space
3. If it fits in none, open a new block for the same terminal.
4. If no block is left, stop. If it does not fit even an empty block, move to the next terminal without using a block; the packet stays queued, as it may fit at a higher CR.
5. A packet larger than floor(3616/M) can never be sent: avoid this by parameter choice.
6. Block capacity is rounded down to whole bytes.
7. CR ties are broken at random, redrawn every slot, so that terminals reporting the same CR are treated equally. Never leave ties to sort order: a fixed order systematically favours the same terminals.

## Assumptions
- All terminals have the same load: same packet size and interarrival distributions. Only their channels (CR) differ.
- Infinite queues; no losses; no per-block overhead.
- Zero propagation, processing and transmission delay: every 80 ms the GS schedules and the packets reach the terminals at that same instant.
  - Hence even an unloaded system has E[R] = 40 ms (mean wait for the next slot), so X must be larger than that.
- CR independent across slots and terminals, and valid for the whole slot. Simplification to state in the report: real channels are correlated.
- All packets in a frame are delivered together, so block order within a frame does not break FIFO.
- The GS knows only the CRs reported by the terminals, not their distributions.

## Objective (proposed)
> For each CR scenario and a given per-terminal load, find the number of blocks M that supports the largest number of terminals N, such that every terminal has a stable queue and mean delay E[R] below X ms.

Special focus on **fairness**: beyond that capacity, study how M splits throughput among terminals (aggregate, worst terminal, Lorenz curve).

Why not "maximise throughput": with infinite queues, a stable terminal delivers all its traffic, so throughput equals the offered load for every feasible M. Throughput discriminates only in overload, where E[R] of unstable terminals grows without bound.

## KPIs (proposed)
- Per-terminal throughput (main) and aggregate throughput.
- Worst-terminal throughput.
- Per-terminal delivered fraction = delivered bytes / offered bytes: about 1 if the queue is stable, lower if not. Used as a stability check.
- Per-terminal E[R], meaningful only for stable terminals: in overload it depends on run length, and starved terminals deliver few packets.
- Fairness: Lorenz curve and Lorenz curve gap (LCG, 0 = fair) of per-terminal throughput.
- Frame utilisation, only to explain results: high utilisation does not imply high throughput. Define how unused blocks count.

## Factors
- Candidates: N, M, CR scenario, `fitPolicy`, load (mean interarrival), packet size range. Primary/secondary split to be agreed.
- **No value is decided yet.** Every level must be discussed and justified by the team. The 2024 project is only a general example of how to approach the work, not a source of parameters.
- Constraints that follow from the specs, with Smax = maximum packet size in bytes:
  - M <= 904/Smax: any packet fits an empty block at every CR.
  - M > 3616/Smax: the largest packets can never be sent.
  - Capacity bound (all blocks at H3): 3616 bytes per 80 ms = 361.6 kbps. Load should be chosen relative to it.
- CR has 7 levels, so a binomial with n=6 maps onto them directly.

### Packet size (proposed): S ~ U(40, 200) bytes, integer values
- The range is based on real small-packet traffic (IPv4 sizes, headers included): 40 bytes is a TCP ACK without data (20 IP + 20 TCP); 200 bytes is a G.711 VoIP packet with 20 ms of audio (160 + 40 of headers); G.729 VoIP (60 bytes) falls in between.
- Only the range comes from real traffic; the uniform shape is imposed by the specs.
- Full-size 1500-byte packets are unsuitable: with M >= 3 they would not fit even an H3 block.
- Mean size 120 bytes. With Smax = 200: every packet fits at any CR for M <= 4; the largest ones can never be sent for M > 18. In between, large packets need a high enough CR, so M = 1..18 covers both regimes.

### Mean CR per terminal in the binomial scenario (proposed)
- The specs require different terminals to have different mean CRs, so **every terminal has its own p_i, all distinct**.
- Take the p_i evenly spaced over a fixed range [p_min, p_max], the same for every N: p_i = p_min + (i + 0.5)(p_max - p_min)/N, i = 0..N-1.
- When N grows the range just gets denser: the average p stays (p_min + p_max)/2 and the mix of channels stays comparable, so results reflect the number of terminals rather than better or worse channels.
- Fairness: plot per-terminal results against mean CR (6 p_i, counting levels from L3 = 0 to H3 = 6).

## Hypotheses to verify
Suggested by a throwaway prototype run with arbitrary parameters, so no numbers are kept. They may not hold for the values we choose; test them in OMNeT++.

- Under binomial CR, low-mean terminals can starve even when the total load is well below capacity.
- M affects throughput even in saturation. Under binomial CR there may be an intermediate optimum: small M serves few terminals, large M leaves packets that do not fit.
- High utilisation of the used blocks can coexist with low throughput.
- `best` fit may gain slightly over `next` fit, more so as M grows. `first` and `worst` were not tried.

## Analyses to consider
1. Capacity: largest N supported by each M, per CR scenario (main).
2. Fairness in overload: effect of M on aggregate and worst-terminal throughput; Lorenz curves; per-terminal throughput vs mean CR.
3. Fit policies and their interaction with M: small pilot first, keep one policy if they are equivalent.

## Open points for the team
- [ ] Agree on the objective above.
- [ ] Value of X (> 40 ms), with a justification, and a practical criterion to declare a queue stable.
- [ ] Binomial scenario: agree on evenly spaced p_i, and choose p_min and p_max with a justification.
- [ ] Exact KPI formulas, including unused blocks in utilisation.
- [ ] Is `fitPolicy` a secondary factor or out of scope?
- [ ] Levels for N, M, load and packet sizes, with a justification for each.
- [ ] Solve one slot by hand (e.g. N=3, M=2) as the first verification test.
- [ ] Optional: confirm random tie-breaking with Dr. Nardini (the specs do not mention ties).
