/// Enable/disable chords (should chords be shown at all?)
///
/// -> state
#let chords_enabled = state("chords_enable", (true,))

#let chords_enabled_scope(enabled: none, doc) = {
  chords_enabled.update(stack => stack + (enabled,))
  doc
  chords_enabled.update(stack => stack.slice(0, -1))
}

#let settings = (
  disabled: "disabled",
  all: "all",
  primary_only: "primary_only",
  primary_and_secondary: "primary_and_secondary",
)

#let chord_setting = state("chord_setting", settings.at(sys.inputs.at(
  "chords",
  default: "primary_and_secondary",
)))

#let category = (
  primary: "primary",
  secondary: "secondary",
)

/// Chord mark
///
/// -> state
#let chord_category = state("chord_category", (
  stack: (category.secondary,),
  seen: (:),
))

#let chord_category_scope(category_input: none, section_kind: none, doc) = {
  chord_category.update(curr_state => {
    let seen_of_kind = if section_kind != none {
      curr_state.seen.at(section_kind, default: 0)
    } else {
      0
    }

    let selected_category = if type(category_input) == function {
      category_input(seen_of_kind, curr_state.stack.last())
    } else {
      category_input
    }

    (
      stack: curr_state.stack + (selected_category,),
      seen: if section_kind == none { curr_state.seen } else {
        curr_state.seen + ((section_kind): seen_of_kind + 1)
      },
    )
  })

  doc

  chord_category.update(curr_state => (
    curr_state + (stack: curr_state.stack.slice(0, -1))
  ))
}

#let reset_chord_category() = chord_category.update(s => s + (seen: (:)))

#let primary(doc) = {
  chord_category_scope(category_input: category.primary, doc)
}

#let secondary(doc) = {
  chord_category_scope(category_input: category.secondary, doc)
}

// - spacing: Gap between the chord and the lyrics
// - scale: Chord size relative to the text
// - alt: Whether the chord is placed over the text
//        or should take affect the height
// - style: Function applied to the chord name
#let options = (
  standard: (
    spacing: 0.3em,
    scale: 100%,
    alt: false,
    style: text.with(weight: "bold"),
  ),
  alternative: (
    spacing: 0.15em,
    scale: 50%,
    alt: true,
    style: none,
  ),
)

#let get_options(
  chords_enabled: none,
  current_setting: none,
  current_category: none,
) = {
  if not chords_enabled or current_setting == settings.disabled {
    return (
      enabled: false,
    )
  }

  if current_setting == settings.all {
    return (
      enabled: true,
      options: options.standard,
    )
  }

  if current_setting == settings.primary_only {
    if current_category == category.primary {
      return (
        enabled: true,
        options: options.standard,
      )
    } else {
      return (
        enabled: false,
      )
    }
  }

  if current_setting == settings.primary_and_secondary {
    if current_category == category.primary {
      return (
        enabled: true,
        options: options.standard,
      )
    } else {
      return (
        enabled: true,
        options: options.alternative,
      )
    }
  }

  panic("Invalid chord setting: " + repr(current_setting))
}

