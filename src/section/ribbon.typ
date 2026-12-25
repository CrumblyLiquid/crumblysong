#import "../chord.typ": is_floating_chord, render_chord, text_height

/// Walks the content tree to find the first marked chord
///
/// - it (content): Content tree to walk
/// -> content, bool, none
#let walk_first_chord(it) = {
  // Reached the end of the tree
  if it == none { return none }

  // Found the chord
  if is_floating_chord(it) { return it }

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

  return result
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
  calc.max(0pt, measure(render_chord(chord)).height - text_height())
}
