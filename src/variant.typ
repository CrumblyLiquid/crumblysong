/// The variant being compiled
#let variant = sys.inputs.at("variant", default: "desktop")

/// Dictionary lookup by the variant name (none if the variant isn't listed)
///
/// ```typst
/// for_variant(0.9em)                          // every variant
/// for_variant((desktop: 0.9em, mobile: 1em))  // per variant
/// ```
///
/// - value (any):
/// -> any
#let for_variant(value) = {
  if type(value) == dictionary {
    value.at(variant, default: none)
  } else {
    value
  }
}
