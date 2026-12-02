import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string
import simplifile.{read}

fn increment(x: Option(Int)) -> Int {
  case x {
    Some(i) -> i + 1
    None -> 1
  }
}

pub fn main() -> Nil {
  let assert Ok(input) = read(from: "inputs/day01.csv") as "Could not read file"
  let assert Ok(ids) =
    input
    |> string.trim
    |> string.split(on: "\n")
    |> list.try_map(with: int.parse)

  let id_frequencies =
    list.fold(over: ids, from: dict.new(), with: fn(acc, a) {
      dict.upsert(acc, a, increment)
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
