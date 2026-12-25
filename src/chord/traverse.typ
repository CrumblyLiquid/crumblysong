#import "floating_chord.typ": is_floating_chord
#import "spacing.typ": between

// Element functions of nodes that take up no space
#let state_update = state("probe").update(none).func()
#let counter_update = counter("probe").update(0).func()
#let invisible_elements = (metadata, state_update, counter_update)

/// Whether `node` takes up space
///
/// - node (content):
/// -> bool
#let is_visible(node) = node.func() not in invisible_elements

// Element function of content with set rules applied
#let styled_element = text(red)[x].func()

// Elements with a `body`
#let wrapper_elements = (
  strong,
  emph,
  underline,
  overline,
  strike,
  highlight,
  smallcaps,
)

#let space_element = [ ].func()

// === Previous chord ===
//
// `previous_chord` describes the last chord on the current line.
// It's none if no chord has appeared on the line yet
//
// (
//   args: arguments,             The chord's arguments (from `floating_chord`)
//   following_nodes: array,      Nodes after it so far
//   wrapper_starts: array,       Stack of indices into `following_nodes`
//                                (see `open_wrapper` and `close_wrapper`)
// )

/// A `previous_chord` for a chord that was just traversed
///
/// - args (arguments): The chord's arguments
/// -> dictionary
#let new_previous_chord(args) = (
  args: args,
  following_nodes: (),
  wrapper_starts: (),
)

/// Whether `node` wraps a single child that can be rebuilt
/// (`styled` or one of `wrapper_elements`)
///
/// - node (content): Any node
/// -> bool
#let is_wrapper(node) = (
  node.func() == styled_element or node.func() in wrapper_elements
)

/// The single child of a wrapper node
///
/// - node (content): Node for which `is_wrapper` is true
/// -> content
#let wrapped_child(node) = {
  if node.func() == styled_element {
    node.child
  } else {
    node.body
  }
}

/// `node` rebuilt around a new child (same styles and fields)
///
/// - node (content): Node for which `is_wrapper` is true
/// - child (content): The new child
/// -> content
#let rewrap(node, child) = {
  if node.func() == styled_element {
    return styled_element(child, node.styles)
  }

  let fields = node.fields()

  // We don't want to pass those into the function
  // as they're not its arguments
  let _ = fields.remove("body")
  let _ = fields.remove("label", default: none)

  node.func()(..fields, child)
}

/// Apply the label of `original_node` to the `rebuilt_node`
/// as rebuilding a node drops the label
///
/// - original_node (content): The node before rebuilding
/// - rebuilt_node (content): The rebuilt node
/// -> content
#let keep_label(original_node, rebuilt_node) = {
  let original_label = original_node.at("label", default: none)
  if original_label == none {
    rebuilt_node
  } else {
    [#rebuilt_node#original_label]
  }
}

/// Remembers where the nodes of a wrapper that's being entered start
/// (pushed onto `wrapper_starts`)
///
/// - previous_chord (dictionary, none): As it is before traversing
///   the wrapper's child
/// -> dictionary, none
#let open_wrapper(previous_chord) = {
  if previous_chord != none {
    previous_chord.wrapper_starts.push(previous_chord.following_nodes.len())
  }

  previous_chord
}

/// Replaces the nodes collected inside the wrapper
/// with one node in the wrapper's style
/// so a later chord measures them correctly
///
/// - wrapper (content): The wrapper whose child was just traversed
/// - previous_chord (dictionary, none): As it is after traversing
///   the wrapper's child
/// -> dictionary, none
#let close_wrapper(wrapper, previous_chord) = {
  if previous_chord == none {
    return none
  }

  // An empty stack means a chord inside the wrapper started a new
  // `previous_chord`, so everything collected since is inside
  let wrapper_start_index = if previous_chord.wrapper_starts.len() > 0 {
    previous_chord.wrapper_starts.pop()
  } else {
    0
  }

  let nodes_inside_wrapper = previous_chord.following_nodes.slice(
    wrapper_start_index,
  )
  if nodes_inside_wrapper.len() > 0 {
    let wrapped_node = rewrap(wrapper, nodes_inside_wrapper.join())

    previous_chord.following_nodes = (
      previous_chord.following_nodes.slice(0, wrapper_start_index)
        + (wrapped_node,)
    )
  }

  previous_chord
}

/// Children of `node` in the tree
///
/// - node (content): Any node
/// -> array
#let get_children(node) = {
  if node.has("children") {
    node.children
  } else if is_wrapper(node) {
    (wrapped_child(node),)
  } else {
    ()
  }
}

/// Visible leaf at the `side` edge of the subtree rooted at `node`
///
/// - node (content, none):
/// - side (alignment): `left` or `right`
/// -> content, none
#let edge_leaf(node, side: left) = {
  if node == none or not is_visible(node) {
    return none
  }

  let children = get_children(node)
  if children.len() == 0 {
    return node
  }

  let children_in_search_order = if side == right {
    children.rev()
  } else {
    children
  }

  for child in children_in_search_order {
    let leaf = edge_leaf(child, side: side)

    if leaf != none {
      return leaf
    }
  }

  none
}

#let letter_at_start = regex("^\\p{L}")
#let letter_at_end = regex("\\p{L}$")

/// Whether the text of `node` has a letter at its `side` edge
///
/// - node (content, none):
/// - side (alignment): `left` (starts with) or `right` (ends with)
/// -> bool
#let has_edge_letter(node, side: left) = {
  let leaf = edge_leaf(node, side: side)
  let letter_pattern = if side == right {
    letter_at_end
  } else {
    letter_at_start
  }

  (
    leaf != none
      and leaf.func() == text
      and leaf.text.match(letter_pattern) != none
  )
}

/// Nearest visible siblings of the child at `index` inside `children`
/// (takes the parent's neighbours into account).
///
/// - children (array): Children of the parent node
/// - index (int): Index of the child of interest
/// - outer_neighbours (dictionary): The parent's `neighbours`
/// -> dictionary: `(predecessor: ..., successor: ...)`
#let visible_neighbours(children, index, outer_neighbours) = {
  let predecessor = children.slice(0, index).rev().find(is_visible)
  let successor = children.slice(index + 1).find(is_visible)

  (
    predecessor: if predecessor == none {
      outer_neighbours.predecessor
    } else {
      predecessor
    },
    successor: if successor == none {
      outer_neighbours.successor
    } else {
      successor
    },
  )
}

// No neighbours known (e.g. at the root of the traversal)
#let no_neighbours = (predecessor: none, successor: none)

/// What the chord needs to know to clear the previous chord on its line
///
/// - previous_chord (dictionary, none):
/// - neighbours (dictionary): The chord's nearest visible siblings
///   (see `visible_neighbours`)
/// -> dictionary, none
#let spacing_info(previous_chord, neighbours) = {
  if previous_chord == none {
    return none
  }

  let leading_content = previous_chord.following_nodes.join(default: [])

  let between_mode = if (
    has_edge_letter(neighbours.predecessor, side: right)
      and has_edge_letter(neighbours.successor, side: left)
  ) {
    between.word
  } else {
    between.nothing
  }

  (
    previous_args: previous_chord.args,
    leading_content: leading_content,
    between_mode: between_mode,
  )
}

/// The chord node with its spacing info added (rendered by the show rule)
///
/// - chord_mark (content): Chord node created by `floating_chord`
/// - previous_chord (dictionary, none):
/// - neighbours (dictionary): See `spacing_info`
/// -> content
#let annotate_chord(chord_mark, previous_chord, neighbours) = {
  let annotated_value = (
    chord_mark.value + (spacing_info: spacing_info(previous_chord, neighbours))
  )

  [#metadata(annotated_value)<chord-mark>]
}

/// Marks the end of a line that has a chord,
/// so the chord's overhang past the text after
/// it can be made to take up space
/// (rendered by the show rule for <chord-line-end>)
///
/// - previous_chord (dictionary): The last chord on the line
/// -> content
#let line_end_mark(previous_chord) = [#metadata((
  previous_args: previous_chord.args,
  leading_content: previous_chord.following_nodes.join(default: []),
))<chord-line-end>]

/// Handles `node` without children.
///
/// It either:
///   - annotates a chord (which becomes the new previous chord)
///   - forgets the previous chord at a source line break
///   - adds anything else to the previous chord's following nodes
///
/// - node (content): Node without children
/// - previous_chord (dictionary, none):
/// - neighbours (dictionary):
/// -> (content, dictionary | none)
#let traverse_leaf(node, previous_chord, neighbours) = {
  if is_floating_chord(node) {
    let annotated = annotate_chord(node, previous_chord, neighbours)
    return (annotated, new_previous_chord(node.value.args))
  }

  if node.func() in (linebreak, parbreak) {
    if previous_chord == none {
      return (node, none)
    }

    return ([#line_end_mark(previous_chord)#node], none)
  }

  if previous_chord != none {
    previous_chord.following_nodes.push(node)
  }

  (node, previous_chord)
}

/// Traverses a wrapper node
///
/// It traverses its child and groups the collected nodes
/// so they're measured with the wrapper's style.
///
/// - node (content): Node for which `is_wrapper` is true
/// - previous_chord (dictionary, none):
/// - neighbours (dictionary):
/// - traverse (function): `traverse_content` function
/// -> (content, dictionary | none)
#let traverse_wrapper(node, previous_chord, neighbours, traverse) = {
  let (child, previous_chord_after) = traverse(
    wrapped_child(node),
    open_wrapper(previous_chord),
    neighbours: neighbours,
  )

  (
    keep_label(node, rewrap(node, child)),
    close_wrapper(node, previous_chord_after),
  )
}

/// Traverses the children of a sequence in document order
///
/// - node (content): Node with children
/// - previous_chord (dictionary, none):
/// - neighbours (dictionary):
/// - traverse (function): `traverse_content` function
/// -> (content, dictionary | none)
#let traverse_sequence(node, previous_chord, neighbours, traverse) = {
  let children = node.children
  let traversed_children = ()

  for (index, child) in children.enumerate() {
    let element_function = child.func()

    // Text or space elements
    if element_function == text or element_function == space_element {
      traversed_children.push(child)
      if previous_chord != none {
        previous_chord.following_nodes.push(child)
      }
      continue
    }

    // Chords and inner nodes need their visible neighbours
    let child_neighbours = if (
      is_floating_chord(child) or child.has("children") or is_wrapper(child)
    ) {
      visible_neighbours(children, index, neighbours)
    } else {
      no_neighbours
    }

    let (traversed_child, updated_previous_chord) = traverse(
      child,
      previous_chord,
      neighbours: child_neighbours,
    )
    traversed_children.push(traversed_child)
    previous_chord = updated_previous_chord
  }

  // Reapply the label if necessary
  let labeled_node = keep_label(node, traversed_children.join())

  (labeled_node, previous_chord)
}

/// Annotates every <chord-mark> metadata
/// with what lies between it and
/// the previous chord on the same source line
///
/// - node (content): Root of the subtree to traverse
/// - previous_chord (dictionary, none):
/// - neighbours (dictionary): Nearest visible nodes before and after `node`:
///   `(predecessor: ..., successor: ...)` (see `visible_neighbours`)
/// -> (content, dictionary | none): The annotated subtree and (possibly updated) `previous_chord`
#let traverse_content(node, previous_chord, neighbours: no_neighbours) = {
  if is_wrapper(node) {
    traverse_wrapper(node, previous_chord, neighbours, traverse_content)
  } else if node.has("children") {
    traverse_sequence(node, previous_chord, neighbours, traverse_content)
  } else {
    traverse_leaf(node, previous_chord, neighbours)
  }
}
