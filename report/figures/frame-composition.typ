#import "@preview/lovelace:0.3.0": pseudocode-list

#let size = math.op("size")
#let free = math.op("free")
#let bytes = math.op("bytes")

#set align(center)
#set par(justify: false)
#block(width: 100%, pseudocode-list(
  booktabs: true,
  booktabs-stroke: 0.8pt,    // the same rule weight as the tables
  stroke: none,              // no indentation connectors, as in algorithmicx
  line-gap: 0.50em,          // the leading of the body text
)[
  - *Input:* queue $Q_i$ and reported coding rate $r_i$ of each terminal $i$, number of blocks $M$
  - *Output:* frame $F$
  + $F <- emptyset$
  + $T <-$ random permutation of the $N$ terminals
  + sort $T$ by decreasing $r_i$ 
  + *for each* terminal $i in T$ *do*
    + $C <- floor(bytes(r_i) \/ M)$
    + *while* $Q_i != emptyset$ *do*
      + $p <-$ first packet in $Q_i$
      + $b <-$ first block of $i$ in $F$ such that $free(b) >= size(p)$
      + *if* there is no such block *then*
        + *if* $size(p) > C$ *or* $|F| = M$ *then*
          + *break* 
        + *end if*
        + $b <-$ new block of $i$, with $free(b) = C$
        + append $b$ to $F$
      + *end if*
      + move $p$ from $Q_i$ to $b$
      + $free(b) <- free(b) - size(p)$
    + *end while*
  + *end for*
  + *return* $F$
])
