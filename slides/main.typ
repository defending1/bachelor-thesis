#import "lib.typ": *
#import "figures/grazie_cetz.typ": grazie-cetz-horizontal, grazie-cetz-angled



#show: simple-theme.with(
  aspect-ratio: "4-3",
  footer: [],
  config-common(
    frozen-counters: (theorem-counter,),
    reset-footnote-number-per-slide: false,
    label-only-on-last-subslide: (figure, math.equation, heading, footnote, block),
  ),  // freeze theorem counter for animation
  config-info(
    title: [Tensor Canonical Polyadic Decomposition\ and the Complexity of Matrix Multiplication],
    subtitle: [Tesi di laurea triennale],
    author: [Alberto Defendi],
    advisor: [Prof. Leonardo Robol],
    date: "25 Settembre 2026",
    institution: [Università di Pisa],
  ),
)

#show: show-theorion
#set text(lang: "it")
#show: show-bibliography-as-footnote
#show bibliography: set text(size: 0.74em)


#set heading(numbering: numbly("{1}.", default: "1.1"))

#title-slide()

#include "sections/00-section.typ"
#include "sections/01-section.typ"
#include "sections/02-section.typ"
#include "sections/03-section.typ"
#include "sections/04-section.typ"

#empty-slide[
  #align(center + horizon)[
    #grazie-cetz-horizontal(scale: 0.25)
  ]
]

#bibliography("Thesis.bib")

#include "sections/05-bonus.typ"
