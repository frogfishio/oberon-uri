# Limits

## uri-components
- Value: 7
- Why: RFC 3986 defines scheme, authority, path, query and fragment; this API exposes the authority's user information, host and port as separate parts, making seven named slots. See [RFC 3986 section 3](https://www.rfc-editor.org/rfc/rfc3986#section-3).
- At the limit: Part returns FALSE for any kind outside the named components and preserves its output.

## ip-literals
- Value: 3, 255, 4, 8, 2
- Why: RFC 3986 section 3.2.2 defines IPv4 decimal octets of at most three digits and at most 255, and IPv6 literals as eight 16-bit groups, with four hex digits per group; embedded IPv4 occupies two groups. See [RFC 3986 section 3.2.2](https://www.rfc-editor.org/rfc/rfc3986#section-3.2.2).
- At the limit: Malformed literals return Malformed and identify an offending offset; compressed IPv6 must omit at least one group.

## uri-grammar
- Value: 2, 3
- Why: Percent encoding requires exactly two hexadecimal digits; authority begins with two slashes, and removing dot segments recognizes the two- and three-byte prefixes ./ and ../. See [RFC 3986 sections 2.1 and 5.2.4](https://www.rfc-editor.org/rfc/rfc3986#section-5.2.4).
- At the limit: Incomplete or nonhex escapes are Malformed and name the first invalid or missing byte.

## integer-range
- Value: 9223372036854775807
- Why: Independently supplied base and reference arrays can together exceed the signed 64-bit INTEGER range, so their merged path and final output length require checked addition. No fixed URI byte limit is imposed beyond representable sizes and caller buffers.
- At the limit: An unrepresentable or insufficient output returns NoSpace without changing the destination or written count.
