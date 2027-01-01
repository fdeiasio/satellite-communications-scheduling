#import "@preview/fletcher:0.5.8": diagram, node, edge

#set text(size: 9pt)
#diagram(
  spacing: (11mm, 6mm),
  node-stroke: 0.6pt,
  node-inset: 7pt,
  node-corner-radius: 2pt,

  node((0, 0), [`packetGenerator[0]`], name: <g1>),
  node((0, 1), $dots.v$, stroke: none),
  node((0, 2), [`packetGenerator[N-1]`], name: <gn>),
  node((1, 1), [`packetScheduler`], name: <sched>),
  node(
    enclose: (<g1>, <gn>, <sched>),
    stroke: (paint: gray, dash: "dashed"),
    inset: 10pt,
    name: <gs>,
  ),
  node((0.5, -0.85), [`groundStation`], stroke: none),

  node((2, 1), [`satellite`], name: <sat>),

  node((3, 0), [`terminal[0]`], name: <t1>),
  node((3, 1), $dots.v$, stroke: none),
  node((3, 2), [`terminal[N-1]`], name: <tn>),

  edge(<g1>, <sched>, "->"),
  edge(<gn>, <sched>, "->"),
  edge(<sched>, <sat>, "->", shift: 5pt),
  edge(<sat>, <sched>, "-->", shift: 5pt),
  edge(<sat>, <t1>, "->", shift: 5pt),
  edge(<t1>, <sat>, "-->", shift: 5pt),
  edge(<sat>, <tn>, "->", shift: 5pt),
  edge(<tn>, <sat>, "-->", shift: 5pt),
)