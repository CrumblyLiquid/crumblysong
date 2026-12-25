#import "ribbon.typ": chord_height, find_first_chord
#import "marker.typ": section_marker
#import "snippet.typ": get_snippet
#import "../chord.typ": (
  category, chord_category_scope, chords_enabled, chords_enabled_scope,
  line_end_mark, traverse_content,
)

#let primary_chords_policy = (
  every_occurence: "every",
  first_occurence: "first",
  manual: "manual",
)

#let policy_category(policy) = (n, current) => {
  if (
    policy == primary_chords_policy.every_occurence
      or (policy == primary_chords_policy.first_occurence and n == 0)
  ) {
    category.primary
  } else {
    current
  }
}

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
/// - fill (color, gradient, none): Background behind the section body,
///                                 starting at the ribbon
///                                 (same outsets as the ribbon)
/// - doc (content): Content of the section (lyrics and/or chords)
/// -> content
#let section(
  ref: none,
  kind: none,
  section_counter: none,
  chords_policy: none,
  marker: (),
  marker_width: 1.75em,
  spacing: 0.75em,
  overshoot: 0.25em,
  stroke: none,
  fill: none,
  ..args,
) = {
  let doc = args.pos().at(0, default: none)
  let first_chord = find_first_chord(doc)

  if doc != none and ref == none {
    let (annotated_doc, last_chord) = traverse_content(doc, none)
    annotated_doc = if last_chord != none {
      annotated_doc + line_end_mark(last_chord)
    } else {
      annotated_doc
    }
    doc = chord_category_scope(
      section_kind: kind,
      category_input: policy_category(chords_policy),
      annotated_doc,
    )
  }

  context {
    let first_chord_height = chord_height(first_chord)

    if ref == none and section_counter != none {
      section_counter.step()
    }

    let section_content = if doc == none and ref != none {
      chords_enabled_scope(enabled: false, get_snippet(ref: ref))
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
        fill: fill,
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
      marker: box(width: marker_width, align(right, assembled_marker)),
      body-indent: spacing,
      body,
    )
  }
}
