# URI · current scope

The original plan is retained in the ecosystem history for URI. The 0.1.0 core
parses raw URI structure and resolves relative references without percent
decoding or network policy.

- [x] Exercise raw spans, present-empty components, IPv6, invalid escapes,
  RFC resolution examples, exact and short output, and independent mutations.
- [x] Verify the local capsule and heap-free installed consumer with a cold
  frozen restore against the pinned stdlib.
- [ ] Defer component decoding, owned source constructors, HTTP authority
  policy and filesystem safety to separately scoped consumers.

## Oberon Patterns review

The byte-span and lifetime patterns keep source ownership with the caller;
references retain offsets, so callers must preserve the source while using them.
Resolution uses caller-provided storage and commits only a complete result;
short output and malformed inputs preserve the prior destination. Revisit these
choices if a future owned or decoding interface is added.
