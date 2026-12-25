#import "options.typ": chord_setting, chords_enabled, settings
#import "../transpose.typ": transpose_chord, transpose_state

/// Whether chords are shown at all here
/// (not disabled by a scope or by the `chords` input)
///
/// -> bool
#let inline_chords_shown() = (
  chords_enabled.get().last() and chord_setting.get() != settings.disabled
)

#let inline_chord(
  ..args,
) = context {
  let chord = args.pos().first()
  let text = args.pos().at(1, default: none)

  // Chords disabled
  if not inline_chords_shown() {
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

/// `node` with every text in it transposed as chords
/// (a show rule on `text` would match its own output)
///
/// - amount (int): Semitones
/// - node (content):
/// -> content
#let transpose_words(amount, node) = {
  if node.func() == text {
    transpose_chord(amount: amount, node.text)
  } else if node.has("children") {
    node.children.map(child => transpose_words(amount, child)).join()
  } else {
    node
  }
}

/// Every word in `body` is a chord (transposed).
/// (hidden when chords are disabled)
///
/// - body (content):
/// -> content
#let chord_text(body) = context {
  if not inline_chords_shown() {
    return
  }

  let transpose_amount = transpose_state.get().last()
  if transpose_amount == 0 {
    return body
  }

  transpose_words(transpose_amount, body)
}
