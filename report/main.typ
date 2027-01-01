#set document(title: "Scheduling of Satellite Communications")
#set page(paper: "a4", margin: 2.8cm)
#set text(font: "New Computer Modern", size: 11pt)
#set par(justify: true)
#set heading(numbering: "1.1")
#show heading: set block(above: 1.6em, below: 1em)

#show figure: set block(above: 1.6em, below: 1.6em)
#show heading.where(level: 1): it => [#pagebreak(weak: true)#it]

#show title: set text(size: 21pt)

#align(center)[
  #v(1fr)
  #image("assets/logo.svg", width: 4.5cm)
  #v(0.8cm)
  #text(size: 20pt, smallcaps[Università di Pisa])

  #set text(size: 13pt)
  #smallcaps[Master of Science in Computer Engineering]

  #smallcaps[Performance Evaluation of Computer Systems and Networks]

  #v(1.5cm)
  #line(length: 100%, stroke: 0.5pt)
  #v(0.5cm)
  #title()
  #v(0.5cm)
  #line(length: 100%, stroke: 0.5pt)
  #v(1.5cm)

  #align(left)[
    _Project members:_ \
    Lorenzo Bartalucci \
    Francesco De Iasio \
    Luca Maietti
  ]

  #v(1.5cm)
  #smallcaps[Academic Year 2026/2027]
  #v(1fr)
]

#set page(numbering: "1")
#counter(page).update(1)

#outline()
#pagebreak()

#include "chapters/01-system-description.typ"
#include "chapters/02-objective-and-performance-indicators.typ"
#include "chapters/03-system-model.typ"
#include "chapters/04-simulator-design.typ"
#include "chapters/05-verification-and-validation.typ"
#include "chapters/06-experimental-design.typ"
#include "chapters/07-results.typ"
#include "chapters/08-conclusions.typ"

#counter(heading).update(0)
#set heading(numbering: "A.1", supplement: [Appendix])

#include "chapters/appendix-a.typ"
