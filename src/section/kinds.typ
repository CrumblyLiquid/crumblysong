#import "section.typ": primary_chords_policy, section
#import "../chord.typ": reset_chord_category

#let chorus_counter = counter("chorus")
#let chorus = section.with(
  kind: "chorus",
  section_counter: chorus_counter,
  chords_policy: primary_chords_policy.every_occurence,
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
  fill: navy.transparentize(95%),
)

#let verse_counter = counter("verse")
#let verse = section.with(
  kind: "verse",
  section_counter: verse_counter,
  chords_policy: primary_chords_policy.first_occurence,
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
  reset_chord_category()
}
