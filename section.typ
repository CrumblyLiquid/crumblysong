#import "./chord.typ": chord_top

#let section(
  ref: none,
  numbering: none,
  doc,
) = {
  // Spacing between the section marker
  // and the section body
  let spacing = 0.75em

  // Ribbon overshoot over the top/bottom each
  // (not divided between the top and bottom)
  let overshoot = 0.25em

  // Additional horizontal shift of the ribbon
  let shift = 0em

  // Ribbon stroke
  let stroke = (
    thickness: 1.5pt,
    paint: navy,
  )

  let body = context {
    // Height of the first standard chord (if there is one)
    let chord_height = {
      let chords = query(selector(<chord>).within(list).after(here()))
      if chords.len() == 0 {
        0em
      } else {
        let first_chord = chords.first()

        let here_y = here().position().y
        let chord_y = first_chord.location().position().y

        if here_y == chord_y {
          measure(first_chord).height
        } else {
          0em
        }
      }
    }

    let line_start = (
      -(spacing / 2) + stroke.thickness / 2,
      chord_height - overshoot,
    )

    // Ribbon line length
    // - take the height
    // - subtract the height of the chord (so the ribbon doesn't include the chords)
    // - add 2 * overshoot - one to compensate for the offset at the top
    //   and one to extend it at the bottom
    let line_length = measure(doc).height - chord_height + 2 * overshoot

    place(line(
      start: line_start,
      length: line_length,
      angle: 90deg,
      stroke: stroke,
    ))
    block(
      stroke: none,
      doc,
    )
  }

  list(marker: block(stroke: none)[R:], body-indent: spacing, body)
}
