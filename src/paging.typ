#import "paging/start_type.typ" as type

/// Automatically inserts a pagebreak at the end of the content
///
/// If `enable` is true, it will also ensure that the song
/// starts at an even/odd page so that songs will have most of
/// their content on adjecent pages in a binding
///
/// - align (bool): Ensure the content starts on an even/odd page
/// - start_type (str): Pick "even"/"odd" starting pages for the content
/// - doc (content): The content that should be wrapped/paged
/// -> content
#let autobreak(align: bool, start_type: type.even, doc) = {
  if align {
    pagebreak(weak: true, to: start_type)
  }

  doc

  pagebreak()
}
