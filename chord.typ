/// Chord typesetting stuff

#import "transpose.typ": transpose_automatic

/// Create colored boxes around
/// chords and some lyrics
/// for debugging
/// -> state
#let debug_boxes = state("debug_boxes", false)

/// Hide chords
/// -> state
#let hide_chords = state("hide_chords", false)

/// Hide alternative chords
/// -> state
#let hide_alt_chords = state("hide_alt_chords", false)

#let default_style(chord) = text(weight: "bold", chord)

/// Apply special styling to a chord
///
/// Namely replace the `#` and `b`
/// with the correct symbols
///
/// (Note: this sometimes messes with the
///  measured width of the chord and
///  I'm not sure there's a way to avoid that)
///
/// - chord (content): Chord to be shown
/// -> content
#let styled_chord(chord, style, mark, inline) = {
  show "#": text(size: 1em, "♯")
  show "b": text(size: 1em, "♭")
  if inline [
    #style[
      #chord
    ]<chord-inline>
  ] else {
    if mark [
      #style[
        #chord
      ]<chord>
    ] else [
      #style[
        #chord
      ]<chord-alt>
    ]
  }
}

// TODO: `chord_height` is perhaps a bad name
/// Note: Requires context
#let chord_height(chord, text, spacing, style) = {
  if text == none {
    text = [~]
  }
  measure(chord).height + measure(text).height + spacing
}

/// Insert a chord above some specific lyrics
///
/// - chord (content): Chord content
/// - text (content): Lyrics content
/// - spacing (length): Additional spacing between `chord` and `text`
/// - alternative (bool):
/// - inline (bool):
/// - style (function): Chord styling function
/// -> content
#let stacked_chord(
  chord,
  text,
  spacing,
  alternative,
  inline,
  style,
) = context {
  box(
    stroke: if debug_boxes.get() { gray.transparentize(40%) } else { none },
    {
      if alternative {
        let chord = styled_chord(chord, style, false, inline)
        let text_width = measure(text).width
        let chord_width = measure(chord).width

        stack(
          dir: ttb,
          place(bottom + start, move(
            dy: -spacing,
            box(
              stroke: if debug_boxes.get() { green.transparentize(40%) } else {
                none
              },
              chord,
            ),
          )),
          box(width: calc.max(text_width, chord_width), text),
        )
      } else {
        stack(
          dir: ttb,
          spacing: spacing + 0.013em,
          box(
            stroke: if debug_boxes.get() { green.transparentize(40%) } else {
              none
            },
            styled_chord(chord, style, true, inline),
          ),
          text,
        )
      }
    },
  )
}

/// Insert a simple chord that will float above the text
/// (without association to a specific part of the lyrics)
///
/// - chord_text (content): Chord content
/// - spacing (length): Additional spacing between `chord` and the text below it
/// - alternative (bool): Float above other content without affecting layout (and line height)
/// - inline (bool):
/// - style (function): Chord styling function
/// -> content
#let simple_chord(
  chord_text,
  spacing,
  alternative,
  inline,
  style,
) = context {
  if alternative {
    box(
      stroke: if debug_boxes.get() { red.transparentize(40%) } else { none },
      place(bottom + start, move(
        dy: -(measure([~]).height + spacing),
        box(
          stroke: if debug_boxes.get() { red.transparentize(40%) } else {
            none
          },
          styled_chord(
            chord_text,
            style,
            false,
            inline,
          ),
        ),
      )),
    )
  } else {
    box(
      stroke: if debug_boxes.get() { red.transparentize(40%) } else { none },
      place(
        start,
        box(
          stroke: if debug_boxes.get() { blue.transparentize(40%) } else {
            none
          },
          styled_chord(chord_text, style, true, inline),
        ),
      ),
      height: chord_height(chord_text, [~], spacing, style),
    )
  }
}

/// Create a space between text to prevent
/// neighboring chords from overlapping
///
/// - height (length): Height of the chord
/// - spacer (content): Conter to put into the inserted space
/// -> content
#let adjust_chord_spacing(height, spacer) = context {
  let previous_chords = query(selector(<chord>).before(here()))

  // No chords -> no spacing needed
  if previous_chords.len() == 0 {
    return
  }

  let last_chord = previous_chords.last()
  // last_chord

  // Don't insert spacing if the chords
  // are on different lines or pages
  let here_pos = here().position()
  let last_pos = last_chord.location().position()
  // - height.to-absolute() is an adjustment for
  // as here_pos is at the bottom of the line
  // but the last_pos has the y coordinate of the chord
  // (so last_pos.y is a smaller value)
  if (
    (here_pos.page, here_pos.y - height.to-absolute())
      != (last_pos.page, last_pos.y)
  ) {
    return
  }

  // repr(here_pos.y - height.to-absolute())
  // repr(last_pos.y)

  let additional_padding = measure([~]).width

  let chord_end_x = last_pos.x + measure(last_chord).width
  let missing_space = chord_end_x - here_pos.x

  if missing_space + additional_padding <= 0pt {
    return
  }

  let actual_spacer = if (
    spacer != none and measure(spacer).width < missing_space
  ) {
    spacer
  } else {
    [~]
  }

  // I'm not really sure why this would be needed...
  box(
    stroke: if debug_boxes.get() { fuchsia.transparentize(40%) } else { none },
    width: missing_space + additional_padding,
    align(center + horizon, actual_spacer),
  )
}

/// Create a chord
///
/// - hidden (bool): Hide the chord
/// - alternative (bool): Float above other content without affecting layout (and line height)
/// - inline (bool): Place chords inline with the text
/// - auto_spacing (bool): Leave space for previous chords
/// - spacing (length):
/// - spacer (content): The content between words if spacing is needed
/// - content (content):
/// -> content
#let chord(
  hidden: false,
  alternative: false,
  inline: false,
  auto_spacing: false,
  spacing: 0.3em,
  spacer: none,
  style: default_style,
  ..content,
) = context {
  let chord = content.pos().first()
  let text = content.pos().at(1, default: none)

  if (
    hidden or hide_chords.get() or (alternative and hide_alt_chords.get())
  ) {
    return text
  }

  let transposed_chord = transpose_automatic(chord)

  if inline {
    transposed_chord
    text
  } else {
    if auto_spacing == true {
      let chord_height = chord_height(transposed_chord, text, spacing, style)
      // TODO: Using style in `chord_height` breaks the spacing function
      // repr(measure(transposed_chord).height)
      // repr(measure(style(transposed_chord)).height)
      adjust_chord_spacing(chord_height, spacer)
    }

    if text == none {
      simple_chord(transposed_chord, spacing, alternative, inline, style)
    } else {
      stacked_chord(transposed_chord, text, spacing, alternative, inline, style)
    }
  }
}

// TODO: Examples

/// Regular chord
#let c = chord
/// Chord that does automatic spacing
#let s = chord.with(auto_spacing: true)
/// Chord which inserts a dash as a spacer
/// into the automatic spacing it creates
#let w = chord.with(spacer: [-], auto_spacing: true)
/// Chord that is placed inline
/// with the text
/// (useful for solo chords, etc.)
#let i = chord.with(inline: true, auto_spacing: false)

#let alt_style(chord) = text(size: 0.4em, chord)
#let alt_spacing = 0.1em

#let ca = c.with(alternative: true, spacing: alt_spacing, style: alt_style)
#let sa = s.with(alternative: true, spacing: alt_spacing, style: alt_style)
#let wa = w.with(alternative: true, spacing: alt_spacing, style: alt_style)
#let ia = i.with(alternative: true, spacing: alt_spacing, style: alt_style)

// TODO: Consistent version for optional chords (usually in parentheses)

