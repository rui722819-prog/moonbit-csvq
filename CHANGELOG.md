# Changelog

## 0.1.0 — 2026-12-26

- Initial release, built for the MoonBit online open-source hackathon
  (December season) with AI assistance as the event rules allow.
- `parse_csv`: RFC 4180 basics — quoted fields, embedded commas and
  newlines, doubled quotes, LF/CRLF record endings, ragged-row tracking.
- `parse_number`: strict plain-decimal parsing so dirty values are
  reported instead of silently coerced.
- `profile`: per-column empty/numeric counts and min/max/sum.
- `duplicate_rows`, `report_markdown`.
- 6 blackbox tests; runnable demo in `cmd/main`.

## Planned

- Delimiter sniffing (semicolon / tab).
- Column type inference (integer, date, boolean).
- CLI reading a file path argument.
