#import "paging.typ": autobreak
#import "section.typ": reset_section_counters
#import "chord.typ": render_chord, render_line_end
#import "transpose.typ": transpose_offset
#import "variant.typ": for_variant

/// Default song header
///
/// - song (dictionary): `(title: ..., author: ..., url: ...)`
/// - capo (int): Capo position
/// - transpose (int): Transposition
/// - note (content, none): Shown on the left
/// -> content
#let default_header(song: none, capo: 0, transpose: 0, note: none) = {
  let title = heading(depth: 2, song.title)
  if song.url != none {
    title = link(song.url, title)
  }

  let center_column = align(center, stack(
    spacing: 0.55em,
    text(size: 1.25em, title),
    text(weight: "light", style: "italic", size: 0.75em, song.author),
  ))

  let transpose_amount = if transpose > 0 {
    [+#transpose]
  } else if transpose < 0 {
    [#transpose]
  }

  let label(text, value) = if value == none {
    hide(text)
  } else {
    text
  }

  let right_column = {
    set text(fill: gray.darken(50%))
    grid(
      align: right,
      columns: 2,
      row-gutter: 0.4em,
      column-gutter: 0.25em,
      label([Capo:], if capo != 0 { capo }), if capo != 0 { [#capo] },
      label([Transponováno:], transpose_amount), transpose_amount,
    )
  }

  block(
    width: 100%,
    inset: (x: 1em, top: 0.5em),
    below: 1.75em,
    grid(
      align: (left + horizon, center, right + bottom),
      columns: (1fr, auto, 1fr),
      column-gutter: 1em,
      note, center_column, right_column,
    ),
  )
}

#let header-style = state("header-style", default_header)

/// Create a song
///
/// - title (str):
/// - author (str):
/// - url (str):
/// - capo (int):
/// - transpose (int):
/// - note (content):
/// - spread (bool):
/// - font_size (length, dictionary, none): Text size of the song's body,
///   e.g. `0.9em` or per variant `(desktop: 0.9em, mobile: 1em)`
///   (none = the songbook's)
/// - line_spacing (length, dictionary, none): Line spacing of the song's body,
///   same format as `font_size`
/// - doc (content):
/// ->
#let song(
  title: none,
  author: none,
  url: none,
  capo: 0,
  transpose: 0,
  note: none,
  spread: false,
  font_size: none,
  line_spacing: none,
  doc,
) = {
  let meta = (
    title: title,
    author: author,
    url: url,
  )

  reset_section_counters()
  show <chord-mark>: render_chord
  show <chord-line-end>: render_line_end

  autobreak(align: spread, {
    // === Metadata ===
    [ #metadata(meta) <song-meta> ]

    // === Header ===
    context {
      let current_header_style = header-style.get()

      current_header_style(
        song: meta,
        capo: capo,
        transpose: transpose,
        note: note,
      )
    }

    // === Content ===
    // Only the body, so the header looks the same in every song
    let font_size = for_variant(font_size)
    let line_spacing = for_variant(line_spacing)
    {
      set text(size: font_size) if font_size != none
      set par(leading: line_spacing) if line_spacing != none
      transpose_offset(transpose, doc)
    }

    [#metadata(none)<song-end>]
  })
}
