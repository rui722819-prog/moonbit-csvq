///|
/// A parsed CSV document: the first record is the header, the rest are
/// data rows. `ragged` holds the 1-based data-row numbers whose field
/// count differs from the header's.
#derive(Debug, Eq)
pub struct CsvTable {
  header : Array[String]
  rows : Array[Array[String]]
  ragged : Array[Int32]
}

///|
/// Per-column quality profile computed by `profile`.
#derive(Debug, Eq)
pub struct ColumnProfile {
  name : String
  empty : Int32
  numeric : Int32
  min : Double
  max : Double
  sum : Double
}

///|
/// Parse CSV text following RFC 4180 basics: comma separators, fields may
/// be double-quoted (quoted fields can contain commas, newlines and
/// doubled quotes), records end with LF or CRLF. A trailing empty record
/// is ignored.
pub fn parse_csv(input : String) -> CsvTable {
  let chars = input.to_array()
  let records : Array[Array[String]] = []
  let mut record : Array[String] = []
  let mut field = StringBuilder()
  let mut field_len = 0
  let mut in_quotes = false
  let mut i = 0
  while i < chars.length() {
    let c = chars[i]
    if in_quotes {
      if c == '"' {
        if i + 1 < chars.length() && chars[i + 1] == '"' {
          field.write_char('"')
          field_len += 1
          i += 2
        } else {
          in_quotes = false
          i += 1
        }
      } else {
        field.write_char(c)
        field_len += 1
        i += 1
      }
    } else if c == '"' && field_len == 0 {
      in_quotes = true
      i += 1
    } else if c == ',' {
      record.push(field.to_string())
      field = StringBuilder()
      field_len = 0
      i += 1
    } else if c == '\n' || c == '\r' {
      if c == '\r' && i + 1 < chars.length() && chars[i + 1] == '\n' {
        i += 1
      }
      record.push(field.to_string())
      field = StringBuilder()
      field_len = 0
      records.push(record)
      record = []
      i += 1
    } else {
      field.write_char(c)
      field_len += 1
      i += 1
    }
  }
  if field_len > 0 || record.length() > 0 {
    record.push(field.to_string())
    records.push(record)
  }
  if records.length() == 0 {
    return { header: [], rows: [], ragged: [], }
  }
  let header = records[0]
  let rows : Array[Array[String]] = []
  let ragged : Array[Int32] = []
  for idx in 1..<records.length() {
    let row = records[idx]
    if row.length() == 1 && row[0] == "" && idx == records.length() - 1 {
      continue
    }
    rows.push(row)
    if row.length() != header.length() {
      ragged.push(rows.length())
    }
  }
  { header, rows, ragged, }
}

///|
fn trim(s : String) -> String {
  let chars = s.to_array()
  let mut start = 0
  let mut end = chars.length()
  while start < end && (chars[start] == ' ' || chars[start] == '\t') {
    start += 1
  }
  while end > start && (chars[end - 1] == ' ' || chars[end - 1] == '\t') {
    end -= 1
  }
  let buf = StringBuilder()
  for i in start..<end {
    buf.write_char(chars[i])
  }
  buf.to_string()
}

///|
/// Parse a plain decimal number such as `-12`, `3.14` or `+0.5`.
/// Returns `None` for anything else (empty, text, exponent notation,
/// thousands separators, currency symbols).
pub fn parse_number(s : String) -> Double? {
  let t = trim(s)
  let chars = t.to_array()
  if chars.length() == 0 {
    return None
  }
  let mut i = 0
  let mut sign = 1.0
  if chars[0] == '-' {
    sign = -1.0
    i = 1
  } else if chars[0] == '+' {
    i = 1
  }
  let mut value = 0.0
  let mut digits = 0
  while i < chars.length() && chars[i] >= '0' && chars[i] <= '9' {
    value = value * 10.0 + (chars[i].to_int() - '0'.to_int()).to_double()
    digits += 1
    i += 1
  }
  if i < chars.length() && chars[i] == '.' {
    i += 1
    let mut scale = 0.1
    while i < chars.length() && chars[i] >= '0' && chars[i] <= '9' {
      value += (chars[i].to_int() - '0'.to_int()).to_double() * scale
      scale /= 10.0
      digits += 1
      i += 1
    }
  }
  if digits == 0 || i != chars.length() {
    return None
  }
  Some(sign * value)
}

///|
/// Compute a quality profile for every header column: how many cells are
/// empty, how many parse as numbers, and min/max/sum over numeric cells.
/// Missing cells in ragged rows count as empty.
pub fn profile(table : CsvTable) -> Array[ColumnProfile] {
  let result : Array[ColumnProfile] = []
  for col in 0..<table.header.length() {
    let mut empty = 0
    let mut numeric = 0
    let mut min = 0.0
    let mut max = 0.0
    let mut sum = 0.0
    for row in table.rows {
      let cell = if col < row.length() { row[col] } else { "" }
      if trim(cell) == "" {
        empty += 1
      } else {
        match parse_number(cell) {
          Some(v) => {
            if numeric == 0 || v < min {
              min = v
            }
            if numeric == 0 || v > max {
              max = v
            }
            numeric += 1
            sum += v
          }
          None => ()
        }
      }
    }
    result.push({ name: table.header[col], empty, numeric, min, max, sum, })
  }
  result
}

///|
/// Count data rows that exactly duplicate an earlier data row.
pub fn duplicate_rows(table : CsvTable) -> Int32 {
  let mut dup = 0
  for i in 0..<table.rows.length() {
    let mut seen = false
    for j in 0..<i {
      if table.rows[i] == table.rows[j] {
        seen = true
      }
    }
    if seen {
      dup += 1
    }
  }
  dup
}

///|
/// Render a Markdown data-quality report for the table.
pub fn report_markdown(table : CsvTable) -> String {
  let buf = StringBuilder()
  buf.write_string("# CSV quality report\n\n")
  buf.write_string("- Columns: \{table.header.length()}\n")
  buf.write_string("- Data rows: \{table.rows.length()}\n")
  buf.write_string("- Duplicate rows: \{duplicate_rows(table)}\n")
  buf.write_string("- Ragged rows: \{table.ragged.length()}")
  if table.ragged.length() > 0 {
    buf.write_string(" (row numbers: ")
    for i in 0..<table.ragged.length() {
      if i > 0 {
        buf.write_string(", ")
      }
      buf.write_string("\{table.ragged[i]}")
    }
    buf.write_string(")")
  }
  buf.write_string("\n\n| Column | Empty | Numeric | Min | Max | Sum |\n")
  buf.write_string("|---|---:|---:|---:|---:|---:|\n")
  for p in profile(table) {
    buf.write_string(
      "| \{p.name} | \{p.empty} | \{p.numeric} | \{p.min} | \{p.max} | \{p.sum} |\n",
    )
  }
  buf.to_string()
}
