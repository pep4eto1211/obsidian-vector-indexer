import argv
import file_operations
import gleam/io
import gleam/list
import gleam/result
import gleam/string
import markdown
import workers

pub fn main() -> Nil {
  case argv.load().arguments {
    ["process", path] -> process_files_parallel(path)
    _ -> io.println("Unrecognized arguments")
  }
}

fn process_files_parallel(path: String) {
  file_operations.filter_for_filetype(path, "md")
  |> list.map(fn(file) {
    MarkdownFile(
      file,
      [],
      result.unwrap(file_operations.calculate_file_hash(file), ""),
    )
  })
  |> list.each(fn(file) { io.println(string.inspect(file)) })

  // file_operations.filter_for_filetype(path, "md")
  // |> list.map(fn(file_path) {
  //   #(path, string.drop_start(file_path, string.length(path)))
  // })
  // |> workers.map_for_each(load_and_parse_document, 60_000)
  // |> list.each(fn(blocks) { list.each(blocks, fn(block) { io.println(block) }) })

  Nil
}

fn load_and_parse_document(file_location: #(String, String)) {
  let #(root, file_path) = file_location
  let path = root <> file_path
  io.println("Processing " <> file_path)
  {
    use document <- result.try(file_operations.load_document(path))
    Ok(markdown.parse_blocks(document.blocks))
  }
  |> result.unwrap([])
}

type MarkdownFile {
  MarkdownFile(file: String, blocks: List(String), hash: String)
}
