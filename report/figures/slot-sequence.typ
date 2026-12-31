#import "@preview/fletcher:0.5.8": diagram, node, edge

#set text(size: 9pt)
#diagram(
  spacing: (30mm, 7mm),
  node-stroke: 0.6pt,
  node-inset: 6pt,
  node-corner-radius: 2pt,

  // Modules and their lifelines
  node((0, 0), [`terminal[i]`], name: <t>),
  node((1, 0), [`satellite`], name: <sat>),
  node((2, 0), [`packetScheduler`], name: <sched>),
  edge((0, 0), (0, 7.6), "--", stroke: gray),
  edge((1, 0), (1, 7.6), "--", stroke: gray),
  edge((2, 0), (2, 7.6), "--", stroke: gray),

  // Events of a slot, from top to bottom
  node((0, 1), [`slotTimer` expires: \ draw the coding rate], fill: white),
  edge((0, 2), (1, 2), "->", [`CodingRateReport`]),
  edge((1, 3), (2, 3), "->", [`CodingRateReport`]),
  node((2, 4), [all $N$ reports received: \ compose the frame], fill: white),
  edge((2, 5), (1, 5), "->", [`Frame`], label-side: right),
  edge((1, 6), (0, 6), "->", [`Frame` (copy)], label-side: right),
  node((0, 7), [record the statistics], fill: white),
)