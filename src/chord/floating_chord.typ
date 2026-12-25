#import "options.typ": (
  chord_category, chord_setting, chords_enabled, get_options, options as opts_t,
)
#import "spacing.typ": (
  between as between_t, chord_overhang, chord_padding, spacing as spacing_t,
)
#import "render.typ": debug_boxes, hovering_chord, stacked_chord
#import "../transpose.typ": transpose_chord, transpose_state

/// Renders an invisible box as wide as the last chord's
/// overhang so the line's width includes the chord
///
/// - node (content): Marker created by `line_end_mark`
/// -> content
#let render_line_end(node) = context {
  let chords_enabled = chords_enabled.get().last()
  if not chords_enabled {
    return
  }

  let default_options = get_options(
    chords_enabled: chords_enabled,
    current_category: chord_category.get().stack.last(),
    current_setting: chord_setting.get(),
  )
  if not default_options.enabled {
    return
  }

  let overhang = chord_overhang(
    node.value.previous_args,
    options: default_options.options,
    transpose_amount: transpose_state.get().last(),
    debug: debug_boxes.get(),
  )
  if overhang <= 0pt {
    return
  }

  // Without a trailing space (it collapses at the line end)
  let text_width = measure([#box()#node.value.leading_content]).width
  if overhang > text_width {
    box(width: overhang - text_width)
  }
}

///
///
/// - options_override ():
/// - spacing_override ():
/// - spacing_info ():
/// - content ():
/// ->
#let floating_chord_inner(
  options_override: none,
  spacing_override: none,
  spacing_info: none,
  ..content,
) = context {
  let chord = content.pos().first()
  let text = content.pos().at(1, default: none)

  let chords_enabled = chords_enabled.get().last()
  if not chords_enabled {
    return text
  }

  // No chord given -> just print the text
  if chord == none {
    return text
  }

  let current_setting = chord_setting.get()
  let current_category = chord_category.get().stack.last()

  let default_options = get_options(
    chords_enabled: chords_enabled,
    current_category: current_category,
    current_setting: current_setting,
  )

  // Disabled locally (due to chord_setting)
  if not default_options.enabled {
    return text
  }

  let options = if options_override != none {
    options_override
  } else {
    default_options.options
  }

  let spacing = if spacing_override != none {
    spacing_override
  } else {
    spacing_t.word
  }

  let debug = debug_boxes.get()

  let transpose_amount = transpose_state.get().last()
  let chord = transpose_chord(amount: transpose_amount, chord)

  let rendered_chord = if text == none {
    // Not attached to any text
    hovering_chord(opts: options, debug: debug, chord)
  } else {
    // Attached to some text
    stacked_chord(opts: options, debug: debug, chord, text)
  }

  // No spacing or no info for spacing to be inserted
  if (
    spacing == spacing_t.disabled
      or spacing_info == none
      or spacing_info.previous_args == none
  ) {
    return rendered_chord
  }

  let previous_overhang = chord_overhang(
    spacing_info.previous_args,
    options: options,
    transpose_amount: transpose_amount,
    debug: debug,
  )

  chord_padding(
    spacing_info.leading_content,
    needed: previous_overhang + spacing.min-space.to-absolute(),
    word: spacing_info.between_mode == between_t.word,
    spacing: spacing,
  )
  rendered_chord
}

/// Renders a chord node (metadata carrying the chord's arguments)
///
/// - node (content): Chord node created by `floating_chord`
///                   with added spacing_info from `traverse_content`
/// -> content
#let render_chord(node) = {
  floating_chord_inner(
    spacing_info: node.value.spacing_info,
    ..node.value.args,
  )
  // Word join symbol so that a line can't break
  // between the chord and the text after it
  sym.wj
}

/// Marks the chord with a label so it can be located
/// while walking the content tree
///
/// - args (): `chord_inner` arguments
/// -> content
#let floating_chord(..args) = [#metadata((
  args: args,
  spacing_info: none,
))<chord-mark>]

/// Check if `it` is labelled as a chord
///
/// - it ():
/// -> bool
#let is_floating_chord(it) = it.at("label", default: none) == <chord-mark>

#let c = floating_chord
