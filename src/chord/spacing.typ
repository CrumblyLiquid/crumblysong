#let chord_info_default = (
  gap: none,
  between: between_t.nothing,
)

#let chord_info = state("chord-info", chord_info_default)

#let reset_chord_info() = {
  chord_info.update(chord_info_default)
}
