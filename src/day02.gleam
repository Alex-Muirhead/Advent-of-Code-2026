import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/order
import gleam/string
import simplifile.{read}

const pattern = [
  #("r", 0),
  #("o", 1),
  #("y", 2),
  #("g", 3),
  #("b", 4),
  #("v", 5),
]

fn walk_instr(current: Int, next: String) -> Int {
  // Floor division
  let loops = current / 6
  let step = current % 6
  let assert Ok(position) = dict.from_list(pattern) |> dict.get(next)
  position
  + 6
  * case int.compare(position, with: step) {
    order.Gt -> loops
    _ -> loops + 1
  }
}

pub fn main() -> Nil {
  let assert Ok(input) = read(from: "inputs/day02.txt") as "Could not read file"
  let instructions = input |> string.trim() |> string.split("")

  let answer_1 = instructions |> list.fold(from: 0, with: walk_instr)
  io.println("Answer 1 is: " <> int.to_string(answer_1))

  let desired_order = ["r", "v", "b", "g", "y", "o"]
  let better_instructions =
    desired_order
    |> list.flat_map(with: fn(i) {
      instructions |> list.filter(keeping: fn(n) { i == n })
    })

  let answer_2 = better_instructions |> list.fold(from: 0, with: walk_instr)
  io.println("Answer 2 is: " <> int.to_string(answer_2))
}
