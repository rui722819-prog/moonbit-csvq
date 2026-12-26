///|
/// Demo entry point: profile a small embedded sample and print the
/// Markdown quality report. Run with `moon run cmd/main`.
fn main {
  let sample =
    #|item,price,qty
    #|tea,10,2
    #|coffee,,1
    #|"cake, large",30,1
    #|tea,10,2
    #|broken-row
    #|
  let table = @lib.parse_csv(sample)
  println(@lib.report_markdown(table))
}
