/// Returns the text height
///
/// -> length
#let text_height() = {
  return measure([~]).height
}

/// Create colored boxes around
/// chords and some lyrics
/// for debugging
/// -> state
#let debug_boxes = state("debug_boxes", false)

#let chord_box(spacing: 0em, debug: false, chord) = {
  box(
    stroke: if debug { green.transparentize(40%) } else { none },
    inset: (bottom: spacing),
    chord,
  )
}

#let chord_top(
  opts: (spacing: 0.5em, scale: 100%, alt: false, style: none),
  debug: false,
  chord,
) = {
  let style = opts.at("style", default: none)
  let styled_chord = if style == none { chord } else { style(chord) }
  let box = chord_box(spacing: opts.spacing, debug: debug, styled_chord)

  let scaled_box = if opts.scale != 100% {
    scale(opts.scale, reflow: true, box)
  } else {
    box
  }

  scaled_box
}

#let stacked_chord(opts: none, debug: false, chord, text) = {
  let top = chord_top(opts: opts, debug: debug, chord)

  if not opts.alt {
    // Standard
    box(
      stroke: if debug { red.transparentize(40%) } else { none },
      stack(top, text),
    )
  } else {
    // Alternative
    box(
      stroke: if debug { red.transparentize(40%) } else { none },
      {
        place(alignment.bottom, top, dy: -text_height())
        text
      },
    )
  }
}

#let hovering_chord(opts: none, debug: false, chord) = {
  let top = chord_top(opts: opts, debug: debug, chord)

  if not opts.alt {
    // Standard
    box(
      stroke: if debug { red.transparentize(40%) } else { none },
      place(top),
      height: text_height() + measure(top).height,
    )
  } else {
    // Alternative
    box(
      stroke: if debug { red.transparentize(40%) } else { none },
      place(alignment.bottom, top, dy: -text_height()),
    )
  }
}
