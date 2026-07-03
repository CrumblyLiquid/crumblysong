#import "./paging.typ": autobreak

#let style-state = state("style-state", (
  song: dictionary,
  first-header: bool,
) => {
  block(width: 100%, height: 100%, stroke: black)[#song.title - #first-header]
})

#let song-metadata = state("song-meta", none)
#let generate-first-header = state("first-header", true)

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

  autobreak(align: spread, {
    // === Metadata ===
    [ #metadata(meta) <song-meta> ]
    song-metadata.update(meta)
    generate-first-header.update(true)

    // === Header ===
    let header = context {
      let current_song = song-metadata.get()
      if current_song == none { return [ Nic ] }

      let first-header = generate-first-header.get()

      let style-function = style-state.get()

      style-function(song: current_song, first-header: first-header)

      generate-first-header.update(false)
    }

    set page(
      header: header,
    )

    // === Content ===
    doc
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
