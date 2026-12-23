#import "options.typ": (
  chord_category, chord_setting, chords_enabled, get_options, options as opts_t,
  spacing as spacing_t,
)
#import "render.typ": debug_boxes, hovering_chord, stacked_chord
#import "../transpose.typ": transpose_chord, transpose_state

///
///
/// - opts (): Override
/// - spacing ():
/// - content ():
/// ->
#let floating_chord_inner(
  options_override: none,
  spacing_override: none,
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
  let current_category = chord_category.get().last()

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

  // TODO: Automatic spacing
  if spacing != spacing_t.disabled {}

  let transpose_amount = transpose_state.get().last()
  let chord = transpose_chord(amount: transpose_amount, chord)

  if text == none {
    // Not attached to any text
    hovering_chord(opts: options, debug: debug, chord)
  } else {
    // Attached to some text
    stacked_chord(opts: options, debug: debug, chord, text)
  }
}

/// Marks the chord with a label so it can be located
/// while walking the content tree
///
/// - args (): `chord_inner` arguments
/// -> content
#let floating_chord(..args) = [#floating_chord_inner(..args)<chord-mark>]

/// Check if `it` is labelled as a chord
///
/// - it ():
/// -> bool
#let is_floating_chord(it) = it.at("label", default: none) == <chord-mark>

#let c = floating_chord
