# @oberon/uri

`@oberon/uri` parses raw URI references and resolves relative references in
caller-owned byte arrays. It is MIT licensed and depends on exact
`@oberon/stdlib =1.0.0`. Parsing and resolution do not perform network access,
percent decoding, host authorization or filesystem policy.

## Consumer example

For a package available on the public registry, create `gritpack.toml` in an
empty directory:

```toml
[package]
name = "@oberon/uri-demo"
version = "0.1.0"
dialect = "oberon/07z"
encoding = "source/utf8"
files = ["src/**"]

[dependencies]
"@oberon/stdlib" = "=1.0.0"
```

The example imports `Bytes` directly, so its manifest pins stdlib. Run
`gritpack add @oberon/uri '=0.1.0'` and `gritpack verify`. Save this as
`src/Main.ob`:

```oberon
MODULE Main;
IMPORT U := URI, Bytes;

PROCEDURE Put(VAR dst: ARRAY OF BYTE; text: ARRAY OF CHAR): INTEGER;
VAR i: INTEGER;
BEGIN
  i := 0; WHILE text[i] # 0X DO dst[i] := ORD(text[i]); INC(i) END
RETURN i END Put;

PROCEDURE main(): INTEGER;
VAR ref: U.Reference; part, basePart, relPart: Bytes.Range;
    raw, base, relative: ARRAY 40 OF BYTE; output: ARRAY 12 OF BYTE; extra: ARRAY 32 OF BYTE;
    short: ARRAY 11 OF BYTE; text: ARRAY 40 OF CHAR;
    n, at, written, i: INTEGER;
BEGIN
  text := "https://[::1]:8443/a%2Fb?"; n := Put(raw, text);
  ASSERT(U.Parse(raw, 0, n, ref, at) = U.Ok); ASSERT(at = -1);
  ASSERT(U.Part(ref, U.Host, part) & (part.start = 8) & (part.count = 5));
  ASSERT(U.Part(ref, U.Path, part) & (part.start = 18) & (part.count = 6));
  ASSERT((raw[20] = 37) & (raw[21] = 50) & (raw[22] = 70));
  ASSERT(U.Part(ref, U.Query, part) & (part.start = 25) & (part.count = 0));
  ASSERT(U.Parse(raw, 0, n-1, ref, at) = U.Ok);
  part.start := 99; part.count := 99;
  ASSERT(~U.Part(ref, U.Query, part));
  ASSERT((part.start = 99) & (part.count = 99));

  text := "http://a/b/c/d;p?q"; basePart.start := 0; basePart.count := Put(base, text);
  text := "../g"; relPart.start := 0; relPart.count := Put(relative, text);
  FOR i := 0 TO LEN(short)-1 DO short[i] := 77 END; written := 99;
  ASSERT(U.Resolve(base, relative, basePart, relPart, short, written, at) = U.NoSpace);
  ASSERT(written = 99); FOR i := 0 TO LEN(short)-1 DO ASSERT(short[i] = 77) END;
  ASSERT(U.Resolve(base, relative, basePart, relPart, output, written, at) = U.Ok);
  text := "http://a/b/g"; ASSERT(written = 12);
  FOR i := 0 TO written-1 DO ASSERT(output[i] = ORD(text[i])) END;
  text := "?"; relPart.count := Put(relative, text);
  ASSERT(U.Resolve(base, relative, basePart, relPart, extra, written, at) = U.Ok);
  text := "http://a/b/c/d;p?"; ASSERT(written = 17);
  FOR i := 0 TO written-1 DO ASSERT(extra[i] = ORD(text[i])) END;
  relPart.count := 0;
  ASSERT(U.Resolve(base, relative, basePart, relPart, extra, written, at) = U.Ok);
  text := "http://a/b/c/d;p?q"; ASSERT(written = 18);
  FOR i := 0 TO written-1 DO ASSERT(extra[i] = ORD(text[i])) END
RETURN 0 END main;
END Main.
```

Build with `oberon build . -O --heap none -o demo` and run `./demo`; success
is silent with exit zero. The caller inspects a bracketed host, raw escaped
path and present-empty query, then resolves a relative reference. A short
destination is refused before retry. Keep the lock; restore with
`gritpack sync --frozen` and run `gritpack verify`.

For a separately staged local hub, append `--hub "$hub" --ca "$ca"` to
both `gritpack add` and `gritpack sync --frozen`. The hub must serve URI and
its pinned stdlib. A local fixture does not establish public availability.

## Contract

`Parse(raw, start, count, VAR value, VAR errorAt)` validates the selected byte
interval and publishes a copyable `Reference` on success. `Part` reports a
component's absolute `Bytes.Range`; it distinguishes absent from present but
empty. A reference stores offsets and presence bits, not a pointer or a copy
of source bytes. The caller must keep the same source content until finished
using the spans, and copy any bytes needed across buffer reuse. On failure,
Parse preserves the previous value; `errorAt` is an absolute byte offset or -1
for invalid ranges.

`Resolve` accepts explicit disjoint source and output ranges and writes one
resolved reference into caller storage. It removes literal dot segments, not
percent-encoded bytes. `NoSpace` preserves output and the previous `written`.
The caller must decide whether a scheme, host, port, or path is appropriate for
its application; parsing does not make encoded traversal safe for a filesystem
or define HTTP authority policy. URI query `+` is not form-decoded, and no
percent decoder is supplied here.

## Checking a source checkout

Use Bosun and Captain 1.0.1+build-1029, Gritpack 1.2.91+build-1356,
Oberon 1.0.0+build-371 and verified published stdlib 1.0.0 on Linux x86-64.
The compiler SHA-256 is
`1ad0fb64d32d69ad56d1055f87935aae6462aa99c4d7b04912b751e0f1f65c1f`.
Set `compiler` and `stdlib` to absolute paths; use a fresh absolute scratch
and one Victus gate unit per command.

```sh
bosun list --json
bosun check
bosun test compiler="$compiler" stdlib="$stdlib" scratch="$(mktemp -d)" suite=self profile=heap-free
bosun test compiler="$compiler" stdlib="$stdlib" scratch="$(mktemp -d)" suite=demo profile=heap-free
bosun mutate compiler="$compiler" stdlib="$stdlib" scratch="$(mktemp -d)" profile=heap-free fault=dot
```

Run `debug`, `optimized` and `heap-free`. Mutations `dot`, `separator` and
`escape` must reach intended self-client assertions. `wrong` changes an
expectation and is a runner control, not a product mutation. Run clean and
restored tests around each fault; a build error is not detection.

### Staged installation check

Run `bosun check` to produce `.bosun/uri.capsule`. With a read-only loopback
hub serving URI and pinned stdlib, absolute compiler and CA paths, and an
existing fresh absolute scratch directory, run each as a separate Victus gate
unit with the same arguments:

```sh
bosun install compiler="$compiler" scratch="$scratch" hub="$hub" ca="$ca" path="$PATH"
bosun restore compiler="$compiler" scratch="$scratch" hub="$hub" ca="$ca" path="$PATH"
```

Install creates a consumer; restore copies its lock into a separate fresh
consumer with empty caches. Both compare the capsule with the lock and
installed files, then run the README example under `--heap none`. The local hub
is prepared separately; neither task publishes.
