#import "options.typ": (
  category as category_t, chord_setting, chords_enabled, get_options,
)
#import "render.typ": stacked_chord, text_height

/// Vertical space as tall as what a chord adds above a line
///
/// - category (str): "primary" or "secondary",
///                   the size of chord to make room for
/// -> content
#let chord_space(category: "primary") = context {
  let options = get_options(
    chords_enabled: chords_enabled.get().last(),
    current_setting: chord_setting.get(),
    current_category: category,
  )

  if not options.enabled {
    return
  }

  let chord = stacked_chord(opts: options.options, "C", [~])
  v(calc.max(0pt, measure(chord).height - text_height()))
}

/// Column break followed by `chord_space`
/// so that the next column's first line
/// is level with a first line that has chords
///
/// - category (str): See `chord_space`
/// -> content
#let chord_colbreak(category: "primary") = {
  colbreak()
  chord_space(category: category)
}
