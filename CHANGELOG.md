# Changelog

## 0.3.0 — 2026-12-30

- Use the independent t3 package (version 0.9.3) as the reader for both
  Moonlogic languages instead of maintaining a duplicate parser.
- Retain the three modes and the existing vocabulary.
- Adopt a literate Org source, complete the English Scribble manual,
  and provide English and Japanese README files and an updated specification.
- Distribute under the MIT license.

## 0.2.0 — 2026-11 (experimental prototype)

- Two t3-based `#lang` readers and an importable Racket vocabulary.
- Infix arithmetic and conditions, generic collection access and
  copy-on-write updates, definitions, data construction and display.
- Initial examples and test suite; a preliminary Scribble outline.
