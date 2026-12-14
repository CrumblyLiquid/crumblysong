#import "./transpose.typ": transpose_chord, transpose_state
#import "./chord/opts.typ" as opts
#import "./chord/spacing.typ" as spacing
#import "./chord/mode.typ" as mode

/// Create colored boxes around
/// chords and some lyrics
/// for debugging
/// -> state
#let debug_boxes = state("debug_boxes", false)

/// Chord mode state stack
/// (read the last one for the currently active one)
///
/// Making this a stack means `chord_mode_scope`
/// doesn't require a context since we don't query
/// the state to save the "previous" value
///
/// -> state
#let chord_mode = state("chord_mode", (mode.all,))

// TODO: Comment `chord_mode_scope`

///
///
/// - mode ():
/// - doc ():
/// ->
#let chord_mode_scope(mode: mode.all, doc) = {
  chord_mode.update(stack => stack + (mode,))
  doc
  chord_mode.update(stack => stack.slice(0, -1))
}

/// Returns the text height
///
/// -> length
#let text_height() = {
  return measure([~]).height
}

#let chord_box(spacing: relative, debug: false, chord) = {
  box(
    stroke: if debug { green.transparentize(40%) } else { none },
    inset: (bottom: spacing),
    chord,
  )
}

#let chord_top(
  opts: (spacing: 0.5em, scale: 100%, alt: false),
  debug: false,
  chord,
) = {
  let box = chord_box(spacing: opts.spacing, debug: debug, chord)

  let scaled_box = if opts.scale != 100% {
    scale(opts.scale, reflow: true, box)
  } else {
    box
  }

  // TODO: Why none here?
  // opts.alt should be true/false
  if opts.alt != none {
    scaled_box
  } else {
    place(bottom, float: true, scaled_box)
  }
}

#let stacked_chord(opts: dictionary, debug: false, chord, text) = {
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

#let hovering_chord(opts: dictionary, debug: false, chord) = {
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

#let chord_inner(
  opts: opts.standard,
  spacing: spacing.word,
  ..content,
) = context {
  let chord = content.pos().first()
  let text = content.pos().at(1, default: none)

  let current_mode = chord_mode.get().last()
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

  let transpose_amount = int(transpose_state.get())
  let chord = transpose_chord(amount: transpose_amount, chord)

  // Inline mode
  if opts == none {
    return {
      chord
      text
    }
  }

  let debug = debug_boxes.get()

  // TODO: Automatic spacing
  if spacing != none {}

  if text == none {
    // Not attached to any text
    hovering_chord(opts: opts, debug: debug, chord)
  } else {
    // Attached to some text
    stacked_chord(opts: opts, debug: debug, chord, text)
  }
}

/// Check if `it` is labelled as a chord
///
/// - it ():
/// -> bool
#let is_chord(it) = it.at("label", default: none) == <chord-mark>

/// Marks the chord with a label so it can be located
/// while walking the content tree
///
/// - args (): `chord_inner` arguments
/// -> content
#let chord(..args) = [#chord_inner(..args)<chord-mark>]

#let c = chord
