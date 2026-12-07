
# RTF::Information class unit test class.
RSpec.describe RTF::CharacterStyle do
   it 'test_basics' do
      style = RTF::CharacterStyle.new

      expect(style.is_character_style?).to be(true)
      expect(style.is_document_style?).to be(false)
      expect(style.is_paragraph_style?).to be(false)
      expect(style.is_table_style?).to be(false)

      expect(style.prefix(nil, nil)).to be_nil
      expect(style.suffix(nil, nil)).to be_nil

      expect(style.background).to be_nil
      expect(style.bold).to be(false)
      expect(style.capitalise).to be(false)
      expect(style.flow).to eq(RTF::CharacterStyle::LEFT_TO_RIGHT)
      expect(style.font).to be_nil
      expect(style.font_size).to be_nil
      expect(style.foreground).to be_nil
      expect(style.hidden).to be(false)
      expect(style.italic).to be(false)
      expect(style.strike).to be(false)
      expect(style.subscript).to be(false)
      expect(style.superscript).to be(false)
      expect(style.underline).to be(false)
   end

  it 'test_mutators' do
     style = RTF::CharacterStyle.new

     style.background = RTF::Colour.new(100, 100, 100)
     expect(style.background).to eq(RTF::Colour.new(100, 100, 100))

     style.bold = true
     expect(style.bold).to be_truthy

     style.capitalise = true
     expect(style.capitalize).to be_truthy

     style.flow = RTF::CharacterStyle::RIGHT_TO_LEFT
     expect(style.flow).to eq(RTF::CharacterStyle::RIGHT_TO_LEFT)

     style.font = RTF::Font.new(RTF::Font::ROMAN, 'Arial')
     expect(style.font).to eq(RTF::Font.new(RTF::Font::ROMAN, 'Arial'))

     style.font_size = 38
     expect(style.font_size).to eq(38)

     style.foreground = RTF::Colour.new(250, 200, 150)
     expect(style.foreground).to eq(RTF::Colour.new(250, 200, 150))

     style.hidden = true
     expect(style.hidden).to be_truthy

     style.italic = true
     expect(style.italic).to be_truthy

     style.strike = true
     expect(style.strike).to be_truthy

     style.subscript = true
     expect(style.subscript).to be_truthy

     style.superscript = true
     expect(style.superscript).to be_truthy

     style.underline = true
     expect(style.underline).to be_truthy
  end

  it 'test_prefix' do
     fonts   = RTF::FontTable.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial'))
     colours = RTF::ColourTable.new(RTF::Colour.new(100, 100, 100))
     style   = RTF::CharacterStyle.new

     style.background = colours[0]
     expect(style.prefix(fonts, colours)).to eq('\cb1')

     style.background = nil
     style.bold       = true
     expect(style.prefix(nil, nil)).to eq('\b')

     style.bold       = false
     style.capitalise = true
     expect(style.prefix(nil, nil)).to eq('\caps')

     style.capitalize = false
     style.flow       = RTF::CharacterStyle::RIGHT_TO_LEFT
     expect(style.prefix(nil, nil)).to eq('\rtlch')

     style.flow = nil
     style.font = fonts[0]
     expect(style.prefix(fonts, colours)).to eq('\f0')

     style.font      = nil
     style.font_size = 40
     expect(style.prefix(nil, nil)).to eq('\fs40')

     style.font_size  = nil
     style.foreground = colours[0]
     expect(style.prefix(fonts, colours)).to eq('\cf1')

     style.foreground = nil
     style.hidden     = true
     expect(style.prefix(nil, nil)).to eq('\v')

     style.hidden = false
     style.italic = true
     expect(style.prefix(nil, nil)).to eq('\i')

     style.italic = false
     style.strike = true
     expect(style.prefix(nil, nil)).to eq('\strike')

     style.strike    = false
     style.subscript = true
     expect(style.prefix(nil, nil)).to eq('\sub')

     style.subscript   = false
     style.superscript = true
     expect(style.prefix(fonts, colours)).to eq('\super')

     style.superscript = false
     style.underline   = true
     expect(style.prefix(fonts, colours)).to eq('\ul')

     style.flow       = RTF::CharacterStyle::RIGHT_TO_LEFT
     style.background = colours[0]
     style.font_size  = 18
     style.subscript  = true
     expect(style.prefix(fonts, colours)).to eq('\ul\sub\cb1\fs18\rtlch')
  end
end
