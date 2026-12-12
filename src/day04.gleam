import gleam/int
import gleam/io
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string
import simplifile.{read}

fn check_symbol(barcode: String, instr: String) -> Option(String) {
  case barcode, instr {
    "?", i -> Some(i)
    b, "?" -> Some(b)
    b, i if b == i -> Some(i)
    _, _ -> None
  }
}

type Chunk =
  List(String)

fn check_chunk(barcode: Chunk, instr: Chunk) -> Option(Chunk) {
  list.zip(barcode, instr)
  |> list.map(with: fn(tup) {
    let #(b, i) = tup
    check_symbol(b, i)
  })
  |> option.all
}

pub fn padded_chunk(
  in list: List(a),
  into count: Int,
  padding elem: a,
) -> List(List(a)) {
  let trailing_length = list.length(list) % count
  let padded_list = case trailing_length {
    0 -> list
    n -> list.append(list, list.repeat(elem, count - n))
  }
  list.sized_chunk(padded_list, count)
}

fn fold_instructions(instructions: List(Chunk)) -> Option(Chunk) {
  case instructions {
    [] -> Some([])
    [single] -> Some(single)
    [first, ..rest] -> {
      rest
      |> list.fold(from: Some(first), with: fn(acc, a) {
        case acc {
          None -> None
          Some(pat) -> check_chunk(pat, a)
        }
      })
    }
  }
}

pub fn check_barcode(barcode: String, instr_len: Int) -> String {
  let symbols = barcode |> string.split(on: "")
  // Hmm I wish I could return early here if this length is too small
  let instr = symbols |> list.take(up_to: instr_len)
  let windows = symbols |> padded_chunk(into: instr_len, padding: "?")

  let instr =
    windows
    |> list.map(with: check_chunk(_, instr))
    |> option.all
    |> option.map(fold_instructions)
    |> option.flatten

  let instr =
    instr
    |> option.map(fn(str) {
      str |> string.join(with: "") |> string.replace(each: "?", with: "r")
    })

  let barcode_length = barcode |> string.length

  case instr {
    None if instr_len < barcode_length -> check_barcode(barcode, instr_len + 1)
    None -> panic as "Could not find valid instruction"
    Some(value) -> value
  }
}

pub fn main() -> Nil {
  let assert Ok(input) = read(from: "inputs/day04.txt") as "Could not read file"

  let barcodes =
    input
    |> string.trim()
    |> string.split("\n")

  let assert Ok(instr_lengths) =
    barcodes
    |> list.map(check_barcode(_, 1))
    |> list.map(string.length)
    |> list.reduce(fn(acc, x) { acc + x })

  io.println("Answer 1: " <> int.to_string(instr_lengths))

  let giant_barcode =
    input |> string.trim() |> string.replace(each: "\n", with: "")
  let giant_instr = giant_barcode |> check_barcode(1)

  io.println("Answer 2: " <> int.to_string(string.length(giant_instr)))
}
