#import "ribbon.typ": chord_height, find_first_chord
#import "marker.typ": section_marker
#import "snippet.typ": get_snippet
#import "../chord.typ": (
  category, chord_category_scope, chords_enabled, chords_enabled_scope,
  inline_chords_shown, line_end_mark, traverse_content,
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
/// - kind (str, none): Section kind (used to count occurrences for `chords_policy`)
/// - section_counter (counter): Section counter
/// - chords_policy (str, none): Which occurrences get primary chords
///                              (see `primary_chords_policy`)
/// - marker (dictionary): Marker settings
///                        (prefix, suffix, numbering, style, autohide)
/// - marker_width (length): Width of the box of the marker
/// - spacing (length): Spacing between the section marker and the section body
///                     (stroke thickness doesn't affect spacing)
/// - overshoot (length): Ribbon overshoot over the top/bottom
///                       (not divided between the top and bottom)
/// - stroke (dictionary): Ribbon stroke settings
/// - fill (color, gradient, none): Background behind the section body,
///                                 starting at the ribbon
///                                 (same outsets as the ribbon)
/// - hide_without_chords (bool): Hide the whole section when chords are disabled
/// - body_style (function, none): Function applied to the section body
/// - doc (content): Content of the section
/// -> content
#let section(
  ref: none,
  kind: none,
  section_counter: none,
  chords_policy: none,
  marker: (:),
  marker_width: 1.75em,
  spacing: 0.75em,
  overshoot: 0.25em,
  stroke: none,
  fill: none,
  hide_without_chords: false,
  body_style: none,
  ..args,
) = {
  let doc = args.pos().at(0, default: none)
  let first_chord = find_first_chord(doc)

  if doc != none {
    let (annotated_doc, last_chord) = traverse_content(doc, none)
    doc = if last_chord != none {
      annotated_doc + line_end_mark(last_chord)
    } else {
      annotated_doc
    }
  }

  if doc != none and ref == none {
    doc = chord_category_scope(
      section_kind: kind,
      category_input: policy_category(chords_policy),
      doc,
    )
  }

  context {
    // Not counted either, so the numbering of the visible ones stays right
    if hide_without_chords and not inline_chords_shown() {
      return
    }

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

    if body_style != none {
      section_content = body_style(section_content)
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
        breakable: false,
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
