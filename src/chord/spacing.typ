#import "render.typ": chord_top
#import "../transpose.typ": transpose_chord

#let between = (
  nothing: "none",
  word: "word",
)

// - min-space: Minimum distance between two chords
// - spacer: Shown in the padding when a chord sits inside a word (or none)
// - stretch: Whether the spacer is stretched to fill the padding
//            (minus `min-space`) instead of keeping its natural width
#let spacing = (
  disabled: none,
  standard: (min-space: 0.3em, spacer: none, stretch: false),
  word: (min-space: 0.3em, spacer: [-], stretch: true),
)

/// How far a chord's top sticks out past its own box:
/// - hovering: the box has zero width, so the whole top
/// - stacked: the box is as wide as chord or text, so 0 or less
///   (negative when the text is wider)
///
/// - args (arguments): The chord's arguments (chord, optional text)
/// -> length
#let chord_overhang(args, options: none, transpose_amount: 0, debug: false) = {
  let opts = args.named().at("options_override", default: none)
  if opts == none { opts = options }

  let chord = transpose_chord(amount: transpose_amount, args.pos().first())
  let text = args.pos().at(1, default: none)

  let top = measure(chord_top(opts: opts, debug: debug, chord)).width
  if text == none { top } else { calc.min(0pt, top - measure(text).width) }
}

/// Padding before a chord so it doesn't overlap the previous one
///
/// - leading_content (content): Content since the previous chord
/// - needed (length): Distance the previous chord needs
/// - word (bool): Whether the chord sits inside a word
/// - spacing (dictionary): Spacing settings (min-space, spacer, stretch)
/// -> content, none
#let chord_padding(leading_content, needed: 0pt, word: false, spacing: none) = {
  // We have to surrond #leading_content with #box()
  // so that measure() doesn't trim leading and trailing spaces
  let width_with_space = measure([#box()#leading_content#box()]).width
  if width_with_space >= needed { return none }

  // Measured without the trailing space
  // (since we're using weak space for padding)
  let width_without_space = measure([#box()#leading_content]).width

  let space_width = width_with_space - width_without_space
  let padding = calc.max(needed - width_without_space, space_width)

  if word and spacing.spacer != none {
    let min_space = spacing.min-space.to-absolute()
    let spacer_width = measure(spacing.spacer).width
    let width = calc.max(padding, spacer_width + min_space)

    // Stretched horizontally to fill the padding,
    // leaving `min-space` around it (half on each side)
    let spacer = if spacing.stretch and spacer_width > 0pt {
      scale(
        x: (width - min_space) / spacer_width * 100%,
        reflow: true,
        spacing.spacer,
      )
    } else {
      spacing.spacer
    }

    box(width: width, align(center + horizon, spacer))
  } else {
    h(padding, weak: true)
  }
}
