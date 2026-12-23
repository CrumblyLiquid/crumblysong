# Chords

There are two types of chords:
- Floating chords
- Inline chords

## Floating chords

Floating chords typeset above lyrics
and they're generated using the `c` function
(which is an alias to the `floating_chord` function).

```typ
#c[Am]Hello...
```

Floating chords can be further devided into two
categories based on how the chord attaches to the text
and based on how the chord looks.

Based on how the chord attaches to the text:
- Hovering chord - not attached to any text
- Stacked chord - attached to a specific piece of text
    (passed as the second positional argument)
    - this means the chord won't overlap another another word
      if the chord is long and the word short

```typ
// Hovering chord
#c[Am]Hello

// Stacked chord
#c[Am][Hello]
```

Based on how the chord looks:
- Standard - placed normally above the text
- Alternative - placed directly on top of the text,
                pretty small and don't affect layout

### Marking chords

Floating chords can be divided into two categories:
- Primary
- Secondary

Primary chords are the ones needed to play the song
and are often the only ones provided in songbooks.
When the chords repeat it's usually not necessary
to write them in the subseqent verses, etc.
But sometimes it's easier if every verse
has chords.

Having all chords be the big "standard" ones
would mean a lot of songs would have to span two or more pages.
The middle ground is to mark chords that should be big
as the "primary" ones.
The rest of the chords is automatically set to "secondary".

When creating a songbook you can make
all chords use the "Standard" mode or only make the "Primary" chords
use the "Standard" mode and the rest use "Alternative" mode.
That way the songbook stays relatively short
but still has chords over every song even though
you might have to squint sometimes to read
the "Alternative" ones.

## Inline chords

Inline chords are placed inline into the text
and they're generated using the `i` function
(which is an alias to the `inline_chord` function)
They are essentially only a wrapper around transposition,
however they do accept the same "only chord"/"chord and text"
arguments as floating chords so they can be easily
switched out if necessary.

```typ
#i[Am] Hello, #i[G][World]!
```
