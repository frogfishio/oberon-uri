# URI 0.1.0 qualification

**Technically accepted by Astra · 2026-12-20 UTC.** I accepted the revised index arithmetic after checking the range bounds and replaying all profiles. I verified raw components, empty queries, escaped and repeated separators, absolute diagnostics and all nine mutation detections. The integrated heap-free run and cold restore passed. The first candidate is superseded. [Accepted capsule and integration checks](evidence/stream/accepted/). Publication requires separate authorization.

The current capsule and
installation are in [final arithmetic-fix replay](#final-arithmetic-fix-replay). The candidate provides raw
URI reference parsing and relative resolution, with exact
`@oberon/stdlib =1.0.0` and approved first-party MIT. Publication requires
separate authorization. The original [plan](evidence/archive/TODO.md) and
[baseline inventory](evidence/archive/inputs.sha256) remain preserved. A text
scan of source and tests found no third-party notices; this is not a complete
provenance audit.

Terra runner authored implementation and self client. Terra dist authored the
independent caller, automation and distribution. Astra independently reviewed
and ran the observations below on Victus Linux x86-64 with published Oberon
1.0.0+build-371 executable SHA-256
`1ad0fb64d32d69ad56d1055f87935aae6462aa99c4d7b04912b751e0f1f65c1f`,
Bosun and Captain 1.0.1+build-1029, Gritpack 1.2.91+build-1356. Debug,
optimized and heap-free are flags on one compiler. Local evidence is unsigned.

## Callers and behavior

The [installed consumer](examples/Main.ob) validates bracketed IPv6, raw
`/a%2Fb` path offsets, a present-empty query versus an absent query, a bare `?`
versus an empty reference and relative `../g` resolution. It tests exact-fit
and one-byte-short destination with guards and unchanged written on refusal.
The [self client](tests/src/Main.ob) checks normal and abnormal RFC 3986
resolution vectors, repeated slashes, IPv4 tails and IPv6 literals, malformed
and incomplete escapes with absolute offsets, and failure preservation. It
uses caller-owned arrays and checks source spans, not decoded paths.

An earlier self-client probe used an unassignable literal for an open CHAR
array and failed compilation at line 14. The runner corrected the fixture to
use assigned arrays; the failed and corrected probes are retained. This was a
client issue, not a compiler defect or mutation detection.

## Mutation and replay

Astra ran clean self, independent demo, three implementation mutations, wrong
expectation and restored self in debug, optimized and heap-free profiles. All
nine product defects reached the intended assertions. Wrong reached line 43
and is a runner control, not a product mutation. Clean and restored passed.
[Results](evidence/stream/results.json), [wrong patch](evidence/wrong-oracle.diff),
per-profile source diffs, logs and gate JSON retain each executable and
observation. A build error does not count as detection.

| Fault | Self-client line | Protected behavior |
|---|---:|---|
| dot | 19 | Literal dot segments are resolved correctly |
| separator | 20 | Resolved path segment separator is preserved |
| escape | 47 | Malformed percent escape is rejected |

Run the README's self/demo and mutate commands in each profile with fresh
scratch and one Victus gate unit per invocation. Run clean and restored self
around each mutation. Percent decoding, HTTP authority policy and filesystem
safety remain outside this package.

## Historical local installation

The pre-fix capsule SHA-256 was
`0fb8ce7836fec11854f901c9f67f4489059ad79ca892f300b40db26dcfcb3ddf`.
Astra ran clean install and cold frozen restore with exact stdlib through a
read-only local hub: 19 and 16 steps passed, fetching each capsule once per
run. Installed files, locks and executable bytes matched. Both heap-free
examples returned zero with executable SHA-256
`6060dfc252d0d196a0904d338a523e5d9b9391140de12f4b2c3e2622d1e8be87`.
The [historical consumer lock](evidence/stream/pre-arithmetic/consumer.lock) SHA-256 was
`468564f268dcbfbb1aa6c81056fdf3a34d69ed002522436298272eff95aedb95`.
The [historical input inventory](evidence/stream/pre-arithmetic/inputs.sha256)
records those pre-fix inputs. A local fixture does not establish public registry availability.

## Pattern disposition

Reuses [live prefix](../oberon-ecosystem/patterns/bytes.md#1-live-prefix) for
explicit source ranges and [preflight and commit](../oberon-ecosystem/patterns/bytes.md#3-preflight-and-commit)
for atomic resolution. The [independent caller](examples/Main.ob) checks exact
spans and one-byte-short output; the self client validates malformed offsets.
No new handbook entry is proposed.

## Final arithmetic-fix replay

Review identified an intermediate-addition overflow risk in virtual path byte
indexing. The [source patch](evidence/stream/arithmetic-fix.diff) subtracts
the validated base count before adding the relative start. The client and
oracle did not change; this reasoning avoids an overflowing intermediate, but
these ordinary-sized tests do not create an INTEGER-maximum-size array. The
former qualification, lock, inventory and results remain under
[evidence](evidence/stream/pre-arithmetic/).

Astra replayed clean self, demo, each of the three mutations, wrong control and
restored self in debug, optimized and heap-free. The nine mutations and wrong
controls reached the same designated lines; clean and restored passed. Current
[results](evidence/stream/results.json), `uri2` logs, gate records and source
diffs identify the rerun.

The final capsule SHA-256 is
`584b09752fa197ef124eb33422b80329d76d499c5ae84761d68038bedbade975`.
Clean install and cold restore passed 19 and 16 steps through a read-only local
hub, with one GET for URI and one for pinned stdlib in each run. Installed
files, locks and executable bytes matched; both heap-free examples exited zero
with executable SHA-256
`95e2756baae1172b9ad367540e99dfa7948143fee6b3a1461b412142aaf35bdc`.
The final [consumer lock](evidence/stream/consumer.lock) SHA-256 is
`f9d7ececaca40bae9deafca37289ae04a7583dbdc822a75fed1a9d4bbe350b0f`.
The refreshed [input inventory](evidence/stream/inputs.sha256) covers source,
tests, examples, Bosun, manifest, README and license; evidence and this record
are excluded. The local fixture does not establish public availability.
