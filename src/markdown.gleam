import gleam/list
import gleam/option
import gleam/string
import mork/document.{
  type Block, type Inline, type ListItem, Autolink, BlockQuote, BulletList, Code,
  CodeSpan, EmailAutolink, Emphasis, Footnote, FullLink, Heading, Highlight,
  HtmlBlock, InlineFootnote, InlineHtml, OrderedList, Paragraph, RawHtml,
  RefLink, Strikethrough, Strong, Text,
}

pub fn parse_blocks(blocks: List(Block)) {
  {
    use block <- list.map(blocks)
    case block {
      BlockQuote(inner_blocks) -> parse_blocks(inner_blocks)
      BulletList(_, items) -> parse_list(items)
      Code(_, text) -> [text]
      Heading(_, _, raw, inline_items) -> [raw, ..parse_inline(inline_items)]
      HtmlBlock(raw) -> [raw]
      OrderedList(_, items, _) -> parse_list(items)
      Paragraph(raw, inline_items) -> [raw, ..parse_inline(inline_items)]
      _ -> []
    }
    |> list.fold("", fn(accomulator, next) { accomulator <> " " <> next })
  }
  |> list.filter(fn(x) { !string.is_empty(x) })
}

pub fn parse_list(items: List(ListItem)) {
  list.map(items, fn(x) { parse_blocks(x.blocks) })
  |> list.flatten()
}

pub fn parse_inline(items: List(Inline)) {
  {
    use item <- list.map(items)
    case item {
      Autolink(_, text) -> [option.unwrap(text, "")]
      CodeSpan(code) -> [code]
      EmailAutolink(mail) -> [mail]
      Emphasis(items) -> parse_inline(items)
      Footnote(_, label) -> [label]
      FullLink(text_items, _) -> parse_inline(text_items)
      Highlight(items) -> parse_inline(items)
      InlineFootnote(_, text_items) -> parse_inline(text_items)
      InlineHtml(_, _, children) -> parse_inline(children)
      RawHtml(text) -> [text]
      RefLink(text_items, _) -> parse_inline(text_items)
      Strikethrough(items) -> parse_inline(items)
      Strong(items) -> parse_inline(items)
      Text(text) -> [text]
      _ -> []
    }
  }
  |> list.flatten()
}
