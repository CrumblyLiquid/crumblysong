#import "ribbon.typ": chord_height, find_first_chord
#import "marker.typ": section_marker
#import "snippet.typ": get_snippet
#import "../chord.typ": chord_mode_scope, mode

/// Generic song section
///
/// - ref (label): Reference to an existing section
/// - marker (dictionary): Marker settings (prefix, suffix, numbering, autohide)
/// - section_counter (counter): Section counter
/// - spacing (length): Spacing between the section marker
///                     and the section body
///                     (stroke thickness doesn't affect spacing)
/// - overshoot (length): Ribbon overshoot over the top/bottom
///                       (not divided between the top and bottom)
/// - stroke (dictionary): Ribbon stroke settings
/// - doc (content): Content of the section (lyrics and/or chords)
/// -> content
#let section(
  ref: none,
  marker: (),
  section_counter: none,
  spacing: 0.75em,
  overshoot: 0.25em,
  stroke: none,
  ..args,
) = {
  let doc = args.pos().at(0, default: none)
  let first_chord = find_first_chord(doc)

  context {
    let first_chord_height = chord_height(first_chord)

    if section_counter != none and ref == none {
      section_counter.step()
    }

    let section_content = if doc == none and ref != none {
      chord_mode_scope(mode: mode.disabled, get_snippet(ref: ref))
      [...]
    } else {
      doc
    }

    // === Marker ===
    let assembled_marker = section_marker(
      ref: ref,
      section_counter: section_counter,
      marker: marker,
    )

    // === Body ===
    let body = {
      block(
        stroke: (left: stroke),
        outset: (
          left: spacing / 2,
          top: overshoot - first_chord_height,
          bottom: overshoot,
        ),
        section_content,
      )
      [#metadata(none)<section-end>]
    }

    list(
      marker: assembled_marker,
      body-indent: spacing,
      body,
    )
  }
}
