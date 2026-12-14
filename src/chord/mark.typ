/// Check if `it` is labelled as a chord
///
/// - it ():
/// -> bool
#let is_chord(it) = it.at("label", default: none) == <chord-mark>
