/// Marks a snippet from a section to be used for references
///
/// - body (content): Content of the snippet
/// -> content
#let snip(body) = {
  [#metadata(body)<snip>]
  body
}

/// Returns snippet for the section specified by `ref`
///
/// - ref (label): Reference to another section
/// -> content
#let get_snippet(ref: none) = {
  if ref == none {
    return none
  }

  let start = locate(ref)
  let end = query(selector(<section-end>).after(start)).first().location()

  let snips = query(selector(<snip>).after(start).before(end))

  if snips.len() == 0 {
    return none
  }

  snips.first().value
}

