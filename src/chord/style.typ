#import "options/mode.typ" as mode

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
