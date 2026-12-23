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
  primary_and_secondary: "primar_and_secondary",
)

#let chord_setting = state("chord_setting", settings.primary_and_secondary)

#let category = (
  primary: "primary",
  secondary: "secondary",
)

/// Chord mark
///
/// -> state
#let chord_category = state("chord_category", (category.secondary,))

#let chord_category_scope(category: none, doc) = {
  chord_category.update(stack => stack + (category,))
  doc
  chord_category.update(stack => stack.slice(0, -1))
}

#let primary(doc) = {
  chord_category_scope(category: category.primary, doc)
}

#let secondary(doc) = {
  chord_category_scope(category: category.secondary, doc)
}

#let between = (
  nothing: "none",
  space: "space",
  word: "word",
)

#let spacing = (
  disabled: none,
  standard: (min-space: 0.3em, spacer: none),
  word: (min-space: 0.3em, spacer: [-]),
)

#let options = (
  standard: (spacing: 0.5em, scale: 100%, alt: false),
  alternative: (spacing: 0.25em, scale: 50%, alt: true),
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
}

