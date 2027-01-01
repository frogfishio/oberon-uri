# URI for Oberon

URI parses RFC 3986 URI references into byte spans and resolves relative references
into caller-owned storage. It does not access the network or decode percent escapes.

## Getting started

```sh
curl -fsSL https://get.gritpack.org/install/gritpack | sh
export PATH="$HOME/.frogfish/gritpack/bin:$PATH"
gritpack install oberon
oberon new demo
cd demo
gritpack add @oberon/uri '=0.1.0'
gritpack add @oberon/stdlib '=1.0.0'
```

Put this in `src/main.ob`:

```oberon
(* SPDX-FileCopyrightText: Copyright (C) Alexander R. Croft *)
(* SPDX-License-Identifier: MIT *)
MODULE Main;
IMPORT U := URI, Bytes, IO, Console := IO.Console;

(* Copy a literal into caller-owned byte storage. *)
PROCEDURE Put(VAR dst: ARRAY OF BYTE; text: ARRAY OF CHAR): INTEGER;
VAR i: INTEGER;
BEGIN i := 0; WHILE (i < LEN(text)) & (text[i] # 0X) DO dst[i] := ORD(text[i]); INC(i) END
RETURN i END Put;

PROCEDURE main(): INTEGER;
VAR base, relative, output: ARRAY 64 OF BYTE; text: ARRAY 64 OF CHAR;
    b, r, display: Bytes.Range; written, at, sent: INTEGER;
BEGIN
  text := "http://a/b/c/d;p?q"; b.start := 0; b.count := Put(base, text);
  text := "../g"; r.start := 0; r.count := Put(relative, text);
  ASSERT(U.Resolve(base, relative, b, r, output, written, at) = U.Ok);
  output[written] := 10; display.start := 0; display.count := written + 1;
  ASSERT(Console.WriteAllRange(Console.Stdout, output, display, sent) = IO.Ok);
  ASSERT(sent = display.count)
RETURN 0 END main;
END Main.
```

`oberon run` prints:

```text
http://a/b/g
```

## Reference

`Parse(raw, start, count, value, errorAt)` accepts an explicit byte interval and
returns `Ok`, `InvalidRange`, or `Malformed`. On success it replaces `Reference`
and sets `errorAt` to -1. On malformed input the old reference is unchanged and
`errorAt` identifies the offending or missing byte; invalid ranges set it to -1.
`Part(reference, kind, span)` selects `Scheme`, `UserInfo`, `Host`, `Port`,
`Path`, `Query`, or `Fragment`. It returns FALSE without changing `span` when
absent or invalid. A present empty component is distinct from an absent one.
Ranges are absolute byte offsets; retain the original bytes while using them.

`Resolve(base, relative, basePart, refPart, dst, written, errorAt)` resolves a
reference against an absolute base and emits the result. It returns
`InvalidBase` when the base has no scheme, and `NoSpace` for insufficient
output or an unrepresentable output length. It preserves `dst` and `written`
on failure. Source arrays and destination must be disjoint. Dot-segment removal
operates on literal bytes only: percent-encoded dots and slashes stay encoded.
Callers must apply their own scheme, authority, filesystem and security policy;
parsing does not establish that a URI is safe for a particular use.

The caller selects input and output capacities. The parser retains offsets,
not input references, and neither public operation allocates heap memory.
Resolution scans paths with constant auxiliary storage. See [LIMITS.md](LIMITS.md)
for the RFC-defined grammar and integer representation bounds.

## Running the tests

```sh
git clone https://github.com/frogfishio/oberon-uri
cd oberon-uri
gritpack sync
oberon run --member tests
```

Success exits zero without output. `examples/Main.ob` is an additional silent
heap-free client demonstrating parsing and exact-fit and short-buffer resolution.

## Learn more

[RFC 3986](https://www.rfc-editor.org/rfc/rfc3986) defines URI reference syntax
and resolution. [oberonlang.org](https://oberonlang.org) documents the language.

## Licence

MIT, copyright Alexander R. Croft, published by Frogfish LLC. See [LICENSE](LICENSE).
