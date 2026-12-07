# frozen_string_literal: true

RSpec.describe RTF::CommandNode do
  it 'stores its prefix, suffix, split and wrap settings' do
    nodes = []
    nodes.push(described_class.new(nil, 'prefix'))
    nodes.push(described_class.new(nil, '', 'lalala'))
    nodes.push(described_class.new(nodes[0], '', nil, false))

    expect(nodes[0].prefix).to eq('prefix')
    expect(nodes[1].prefix).to eq('')
    expect(nodes[2].prefix).to eq('')

    expect(nodes[0].suffix).to be_nil
    expect(nodes[1].suffix).to eq('lalala')
    expect(nodes[2].suffix).to be_nil

    expect(nodes[0].split).to be(true)
    expect(nodes[1].split).to be(true)
    expect(nodes[2].split).to be(false)
  end

  # Test line breaks.
  it 'appends a line break' do
    root = described_class.new(nil, nil)

    expect(root.line_break).to be_nil
    expect(root.size).to eq(1)
    expect(root[0].class).to eq(described_class)
    expect(root[0].prefix).to eq('\line')
    expect(root[0].suffix).to be_nil
    expect(root[0].split).to be(false)
  end

  # Test paragraphs.
  it 'appends paragraphs' do
    root = described_class.new(nil, nil)
    style = RTF::ParagraphStyle.new

    expect(root.paragraph(style)).not_to be_nil
    expect(root.size).to eq(1)
    expect(root[0].class).to eq(RTF::ParagraphNode)
    expect(root[0].prefix).to eq('\pard\ql')
    expect(root[0].suffix).to eq('\par')
    expect(root.split).to be(true)

    style.justification = RTF::ParagraphStyle::RIGHT_JUSTIFY
    expect(root.paragraph(style).prefix).to eq('\pard\qr')

    style.justification = RTF::ParagraphStyle::CENTRE_JUSTIFY
    expect(root.paragraph(style).prefix).to eq('\pard\qc')

    style.justification = RTF::ParagraphStyle::FULL_JUSTIFY
    expect(root.paragraph(style).prefix).to eq('\pard\qj')

    style.justification = RTF::ParagraphStyle::LEFT_JUSTIFY
    style.space_before = 100
    root.paragraph(style)
    expect(root[-1].prefix).to eq('\pard\ql\sb100')

    style.space_before = nil
    style.space_after  = 1234
    root.paragraph(style)
    expect(root[-1].prefix).to eq('\pard\ql\sa1234')

    style.space_before = nil
    style.space_after  = nil
    style.left_indent  = 10
    root.paragraph(style)
    expect(root[-1].prefix).to eq('\pard\ql\li10')

    style.space_before = nil
    style.space_after  = nil
    style.left_indent  = nil
    style.right_indent = 234
    root.paragraph(style)
    expect(root[-1].prefix).to eq('\pard\ql\ri234')

    style.space_before      = nil
    style.space_after       = nil
    style.left_indent       = nil
    style.right_indent      = nil
    style.first_line_indent = 765
    root.paragraph(style)
    expect(root[-1].prefix).to eq('\pard\ql\fi765')

    style.space_before      = 12
    style.space_after       = 23
    style.left_indent       = 34
    style.right_indent      = 45
    style.first_line_indent = 56
    root.paragraph(style)
    expect(root[-1].prefix).to eq('\pard\ql\li34\ri45\fi56\sb12\sa23')

    node = nil
    root.paragraph(style) { |n| node = n }
    expect(node).to eq(root[-1])
  end

  # Test applications of styles.
  it 'applies character styles and the formatting shortcuts' do
    root = RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial'))
    style = RTF::CharacterStyle.new
    style.bold = true

    expect(root.apply(style)).not_to be_nil
    expect(root.size).to eq(1)
    expect(root[0].class).to eq(described_class)
    expect(root[0].prefix).to eq('\b')
    expect(root[0].suffix).to be_nil
    expect(root[0].split).to be(true)

    style.underline = true
    expect(root.apply(style).prefix).to eq('\b\ul')

    style.bold        = false
    style.superscript = true
    expect(root.apply(style).prefix).to eq('\ul\super')

    style.underline = false
    style.italic    = true
    expect(root.apply(style).prefix).to eq('\i\super')

    style.italic = false
    style.bold   = true
    expect(root.apply(style).prefix).to eq('\b\super')

    style.bold        = false
    style.superscript = false
    style.italic      = true
    style.font_size   = 20
    expect(root.apply(style).prefix).to eq('\i\fs20')

    node = nil
    root.apply(style) { |n| node = n }
    expect(node).to eq(root[-1])

    # Test style shortcuts.
    node = root.bold
    expect(node.prefix).to eq('\b')
    expect(node.suffix).to be_nil
    expect(node).to eq(root[-1])

    node = root.italic
    expect(node.prefix).to eq('\i')
    expect(node.suffix).to be_nil
    expect(node).to eq(root[-1])

    node = root.underline
    expect(node.prefix).to eq('\ul')
    expect(node.suffix).to be_nil
    expect(node).to eq(root[-1])

    node = root.superscript
    expect(node.prefix).to eq('\super')
    expect(node.suffix).to be_nil
    expect(node).to eq(root[-1])

    node = root.subscript
    expect(node.prefix).to eq('\sub')
    expect(node.suffix).to be_nil
    expect(node).to eq(root[-1])

    node = root.strike
    expect(node.prefix).to eq('\strike')
    expect(node.suffix).to be_nil
    expect(node).to eq(root[-1])
  end

  # Test text node addition.
  it 'appends text to the last text node' do
    root = described_class.new(nil, nil)

    root << 'A block of text.'
    expect(root.size).to eq(1)
    expect(root[0].class).to eq(RTF::TextNode)
    expect(root[0].text).to eq('A block of text.')

    root << ' More text.'
    expect(root.size).to eq(1)
    expect(root[0].class).to eq(RTF::TextNode)
    expect(root[0].text).to eq('A block of text. More text.')

    root.paragraph
    root << 'A new node.'
    expect(root.size).to eq(3)
    expect(root[0].class).to eq(RTF::TextNode)
    expect(root[-1].class).to eq(RTF::TextNode)
    expect(root[0].text).to eq('A block of text. More text.')
    expect(root[-1].text).to eq('A new node.')
  end

  # Test table addition.
  it 'appends a table' do
    root = described_class.new(nil, nil)

    table = root.table(3, 3, 100, 150, 200)
    expect(root.size).to eq(1)
    expect(root[0].class).to eq(RTF::TableNode)
    expect(root[0]).to eq(table)
    expect(table.rows).to eq(3)
    expect(table.columns).to eq(3)

    expect(table[0][0].width).to eq(100)
    expect(table[0][1].width).to eq(150)
    expect(table[0][2].width).to eq(200)
  end

  # List object model test
  it 'builds nested lists' do
    root = RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial'))
    root.list do |l1|
      expect(l1.class).to eq(RTF::ListLevelNode)
      expect(l1.level).to eq(1)

      l1.item do |li|
        expect(li.class).to eq(RTF::ListTextNode)
        text = li << 'text'
        expect(text.class).to eq(RTF::TextNode)
        expect(text.text).to eq('text')
      end

      l1.list do |l2|
        expect(l2.class).to eq(RTF::ListLevelNode)
        expect(l2.level).to eq(2)
        l2.item do |li|
          text = li << 'text'
          expect(text.class).to eq(RTF::TextNode)
          expect(text.text).to eq('text')
        end
      end
    end
  end

  # This test checks the previous_node and next_node methods that could not be
  # fully and properly checked in the NodeTest.rb file.
  it 'links sibling nodes' do
    root = RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial'))
    nodes = []
    nodes.push(root.paragraph)
    nodes.push(root.bold)
    nodes.push(root.underline)

    expect(root.previous_node).to be_nil
    expect(root.next_node).to be_nil
    expect(nodes[1].previous_node).to eq(nodes[0])
    expect(nodes[1].next_node).to eq(nodes[2])
  end

  it 'renders no prefix when it has none' do
    node = described_class.new(RTF::Node.new(nil), nil)
    node << 'text'

    expect(node.to_rtf).to eq("{\ntext\n}")
  end

  it 'appends links with or without text' do
    document = RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial'))

    document.link('https://example.com', 'text')
    document.link('https://example.org') { |link| link << 'block' }

    expect(document[0].to_rtf).to eq('{\field{\*\fldinst HYPERLINK "https://example.com"}{\fldrslt text}}')
    expect(document[1].to_rtf).to eq('{\field{\*\fldinst HYPERLINK "https://example.org"}{\fldrslt block}}')
  end

  it 'percent-encodes the URL characters that would break the link field' do
    document = RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial'))

    document.link('https://example.com/a"b\c{d}e', 'text')
    document.link(nil, 'no URL')

    expect(document[0].to_rtf).to eq('{\field{\*\fldinst HYPERLINK "https://example.com/a%22b%5Cc%7Bd%7De"}{\fldrslt text}}')
    expect(document[1].to_rtf).to eq('{\field{\*\fldinst HYPERLINK ""}{\fldrslt no URL}}')
  end

  it 'percent-encodes the UTF-8 bytes of non-ASCII URL characters' do
    document = RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial'))

    document.link('https://example.com/Côte', 'text')

    expect(document[0].to_rtf).to eq('{\field{\*\fldinst HYPERLINK "https://example.com/C%C3%B4te"}{\fldrslt text}}')
  end

  it 'percent-encodes the control characters of a URL' do
    document = RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial'))

    document.link("https://example.com/a\tb\nc\u0001d\u007F", 'text')

    expect(document[0].to_rtf).to eq('{\field{\*\fldinst HYPERLINK "https://example.com/a%09b%0Ac%01d%7F"}{\fldrslt text}}')
  end

  it 'appends footnotes and skips empty ones' do
    document = RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial'))

    document.paragraph do |paragraph|
      paragraph << 'Body'
      paragraph.footnote('Note')
      paragraph.footnote('')
      paragraph.footnote(nil)
    end

    expect(document[0].to_rtf).to eq("{\\pard\nBody\n{\\fs16\\up6\\chftn}\n" \
                                     "{\\footnote {\\fs16\\up6\\chftn}{\\pard\nNote\n\\par}}\n\\par}")
  end

  it 'appends images with an identifier unique in the document' do
    document = RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial'))

    document.paragraph do |paragraph|
      paragraph.image(fixture_file_path('png1.png'))
      paragraph.image(fixture_file_path('png1.png'))
    end

    expect(document[0][0].to_rtf).to match(/\\bliptag\d{6}1\\pngblip/)
    expect(document[0][1].to_rtf).to match(/\\bliptag\d{6}2\\pngblip/)
  end

  it 'applies foreground and background colours and adds them to the colour table' do
    document = RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial'))
    red  = RTF::Colour.new(255, 0, 0)
    blue = RTF::Colour.new(0, 0, 255)

    document.foreground(red) { |node| node << 'f' }
    document.background(blue) { |node| node << 'b' }
    document.colour(red, blue) { |node| node << 'c' }

    expect(document.map(&:to_rtf)).to eq(["{\\cf1\nf\n}", "{\\cb2\nb\n}", "{\\cf1\\cb2\nc\n}"])
    expect(document.colours.each.to_a).to eq([red, blue])
  end

  it 'rejects paragraph styles in apply' do
    document = RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial'))

    expect { document.apply(RTF::ParagraphStyle.new) }.to raise_error(RTF::RTFError)
  end

  it 'passes a new table to the block' do
    document = RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial'))

    table = document.table(1, 1) { |node| node[0][0] << 'cell' }

    expect(table[0][0][0].text).to eq('cell')
  end
end
