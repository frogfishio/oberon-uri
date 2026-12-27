# What remains

- STOPGAP in `URI.Internal.Lines`: texts are put together in blocks, because `Text.Substr`, `Text.Encode` and
  `Text.Decode` of stdlib 1.0.0 are many times slower. Measure again with 1.1.0.
- For 1.1, all of it additions: the pairs of a query, one after the other; the port as a number, with the usual port of http and https;
  a reader that repairs a pasted address, such as one with a space.
