///|
test "parse plain csv" {
  let t = @moonbit-csvq.parse_csv("name,score\nann,10\nbob,20\n")
  assert_eq(t.header, ["name", "score"])
  assert_eq(t.rows.length(), 2)
  assert_eq(t.ragged.length(), 0)
}

///|
test "quoted fields with commas, quotes and newlines" {
  let t = @moonbit-csvq.parse_csv(
    "name,note\n\"ann, a\",\"said \"\"hi\"\"\ntwice\"\n",
  )
  assert_eq(t.rows.length(), 1)
  assert_eq(t.rows[0][0], "ann, a")
  assert_eq(t.rows[0][1], "said \"hi\"\ntwice")
}

///|
test "crlf and ragged rows" {
  let t = @moonbit-csvq.parse_csv("a,b\r\n1,2\r\n3\r\n")
  assert_eq(t.rows.length(), 2)
  assert_eq(t.ragged, [2])
}

///|
test "parse_number accepts plain decimals only" {
  assert_eq(@moonbit-csvq.parse_number(" -12.5 "), Some(-12.5))
  assert_eq(@moonbit-csvq.parse_number("+3"), Some(3.0))
  assert_eq(@moonbit-csvq.parse_number(""), None)
  assert_eq(@moonbit-csvq.parse_number("1,000"), None)
  assert_eq(@moonbit-csvq.parse_number("abc"), None)
  assert_eq(@moonbit-csvq.parse_number("1e5"), None)
}

///|
test "profile counts empty and numeric cells" {
  let t = @moonbit-csvq.parse_csv("item,price\ntea,10\ncoffee,\ntea,30\n")
  let p = @moonbit-csvq.profile(t)
  assert_eq(p[1].empty, 1)
  assert_eq(p[1].numeric, 2)
  assert_eq(p[1].min, 10.0)
  assert_eq(p[1].max, 30.0)
  assert_eq(p[1].sum, 40.0)
}

///|
test "duplicate rows and report" {
  let t = @moonbit-csvq.parse_csv("a,b\n1,2\n1,2\n3,4\n")
  assert_eq(@moonbit-csvq.duplicate_rows(t), 1)
  let report = @moonbit-csvq.report_markdown(t)
  assert_true(report.contains("Duplicate rows: 1"))
}
