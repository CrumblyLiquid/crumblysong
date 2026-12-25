#import "start_type.typ" as type

/// Inserts a page break after the content
///
/// - align (bool): Ensure the content starts on an even/odd page
/// - start_type (str): Pick "even"/"odd" starting pages for the content
/// - doc (content): The content that should be wrapped/paged
/// -> content
#let autobreak(align: false, start_type: type.even, doc) = {
  // Ensure the content starts on an even/odd page
  if align {
    pagebreak(weak: true, to: start_type)
  }

  doc

  pagebreak(weak: true)
}
