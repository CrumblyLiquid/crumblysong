#import "./paging.typ": autobreak
#import "./section.typ": reset_counters

#let style-state = state("style-state", (
  song: dictionary,
  first-header: bool,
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

  reset_counters()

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
    doc

    [#metadata(none)<song-end>]
  })
}

#let xsong(num, w, s) = song(
  title: "Pisnicka " + str(num),
  author: "Crumbly and his band",
  block(stroke: blue, breakable: true)[
    == Pisnicka #num

    #v(w / 2)

    Mid

    #v(w / 2)

    Konec #num
  ],
)
