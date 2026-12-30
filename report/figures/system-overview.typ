#import "@preview/fletcher:0.5.8": diagram, node, edge

#diagram(
  spacing: (16mm, 7mm),
  node-stroke: 0.6pt,
  node-inset: 7pt,
  node-corner-radius: 2pt,

  node((0, 0), [Queue 1], name: <q1>),
  node((0, 1), $dots.v$, stroke: none),
  node((0, 2), [Queue $N$], name: <qn>),
  node((1, 1), [Scheduler], name: <sched>),
  node(
    enclose: (<q1>, <qn>, <sched>),
    stroke: (paint: gray, dash: "dashed"),
    inset: 10pt,
    name: <gs>,
  ),
  node((0.5, -0.85), [Ground Station (GS)], stroke: none),

  node((2.3, 1), [Satellite], name: <sat>),

  node((3.6, 0), [Terminal 1], name: <t1>),
  node((3.6, 1), $dots.v$, stroke: none),
  node((3.6, 2), [Terminal $N$], name: <tn>),

  edge(<q1>, <sched>, "->"),
  edge(<qn>, <sched>, "->"),
  edge(<sched>, <sat>, "->", [frame], shift: 3pt, label-side: left),
  edge(<sat>, <sched>, "-->", [CRs], shift: 3pt, label-side: left),
  edge(<sat>, <t1>, "->", shift: 3pt),
  edge(<t1>, <sat>, "-->", shift: 3pt),
  edge(<sat>, <tn>, "->", shift: 3pt),
  edge(<tn>, <sat>, "-->", shift: 3pt),
)
