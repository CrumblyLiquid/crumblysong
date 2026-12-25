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
    if c.func() == [ ].func() { return " " }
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
#let transpose_part(amount: 0, part) = {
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
/// - amount (int):
/// - chord (content):
/// -> content
#let transpose_chord(amount: 0, chord) = {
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
