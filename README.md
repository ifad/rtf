# RTF

[![Build Status](https://github.com/ifad/rtf/actions/workflows/ruby.yml/badge.svg)](https://github.com/ifad/rtf/actions/workflows/ruby.yml)
[![RuboCop](https://github.com/ifad/rtf/actions/workflows/rubocop.yml/badge.svg)](https://github.com/ifad/rtf/actions/workflows/rubocop.yml)

A pure Ruby library to create Rich Text Format (RTF) documents, with a
converter from HTML to RTF.

This is the IFAD fork of the RTF library by Peter Wood. It adds the HTML
converter and is distributed as the `ifad-rtf` gem.

The library does not parse RTF documents, and it does not cover the whole RTF
specification: it was written mostly from the RTF Pocket Guide by Sean M. Burke,
which covers version 1.7 of the specification. It is not thread safe, and it
can generate invalid RTF documents.

## Installation

The gem is not published on rubygems.org: install it from GitHub. Add this line
to your application's Gemfile, choosing a release tag:

```ruby
gem 'ifad-rtf', github: 'ifad/rtf', tag: 'v1.0.0', require: 'rtf'
```

or a branch:

```ruby
gem 'ifad-rtf', github: 'ifad/rtf', branch: 'master', require: 'rtf'
```

And then execute:

```sh
$ bundle install
```

The library lives in `lib/rtf`, so Bundler needs `require: 'rtf'` to load it.
Use `require: 'rtf/converters'` to load the HTML converter too.

It requires Ruby 3.3 or later.

## Usage

### Creating a document

Create a document with its default font, then add content to it:

```ruby
require 'rtf'

document = RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Times New Roman'))

document.paragraph << 'This is a short paragraph of text.'
```

The `paragraph` method passes the paragraph to a block, so you can add more to
it:

```ruby
document.paragraph do |p|
  p << 'This is the first sentence in the paragraph. '
  p << 'This is the second sentence in the paragraph. '
  p << 'And this is the third sentence in the paragraph.'
end
```

Most elements of a document take a block the same way.

### Applying styles

Paragraph styles apply to whole paragraphs and character styles apply to text.
This example adds some code in bold Courier New, indented on the left:

```ruby
code_para = RTF::ParagraphStyle.new
code_para.left_indent = 200

code_char = RTF::CharacterStyle.new
code_char.font = RTF::Font.new(RTF::Font::MODERN, 'Courier New')
code_char.bold = true

document.paragraph(code_para) do |p|
  p.apply(code_char) do |c|
    c << 'count = 0'
    c.line_break
    c << "File.open('file.txt', 'r') do |file|"
    c.line_break
    c << '  file.each_line { |line| count += 1 }'
    c.line_break
    c << 'end'
    c.line_break
    c << 'puts "File contains #{count} lines."'
  end
end
```

Lengths such as `left_indent` are in twips, a twentieth of a point.

The elements of a document form a tree of nodes. Text added to `c` inside the
`apply` block has the character style; text added to `p` does not, and comes
before the styled text, because `c` joins the paragraph when its block ends.

Use `line_break` for line breaks: RTF ignores the newlines in the text.

There are shortcuts for common styles, such as `bold`, `italic`, `underline`,
`superscript`, `subscript`, `font`, `foreground` and `background`:

```ruby
document.paragraph do |p|
  p << 'Some '
  p.bold { |b| b << 'bold' }
  p << ' and some '
  p.italic { |i| i << 'italic' }
  p << ' text.'
end
```

### Saving the document

RTF is text, so write the result of `to_rtf` to a file:

```ruby
File.write('my_document.rtf', document.to_rtf)
```

The [examples](examples) directory has more: fonts, coloured tables, images
and page headers. Run them from inside that directory.

### Converting HTML

`RTF::Converters::HTML` converts an HTML fragment or document, passed as a UTF-8
string, to RTF:

```ruby
require 'rtf/converters'

html = '<h1>Report</h1><p>Côte d’Ivoire, <b>bold</b> and <i>italic</i>.</p>'

rtf = RTF::Converters::HTML.new(html).to_rtf
```

The text uses Times New Roman; pass `font: :monospace` to use Courier New
instead:

```ruby
rtf = RTF::Converters::HTML.new(html).to_rtf(font: :monospace)
```

To add more content before saving, ask for the `RTF::Document`:

```ruby
document = RTF::Converters::HTML.new(html).to_rtf_document
document.paragraph << 'Converted from HTML.'
```

The converter supports these elements:

* `p`, `div`, `blockquote` and `center` as paragraphs, and `br` as a line
  break;
* `h1` to `h4` as bold text of decreasing size;
* `b` and `strong`, `i`, `em` and `cite`, `u`, `del`, `s` and `strike`, `sup`,
  `sub` and `code`;
* `a` as a hyperlink;
* `ul` and `ol` lists with their `li` items, `dir` and `menu` as `ul`, and an
  `li` outside a list as a bulleted list. RTF has nine list levels: lists
  nested deeper stay at the ninth.

It renders every other element, such as `span`, `font`, `h5` or a table cell,
as its text inside the surrounding text: it does not start a new line. It
leaves out images, scripts and styles.

It writes each run of whitespace in the text, such as a newline or a tab, as a
space and keeps non-breaking spaces, and it replaces bytes that are not valid
UTF-8 with the replacement character, U+FFFD. It drops the paragraphs,
headings and lists that hold only whitespace, but keeps an empty list item,
which shows its bullet. A `div` that only wraps another `div`, as Action Text
renders rich text, becomes a single paragraph.

It raises an `RTF::RTFError` for HTML that libxml2 cannot parse to the end,
such as elements nested more than 255 levels deep or a text longer than 10 MB.

Since version 1.0 the converter no longer cleans the HTML with Tidy, and
`RTF::Converters::HTML.new` only takes the HTML: the `:tidy_options` and
`:noclean` options are gone.

### Known issues

* The implementation of headers and footers is incomplete. Add their content in
  paragraphs, such as `header.paragraph { |p| p << 'Title' }`.
* The library does not split long text into lines, which makes the generated
  RTF awkward to edit by hand.
* RTF readers do not all show the same document in the same way. The library
  takes Word and WordPad as the reference.

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run
`bin/console` for an interactive prompt that will allow you to experiment.

Run the specs and RuboCop with:

```sh
$ bundle exec rake
$ bundle exec rubocop
```

Set `COVERAGE` to measure the coverage of the specs, which fails below 100% of
lines and branches:

```sh
$ COVERAGE=1 bundle exec rake
```

To release a new version, update the version number in `lib/rtf/version.rb`,
then create a GitHub release with a tag such as `v1.0.0`. GitHub generates the
release notes from the merged pull requests: label the ones that matter to
users with `changelog`. `rake release` only prints this reminder.

## Changelog

See the [GitHub releases](https://github.com/ifad/rtf/releases).

## Contributing

1. Fork it ( https://github.com/ifad/rtf/fork )
2. Create your feature branch (`git checkout -b my-new-feature`)
3. Commit your changes (`git commit -am 'Add some feature'`)
4. Push to the branch (`git push origin my-new-feature`)
5. Create a new Pull Request

## Contributors

Peter Wood, Claudio Bustos, Chris O'Sullivan, Marcello Barnaba and the
[contributors on GitHub](https://github.com/ifad/rtf/graphs/contributors).

## License

Copyright (c) 2009-2010 Peter Wood. Released under the MIT license: see
[LICENSE](LICENSE).
