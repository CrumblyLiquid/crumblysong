/// Returns correctly formatted section index
/// or none if nothing should be displayed
///
/// - ref (label): Reference to another section
/// - section_counter (counter): Section type counter
/// - numbering (function): Numbering function
/// -> content
#let section_index(ref: none, section_counter: none, numbering: none) = {
  if section_counter == none or numbering == none {
    return none
  }

  let counter_value = if ref != none {
    section_counter.at(ref).first() + 1
  } else {
    section_counter.at(here()).first() + 1
  }

  std.numbering(numbering, counter_value)
}

/// Number of sections of this type in the current song
///
/// - section_counter (counter): Section type counter
/// -> int
#let section_count(section_counter) = {
  let song_end = query(selector(<song-end>).after(here()))
  let value = if song_end.len() > 0 {
    section_counter.at(song_end.first().location())
  } else {
    // Fallback for when there's no song_end (outside of a song environment)
    section_counter.final()
  }

  value.first()
}

/// Assembles section marker
///
/// - ref (label): Reference to another section
/// - section_counter (counter): Section type counter
/// - marker (dictionary): Marker settings
/// -> content
#let section_marker(ref: none, section_counter: none, marker: none) = {
  let index = if (
    section_counter != none
      and marker.at("autohide", default: false)
      and section_count(section_counter) == 1
  ) {
    none
  } else {
    section_index(
      ref: ref,
      section_counter: section_counter,
      numbering: marker.at("numbering", default: none),
    )
  }

  show: marker.at("style", default: body => { body })

  marker.at("prefix", default: none)
  index
  marker.at("suffix", default: none)
}
