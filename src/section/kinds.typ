#import "section.typ": section

#let chorus_counter = counter("chorus")
#let chorus = section.with(
  section_counter: chorus_counter,
  marker: (
    prefix: "R",
    suffix: ":",
    numbering: "1",
    style: text.with(weight: "bold"),
    autohide: true,
  ),
  stroke: (
    thickness: 0.125em,
    paint: navy,
  ),
)

#let verse_counter = counter("verse")
#let verse = section.with(
  section_counter: verse_counter,
  marker: (
    numbering: "1.",
    style: text.with(weight: "bold"),
    autohide: false,
  ),
  stroke: (
    thickness: 0.125em,
    paint: gray,
  ),
)

#let reset_section_counters() = {
  chorus_counter.update(0)
  verse_counter.update(0)
}
