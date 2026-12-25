#import "paging.typ": autobreak
#import "section.typ": reset_section_counters
#import "chord.typ": render_chord, render_line_end
#import "transpose.typ": transpose_offset

#let style-state = state("style-state", (
  song: (title: "", author: "", url: ""),
  first-header: true,
) => {
  block(width: 100%, height: 100%, stroke: black)[#song.title - #first-header]
})

/// Create a song
///
/// - title (str):
/// - author (str):
/// - url (str):
/// - capo (int):
/// - transpose (int):
/// - note (content):
/// - spread (bool):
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
    let header = context {
      let songs = query(selector(<song-meta>).before(here()))
      if songs.len() == 0 { return [ Nic ] }

      let current_song = songs.last()

      let first-header = current_song.location().page() == here().page()
      let style-function = style-state.get()

      style-function(song: current_song.value, first-header: first-header)
    }

    set page(
      header: header,
    )

    // === Content ===
    transpose_offset(transpose, doc)

    [#metadata(none)<song-end>]
  })
}
