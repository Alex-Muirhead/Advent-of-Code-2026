import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import simplifile.{read}

pub fn main() -> Nil {
  let ids =
    case read(from: "input.csv") {
      Ok(file) -> file
      Error(_) -> panic as "Could not read file"
    }
    |> string.split(on: "\n")
    |> list.map(with: fn(s) { int.parse(s) |> result.unwrap(0) })

  let id_frequencies =
    list.fold(over: ids, from: dict.new(), with: fn(acc, a) {
      let count = case dict.get(acc, a) {
        Ok(c) -> c
        Error(_) -> 0
      }
      dict.insert(into: acc, for: a, insert: count + 1)
    })

  let sorted_ids =
    id_frequencies
    |> dict.to_list
    |> list.sort(by: fn(a, b) { int.compare(a.1, b.1) })
    |> list.map(with: fn(a) { a.0 })

  let part_1 =
    sorted_ids
    |> list.reverse
    |> list.take(up_to: 3)
    |> list.fold(from: 1, with: int.multiply)

  let part_2 =
    sorted_ids
    |> list.take(up_to: 3)
    |> list.fold(from: 1, with: int.multiply)

  io.println("Part 1 answer: " <> int.to_string(part_1))
  io.println("Part 2 answer: " <> int.to_string(part_2))
}
