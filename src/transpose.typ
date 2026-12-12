/// Chord transposition logic

/// Current transposition state (how much to transpose by)
#let transpose_state = state("transpose_amount", 0)

/// Transpose chords in a given part of the document
///
/// Internally this only sets the transposition state
/// before evaluating the given part
/// and resetting the value afterwards.
///
/// - amount (int): Number of semitones to transpose by
/// - doc (content): Content to which transposition should be applied
/// -> content
#let transpose(amount, doc) = context {
  if type(amount) != int {
    panic("Transposition amount was not an integer value")
  }

  let old_amount = transpose_state.get()
  transpose_state.update(amount)
  doc
  transpose_state.update(old_amount)
}

#let notes_sharp = (
  "C",
  "C#",
  "D",
  "D#",
  "E",
  "F",
  "F#",
  "G",
  "G#",
  "A",
  "A#",
  "H",
)

#let notes_flat = (
  "C",
  "Db",
  "D",
  "Eb",
  "E",
  "F",
  "Gb",
  "G",
  "Ab",
  "A",
  "B",
  "H",
)

/// Converts Typst content
/// (e.g. [Ami]) into a raw string ("Ami")
///
/// - c (content): Chord in content form
/// -> str
#let content_to_str(c) = {
  if type(c) == str { return c }
  if type(c) == content {
    if c.has("text") { return c.text }
    if c.has("children") { return c.children.map(content_to_str).join() }
  }
  return ""
}

/// Transpose part of the chord
/// (doesn't handle slashes)
///
/// - amount (int): How much to transpose by
/// - part (str): Part of the chord
/// -> str
#let transpose_part(amount: int, part) = {
  // Separate the root note from the suffix
  let match = part.match(regex("^([A-H][#b]?)(.*)"))
  if match != none {
    /// Root note (C, F#, Bb)
    let note = match.captures.at(0)
    /// Chord suffix (mi, maj7, dim)
    let suffix = match.captures.at(1)

    // Find note index
    let index = notes_sharp.position(n => n == note)
    if index == none {
      index = notes_flat.position(n => n == note)
    }

    // Transpose
    if index != none {
      let transposed_index = calc.rem-euclid(index + amount, 12)
      return notes_sharp.at(transposed_index) + suffix
    }
  }

  // Failed to match so just return the input
  return part
}

/// Parses a chord string, finds the root note, and transposes it
///
/// - chord (content):
/// - amount (int):
/// -> content
#let transpose_chord(chord, amount: int) = {
  if amount == 0 { return chord }

  // We have to convert the content into
  // a string so that we can operate on it
  let chord_str = content_to_str(chord)
  if chord_str == "" { return chord }

  // Process each part of the chord separately
  // (parts are separated by `/`)
  return chord_str
    .split(" ")
    .map(chord_part => {
      chord_part.split("/").map(transpose_part.with(amount: amount)).join("/")
    })
    .join(" ")
}

/// Automatically transpose the chord
/// based on the current `transpose_state`
///
/// - chord (content): Chord content to transpose
/// -> content
#let transpose_automatic(chord) = context {
  let amount = int(transpose_state.get())
  return transpose_chord(amount: amount, chord)
}
