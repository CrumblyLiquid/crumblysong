#import "./transpose.typ": transpose_automatic
#import "./chord/opts.typ" as opts
#import "./chord/spacing.typ" as spacing
#import "./chord/mode.typ" as mode

/// Create colored boxes around
/// chords and some lyrics
/// for debugging
/// -> state
#let debug_boxes = state("debug_boxes", false)

/// Hide chords
/// -> state
#let chord_mode = state("chord_mode", mode.all)

#let chord_mode_scope(mode: mode.all, doc) = {
  let previous = chord_mode.get()
  chord_mode.update(mode)
  doc
  chord_mode.update(previous)
}

#let chord_box(spacing: relative, chord) = context {
  box(
    stroke: if debug_boxes.get() { green.transparentize(40%) } else { none },
    inset: (bottom: spacing),
    chord,
  )
}

#let chord_top(
  opts: (spacing: 0.5em, scale: 100%, alt: false),
  chord,
) = context {
  let box = scale(opts.scale, reflow: true, chord_box(
    spacing: opts.spacing,
    chord,
  ))

  if opts.alt != none {
    box
  } else {
    place(bottom, float: true, box)
  }
}

#let stacked_chord(opts: dictionary, chord, text) = context {
  let top = if not opts.alt {
    [#chord_top(opts: opts, chord) <chord>]
  } else {
    [#chord_top(opts: opts, chord) <chord-alt>]
  }

  if not opts.alt {
    // Standard
    box(
      stroke: if debug_boxes.get() { red.transparentize(40%) } else { none },
      stack(top, text),
    )
  } else {
    // Alternative
    box(
      stroke: if debug_boxes.get() { red.transparentize(40%) } else { none },
      {
        place(alignment.bottom, top, dy: -measure([~]).height)
        text
      },
    )
  }
}

#let hovering_chord(opts: dictionary, chord) = context {
  let top = if not opts.alt {
    [#chord_top(opts: opts, chord) <chord>]
  } else {
    [#chord_top(opts: opts, chord) <chord-alt>]
  }

  if not opts.alt {
    // Standard
    box(
      stroke: if debug_boxes.get() { red.transparentize(40%) } else { none },
      place(top),
      height: measure([~]).height + measure(top).height,
    )
  } else {
    // Alternative
    box(
      stroke: if debug_boxes.get() { red.transparentize(40%) } else { none },
      place(alignment.bottom, top, dy: -measure([~]).height),
    )
  }
}

#let chord(
  opts: opts.standard,
  spacing: spacing.disabled,
  ..content,
) = context {
  let chord = content.pos().first()
  let text = content.pos().at(1, default: none)

  let current_mode = chord_mode.get()
  if (
    // No chord given -> just print the text
    chord == none
      // Hide all chords
      or current_mode == mode.disabled
      // Hide alternative chords (only standard chords are enabled)
      or (opts.alt and current_mode == mode.standard)
  ) {
    return text
  }

  let chord = transpose_automatic(chord)

  // Inline mode
  if opts == none {
    return {
      chord
      text
    }
  }

  // TODO: Automatic spacing
  if spacing != none {}

  if text == none {
    // Not attached to any text
    hovering_chord(opts: opts, chord)
  } else {
    // Attached to some text
    stacked_chord(opts: opts, chord, text)
  }
}

#let c = chord
