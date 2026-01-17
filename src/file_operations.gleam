import gleam/bit_array
import gleam/bool
import gleam/crypto
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import mork
import simplifile

pub fn filter_for_filetype(path: String, filetype: String) {
  simplifile.get_files(path)
  |> result.unwrap([])
  |> list.filter(fn(file) {
    simplifile.is_file(file)
    |> result.unwrap(False)
    && string.ends_with(file, "." <> filetype)
  })
}

pub fn load_document(path: String) {
  use markdown <- result.try(simplifile.read(path))
  Ok(mork.parse(markdown))
}

pub fn calculate_file_hash(path: String) {
  case simplifile.read_bits(path) {
    Ok(file_bits) -> {
      Ok(crypto.hash(crypto.Sha256, file_bits) |> to_hex)
      // case crypto.hash(crypto.Sha256, file_bits) |> bit_array.to_string {
      //   Ok(text) -> Ok(text)
      //   Error(_) -> Error(FileHashError)
      // }
    }
    Error(_) -> Error(FileReadError)
  }
}

pub fn to_hex(bits: BitArray) -> String {
  do_to_hex(bits, "")
}

fn do_to_hex(bits: BitArray, acc: String) -> String {
  case bits {
    // Match the first 4 bits (a nibble)
    <<nibble:size(4), rest:bits>> -> {
      let char = case nibble {
        0 -> "0"
        1 -> "1"
        2 -> "2"
        3 -> "3"
        4 -> "4"
        5 -> "5"
        6 -> "6"
        7 -> "7"
        8 -> "8"
        9 -> "9"
        10 -> "a"
        11 -> "b"
        12 -> "c"
        13 -> "d"
        14 -> "e"
        15 -> "f"
        _ -> ""
      }
      do_to_hex(rest, acc <> char)
    }
    // Base case: empty bit array
    _ -> acc
  }
}

pub type FileOperationError {
  FileReadError
  FileHashError
}
