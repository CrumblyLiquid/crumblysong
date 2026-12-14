#import "options/opts.typ" as opts_t
#import "options/spacing.typ" as spacing_t
#import "options/mode.typ" as mode
#import "style.typ": chord_mode
#import "render.typ": debug_boxes, hovering_chord, stacked_chord
#import "../transpose.typ": transpose_chord, transpose_state

#let chord_inner(
  opts: opts_t.standard,
  spacing: spacing_t.word,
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
      or (opts != none and opts.alt and current_mode == mode.standard)
  ) {
    return text
  }

  let transpose_amount = transpose_state.get().last()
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

/// Marks the chord with a label so it can be located
/// while walking the content tree
///
/// - args (): `chord_inner` arguments
/// -> content
#let chord(..args) = [#chord_inner(..args)<chord-mark>]

#let c = chord
