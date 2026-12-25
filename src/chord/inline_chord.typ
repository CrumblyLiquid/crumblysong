#import "options.typ": chords_enabled

#let inline_chord(
  ..args,
) = context {
  let chord = args.pos().first()
  let text = args.pos().at(1, default: none)

  let enabled = chords_enabled.get().last()
  // Chords disabled
  if (not enabled) {
    return text
  }

  // No chord given -> just print the text
  if (chord == none) {
    return text
  }

  let transpose_amount = transpose_state.get().last()
  let chord = transpose_chord(amount: transpose_amount, chord)

  return {
    chord
    text
  }
}

#let i = inline_chord
