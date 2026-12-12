import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/list as gleamlist
import gleam/option
import gleam/result
import gleam/string
import simplifile.{read}

fn enumerate(list: List(a)) -> List(#(a, Int)) {
  list |> gleamlist.index_map(with: fn(elem, n) { #(elem, n) })
}

fn where(list: List(a), keeping predicate: fn(a) -> Bool) -> List(Int) {
  let #(_, indicies) =
    list
    |> enumerate
    |> gleamlist.filter(keeping: fn(tup) { predicate(tup.0) })
    |> gleamlist.unzip()
  indicies
}

pub fn main() -> Nil {
  let assert Ok(input) = read(from: "inputs/day03.txt") as "Could not read file"
  let input = input |> string.trim() |> string.split("\n")

  let row_spots =
    input
    |> list.map(with: fn(row) {
      row
      |> string.split("")
      |> enumerate
      |> list.filter_map(with: fn(tup) {
        case tup.0 == "#" {
          True -> Ok(tup.1)
          False -> Error("")
        }
      })
    })

  let enum_col_pairs =
    row_spots
    |> list.index_map(fn(spots, row_id) {
      list.combination_pairs(spots) |> list.map(fn(pair) { #(pair, row_id) })
    })
    |> list.flatten

  let gathered_col_pairs =
    enum_col_pairs
    |> list.fold(from: dict.new(), with: fn(acc, tup) {
      let pair = tup.0
      let row_id = tup.1
      acc
      |> dict.upsert(update: pair, with: fn(row_list) {
        row_list |> option.unwrap([]) |> list.prepend(row_id)
      })
    })
    |> dict.to_list

  let count_of_squares =
    gathered_col_pairs
    |> list.map(with: fn(tup) {
      let width = tup.0.1 - tup.0.0
      tup.1
      |> list.combination_pairs
      |> list.map(fn(tup) { tup.0 - tup.1 })
      |> list.filter(keeping: fn(height) { height == width })
    })
    |> list.flatten
    |> list.length

  io.println("Answer 1: " <> int.to_string(count_of_squares))

  let assert Ok(first_row) = input |> list.first() as "Map has no rows!"
  let map_width = first_row |> string.split(on: "") |> list.length()

  let flat_indicies =
    input
    |> list.flat_map(with: string.split(_, on: ""))
    |> where(keeping: fn(elem) { elem == "#" })

  let potential_edges =
    flat_indicies
    |> list.combination_pairs()
    // Only keep edges which go "rightwards"
    |> list.filter(keeping: fn(pair) {
      let #(start, end) = pair
      let start_col = start % map_width
      let end_col = end % map_width
      end_col >= start_col
    })

  let grouped_edges =
    potential_edges
    |> list.group(by: fn(pair) {
      // These should always be sorted
      let #(start, end) = pair
      end - start
    })

  let squares =
    grouped_edges
    |> dict.map_values(with: fn(offset, edges) {
      let col_offset = offset / map_width
      let row_offset = offset % map_width

      let potential_squares =
        edges
        |> list.combination_pairs()
        |> list.filter(fn(paired_edges) {
          // This *seems* to be a stable sort...
          let #(bottom, top) = paired_edges
          let #(bl, _) = bottom
          let #(tl, _) = top
          // Surely there is a nicer way to express this!
          // I had to check rows & cols individually, to prevent squares
          // "wrapping" over the edges of the map
          let bl_row = bl / map_width
          let tl_row = tl / map_width
          let bl_col = bl % map_width
          let tl_col = tl % map_width
          // The negative "rotates" our edges by 90deg
          { bl_col - tl_col == -col_offset }
          && { bl_row - tl_row == row_offset }
        })
      // list.length(potential_squares)
      potential_squares
    })
    |> dict.filter(keeping: fn(_, value) { value != [] })

  let square_count =
    squares |> dict.map_values(with: fn(_, value) { list.length(value) })

  // echo square_count
  io.println(
    "Answer 2: "
    <> int.to_string(
      square_count
      |> dict.values
      |> list.reduce(with: int.add)
      |> result.unwrap(or: 0),
    ),
  )

  Nil
}
