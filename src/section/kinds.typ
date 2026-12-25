#import "section.typ": primary_chords_policy, section
#import "../chord.typ": chord_text, reset_chord_category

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

#let prechorus_counter = counter("prechorus")
#let prechorus = section.with(
  kind: "prechorus",
  section_counter: prechorus_counter,
  chords_policy: primary_chords_policy.every_occurence,
  marker: (
    prefix: "P",
    suffix: ":",
    numbering: "1",
    style: text.with(weight: "bold"),
    autohide: true,
  ),
  stroke: (
    thickness: 0.125em,
    paint: navy.lighten(50%),
  ),
)

#let bridge_counter = counter("bridge")
#let bridge = section.with(
  kind: "bridge",
  section_counter: bridge_counter,
  chords_policy: primary_chords_policy.every_occurence,
  marker: (
    prefix: "B",
    suffix: ":",
    numbering: "1",
    style: text.with(weight: "bold"),
    autohide: true,
  ),
  stroke: (
    thickness: 0.125em,
    paint: navy,
    dash: "dotted",
  ),
)

#let solo_counter = counter("solo")
#let solo = section.with(
  kind: "solo",
  section_counter: solo_counter,
  chords_policy: primary_chords_policy.every_occurence,
  marker: (
    prefix: "S",
    suffix: ":",
    numbering: none,
    style: text.with(weight: "bold"),
    autohide: true,
  ),
  stroke: (
    thickness: 0.125em,
    paint: gray.lighten(30%),
    dash: "dotted",
  ),
  hide_without_chords: true,
  body_style: body => text(weight: "bold", chord_text(body)),
)

#let reset_section_counters() = {
  chorus_counter.update(0)
  verse_counter.update(0)
  prechorus_counter.update(0)
  bridge_counter.update(0)
  solo_counter.update(0)
  reset_chord_category()
}
