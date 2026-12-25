#import "start_type.typ" as type

/// Starts the content on a new page
///
/// The page break goes before the content (not after it), so there's no
/// blank page after the last song. It's weak, so it does nothing at the
/// start of the document or right after another page break.
///
/// If `align` is true, it also ensures that the content
/// starts on an even/odd page so that songs will have most of
/// their content on adjacent pages in a binding
///
/// - align (bool): Ensure the content starts on an even/odd page
/// - start_type (str): Pick "even"/"odd" starting pages for the content
/// - doc (content): The content that should be wrapped/paged
/// -> content
#let autobreak(align: false, start_type: type.even, doc) = {
  if align {
    pagebreak(weak: true, to: start_type)
  } else {
    pagebreak(weak: true)
  }

  doc
}
