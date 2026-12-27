# Limits

There is no limit for the length of a URI or of its parts. This page gives the reason for each number that stands in the code. None of
them can be changed by a program.

## parts-of-a-uri
- Value: 7
- Why: the parts of RFC 3986 from the scheme to the fragment.
- At the limit: there are no others.

## groups-of-an-address
- Value: 8
- Why: an address of IPv6 has 128 bits, written in groups of 16. `::` stands for at least one group.
- At the limit: one more is `Malformed`, at that group or at the end of the address.

## digits-of-a-group
- Value: 4
- Why: 16 bits are at most four hexadecimal digits.
- At the limit: the fifth digit is `Malformed`.

## largest-number-of-ipv4
- Value: 255
- Why: each of the four numbers stands for one byte.
- At the limit: a larger number is `Malformed`, at the digit that makes it too large.

## bytes-of-a-character
- Value: 4
- Why: a URI holds a character outside ASCII as UTF-8, RFC 3629, with an escape for each byte. UTF-8 has at most four for one.
- At the limit: escapes that are no character are `InvalidText`.

## characters-of-ascii
- Value: 128
- Why: a byte below this is a character by itself in UTF-8.
- At the limit: the byte is read together with the next ones.

## longest-address
- Value: 64
- Why: the longest address of IPv6 has 45 characters, as in `1111:2222:3333:4444:5555:6666:255.255.255.255`. If there are more, the
  first mistake is among the first 46. So `URI.Strings` looks at 64 of them at most.
- At the limit: a longer text in the brackets is `Malformed` at its first mistake. An address of a later version, which begins with `v`,
  has no limit.

## blocks
- Value: 256
- Why: `URI.Strings` and `URI.Percent` put a text together in blocks of this many characters. Fewer would cost more time, and more would
  cost a short text more.
- At the limit: the block goes into the text, and the next one begins.
