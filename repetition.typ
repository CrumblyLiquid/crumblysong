/// Repetition
///
/// Inserts repetition start and end signs
///
/// - repeat (int): How many times to repeat
/// - doc (content): What to repeat
/// -> content
#let rep(
  ..args,
) = {
  let pos = args.pos()

  let (repeat, content) = if pos.len() == 1 {
    (2, pos.first())
  } else if pos.len() == 2 {
    (pos.first(), pos.at(1))
  } else {
    panic(
      "Expected one or two positional arguments (rep[content] or rep(count)[content])",
    )
  }

  let repeat_sign = text.with(fill: gray.darken(80%), size: 1.2em)
  repeat_sign[𝄆]
  [ ]
  content
  [ ]
  repeat_sign[𝄇]
  if repeat != 2 {
    [ #repeat\x]
  }
}
