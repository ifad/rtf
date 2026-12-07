
# RTF::Information class unit test class.
RSpec.describe RTF::CommandNode do
   it 'test_basics' do
      nodes = []
      nodes.push(RTF::CommandNode.new(nil, 'prefix'))
      nodes.push(RTF::CommandNode.new(nil, '', 'lalala'))
      nodes.push(RTF::CommandNode.new(nodes[0], '', nil, false))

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
   it 'test_line_break' do
      root = RTF::CommandNode.new(nil, nil)

      expect(root.line_break).to be_nil
      expect(root.size).to eq(1)
      expect(root[0].class).to eq(RTF::CommandNode)
      expect(root[0].prefix).to eq('\line')
      expect(root[0].suffix).to be_nil
      expect(root[0].split).to be(false)
   end

   # Test paragraphs.
   it 'test_paragraph' do
      root  = RTF::CommandNode.new(nil, nil)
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
      root.paragraph(style) {|n| node = n}
      expect(node).to eq(root[-1])
   end

   # Test applications of styles.
   it 'test_style' do
      root  = RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial'))
      style = RTF::CharacterStyle.new
      style.bold = true

      expect(root.apply(style)).not_to be_nil
      expect(root.size).to eq(1)
      expect(root[0].class).to eq(RTF::CommandNode)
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
      root.apply(style) {|n| node = n}
      expect(node).to eq(root[-1])

      # Test style short cuts.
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
   it 'test_text' do
      root = RTF::CommandNode.new(nil, nil)

      root << 'A block of text.'
      expect(root.size).to eq(1)
      expect(root[0].class).to eq(RTF::TextNode)
      expect(root[0].text).to eq('A block of text.')

      root << " More text."
      expect(root.size).to eq(1)
      expect(root[0].class).to eq(RTF::TextNode)
      expect(root[0].text).to eq('A block of text. More text.')

      root.paragraph
      root << "A new node."
      expect(root.size).to eq(3)
      expect(root[0].class).to eq(RTF::TextNode)
      expect(root[-1].class).to eq(RTF::TextNode)
      expect(root[0].text).to eq('A block of text. More text.')
      expect(root[-1].text).to eq('A new node.')
   end

   # Test table addition.
   it 'test_table' do
      root  = RTF::CommandNode.new(nil, nil)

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
   it 'test_list' do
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
   it 'test_peers' do
      root  = RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial'))
      nodes = []
      nodes.push(root.paragraph)
      nodes.push(root.bold)
      nodes.push(root.underline)

      expect(root.previous_node).to be_nil
      expect(root.next_node).to be_nil
      expect(nodes[1].previous_node).to eq(nodes[0])
      expect(nodes[1].next_node).to eq(nodes[2])
   end
end
