# moonbit-csvq

A small CSV data-quality library written in MoonBit. It parses CSV text
(RFC 4180 basics: quoted fields, embedded commas/newlines, doubled
quotes, LF/CRLF), profiles every column (empty cells, numeric cells,
min/max/sum), detects duplicate and ragged rows, and renders a Markdown
quality report.

Built for the MoonBit online open-source hackathon (December season)
with AI assistance, as the event rules allow; the design, tests and
acceptance checks are documented in this repository.

## Usage

```moonbit nocheck
let table = @lib.parse_csv("item,price\ntea,10\ncoffee,\n")
println(@lib.report_markdown(table))
```

## Run the demo

```bash
moon run cmd/main
```

Expected output (abridged):

```markdown
# CSV quality report

- Columns: 3
- Data rows: 5
- Duplicate rows: 1
- Ragged rows: 1 (row numbers: 5)
```

## Test

```bash
moon test
```

## API

- `parse_csv(String) -> CsvTable` — header, data rows, ragged row numbers.
- `parse_number(String) -> Double?` — plain decimals only; rejects
  thousands separators, currency symbols and exponent notation so dirty
  data is reported instead of silently coerced.
- `profile(CsvTable) -> Array[ColumnProfile]` — per-column empty /
  numeric counts and min/max/sum.
- `duplicate_rows(CsvTable) -> Int`
- `report_markdown(CsvTable) -> String`

## Roadmap

- Delimiter sniffing (semicolon / tab).
- Type inference per column (integer, date, boolean).
- CLI that reads a file path argument.

## License

Apache-2.0
