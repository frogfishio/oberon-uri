# URI · current scope

The original [plan](evidence/archive/TODO.md) is retained. The 0.1.0 core
parses raw URI structure and resolves relative references without percent
decoding or network policy.

- [x] Exercise raw spans, present-empty components, IPv6, invalid escapes,
  RFC resolution examples, exact and short output, and independent mutations.
- [x] Verify the local capsule and heap-free installed consumer with a cold
  frozen restore against the pinned stdlib.
- [ ] Defer component decoding, owned source constructors, HTTP authority
  policy and filesystem safety to separately scoped consumers.
