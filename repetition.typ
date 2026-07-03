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
  let (repeat, content) = if args.len() == 1 {
    (2, args.pos().first())
  } else {
    (args.pos().first(), args.pos().at(1))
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
