#import "variant.typ": variant

/// Page number in a navy box at the bottom of the page
///
/// - numbering (str, function): How to display the page number
/// - fill (color): Box color
/// - text_fill (color): Number color
/// -> content
#let page_number(numbering: "1.", fill: navy, text_fill: white) = align(
  center + bottom,
  block(fill: fill, inset: (x: 1em, y: 0.5em), {
    set text(fill: text_fill)
    context counter(page).display(numbering)
  }),
)

/// Page and text settings of each variant
#let default_variants = (
  desktop: (
    paper: "a4",
    margin: (x: 1cm, y: 0.75cm),
    continuation_space: 0.5cm,
    font_size: 11pt,
    line_spacing: 0.65em,
  ),
  mobile: (
    width: 9cm,
    height: 16cm,
    margin: (x: 0.4cm, y: 0.5cm),
    continuation_space: 0.25cm,
    font_size: 11pt,
    line_spacing: 0.5em,
  ),
)

/// `margin` with `extra` added to its top
///
/// - margin (length, dictionary): Page margins
/// - extra (length):
/// -> length, dictionary
#let add_to_top(margin, extra) = {
  if type(margin) != dictionary {
    return (top: margin + extra, rest: margin)
  }

  let top = margin.at("top", default: margin.at(
    "y",
    default: margin.at("rest", default: none),
  ))
  if top == none {
    panic("The margin needs a top, y or rest to add continuation_space to")
  }

  margin + (top: top + extra)
}

/// Songbook page setup shared by all songs
///
/// The variant is picked with `--input variant=...` (default: desktop)
///
/// - variants (dictionary): Settings of each variant (see `default_variants`)
/// - paper (str, auto): Paper size (auto = from the variant)
/// - margin (dictionary, length, auto): Page margins (auto = from the variant)
/// - numbering (str, function, none): Page numbering (none = no numbers)
/// - footer (content, none): Page footer (by default the page number)
/// - doc (content): The songbook
/// -> content
#let songbook(
  variants: default_variants,
  paper: auto,
  margin: auto,
  numbering: "1.",
  footer: auto,
  doc,
) = {
  if variant not in variants {
    panic(
      "Unknown variant "
        + repr(variant)
        + ", expected one of "
        + repr(variants.keys()),
    )
  }

  let settings = variants.at(variant)

  let page_size = if paper != auto {
    (paper: paper)
  } else if "paper" in settings {
    (paper: settings.paper)
  } else {
    (width: settings.width, height: settings.height)
  }

  let footer = if footer == auto and numbering != none {
    page_number(numbering: numbering)
  } else if footer == auto {
    none
  } else {
    footer
  }

  let margin = if margin == auto { settings.margin } else { margin }

  // Extra space at the top of a song's later pages
  let continuation_space = settings.at("continuation_space", default: 0pt)
  if continuation_space != 0pt {
    margin = add_to_top(margin, continuation_space)
  }
  show <song-meta>: it => {
    v(-continuation_space)
    it
  }

  set page(
    ..page_size,
    margin: margin,
    numbering: numbering,
    footer: footer,
    footer-descent: 0%,
  )
  set text(size: settings.font_size)
  set par(leading: settings.line_spacing)

  doc
}
