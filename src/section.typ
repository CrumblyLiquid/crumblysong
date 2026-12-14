#import "./chord.typ": chord_mode_scope, is_chord, mode, text_height

/// Walks the content tree to find the first marked chord
///
/// - it (content): Content tree to walk
/// -> content, bool, none
#let walk_first_chord(it) = {
  // Reached the end of the tree
  if it == none { return none }

  // Found the chord
  if is_chord(it) { return it }

  // Reached the end of line/paragraph
  // so we should stop since we only care about
  // chords on the first line
  if it.func() in (linebreak, parbreak) { return false }

  // Walk the inside of the functions
  if it.func() in (strong, emph) {
    return walk_first_chord(it.body)
  }

  // Walk the children
  if it.has("children") {
    for child in it.at("children") {
      let result = walk_first_chord(child)
      if result != none {
        // Either a chord was found (returns chord)
        // or linebreak/parbreak was reached (returns false)
        return result
      }
    }

    // Haven't found anything in the children
    return none
  }

  return none
}

/// Finds the first marked chord
///
/// - it (content): Content tree to walk
/// -> content, none
#let find_first_chord(it) = {
  let result = walk_first_chord(it)
  if type(result) != content {
    return none
  }

  return content
}

/// Height of the chord top as approximated by
/// subtracting unstyled text height from total chord height
///
/// - chord (content, none): Output of first_chord
/// -> length
#let chord_height(chord) = {
  // No chords found either on the first line or
  if type(chord) != content { return 0em }

  // Sometimes chords can have negative size
  // (alternative-hovering or hidden)
  calc.max(0pt, measure(chord).height - text_height())
}

/// Returns correctly formatted section index
/// or none if nothing should be displayed
///
/// - ref (label): Reference to another section
/// - section_counter (counter): Section type counter
/// - numbering (function): Numbering function
/// -> content
#let section_index(ref: none, section_counter: none, numbering: none) = {
  if section_counter == none or numbering == none {
    return none
  }

  let counter_value = if ref != none {
    section_counter.at(ref).first() + 1
  } else {
    section_counter.at(here()).first() + 1
  }

  std.numbering(numbering, counter_value)
}

/// Number of sections of this type in the current song
///
/// - section_counter (counter): Section type counter
/// -> int
#let section_count(section_counter) = {
  let song_end = query(selector(<song-end>).after(here()))
  let value = if song_end.len() > 0 {
    section_counter.at(song_end.first().location())
  } else {
    // Fallback for when there's no song_end (outside of a song environment)
    section_counter.final()
  }

  value.first()
}

/// Assembles section marker
///
/// - ref (label): Reference to another section
/// - section_counter (counter): Section type counter
/// - marker (dictionary): Marker settings
/// -> content
#let section_marker(ref: none, section_counter: none, marker: none) = {
  let index = if (
    section_counter != none
      and marker.at("autohide", default: false)
      and section_count(section_counter) == 1
  ) {
    none
  } else {
    section_index(
      ref: ref,
      section_counter: section_counter,
      numbering: marker.at("numbering", default: none),
    )
  }

  show: marker.at("style", default: body => { body })

  marker.at("prefix", default: none)
  index
  marker.at("suffix", default: none)
}

/// Marks a snippet from a section to be used for references
///
/// - body (content): Content of the snippet
/// -> content
#let snip(body) = {
  [#metadata(body)<snip>]
  body
}

/// Returns snippet for the section specified by `ref`
///
/// - ref (label): Reference to another section
/// -> content
#let get_snippet(ref: none) = {
  if ref == none {
    return none
  }

  let start = locate(ref)
  let end = query(selector(<section-end>).after(start)).first().location()

  let snips = query(selector(<snip>).after(start).before(end))

  if snips.len() == 0 {
    return none
  }

  snips.first().value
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

#let reset_counters() = {
  chorus_counter.update(0)
  verse_counter.update(0)
}
