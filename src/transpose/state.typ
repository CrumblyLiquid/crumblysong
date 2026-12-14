/// Current transposition state (how much to transpose by)
#let transpose_state = state("transpose_amount", (0,))

/// Transpose chords in a given part of the document
///
/// Internally this only sets the transposition state
/// before evaluating the given part
/// and resetting the value afterwards.
///
/// - amount (int): Number of semitones to transpose by
/// - doc (content): Content to which transposition should be applied
/// -> content
#let transpose_absolute(amount, doc) = {
  if type(amount) != int {
    panic("Transposition amount was not an integer value")
  }

  transpose_state.update(stack => stack + (amount,))
  doc
  transpose_state.update(stack => stack.slice(0, -1))
}

#let transpose_offset(offset, doc) = {
  if type(offset) != int {
    panic("Transposition amount was not an integer value")
  }

  transpose_state.update(stack => stack + (stack.last() + offset,))
  doc
  transpose_state.update(stack => stack.slice(0, -1))
}
