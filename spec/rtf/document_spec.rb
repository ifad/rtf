
# RTF::Information class unit test class.
RSpec.describe RTF::Document do
   before do
      @fonts = RTF::FontTable.new

      @fonts << RTF::Font.new(RTF::Font::ROMAN, 'Arial')
      @fonts << RTF::Font.new(RTF::Font::MODERN, 'Courier')
   end

   it 'test_basics' do
      documents = []
      style     = RTF::DocumentStyle.new

      documents << RTF::Document.new(@fonts[0])
      documents << RTF::Document.new(@fonts[1], style)
      documents << RTF::Document.new(@fonts[0], nil, RTF::Document::CS_MAC)
      documents << RTF::Document.new(@fonts[1], style, RTF::Document::CS_PC,
                                RTF::Document::LC_ENGLISH_US)

      lr_margin = RTF::DocumentStyle::DEFAULT_LEFT_MARGIN +
                  RTF::DocumentStyle::DEFAULT_RIGHT_MARGIN
      tb_margin = RTF::DocumentStyle::DEFAULT_TOP_MARGIN +
                  RTF::DocumentStyle::DEFAULT_BOTTOM_MARGIN

      fonts     = []
      fonts << RTF::FontTable.new(@fonts[0])
      fonts << RTF::FontTable.new(@fonts[1])

      expect(documents[0].character_set).to eq(RTF::Document::CS_ANSI)
      expect(documents[1].character_set).to eq(RTF::Document::CS_ANSI)
      expect(documents[2].character_set).to eq(RTF::Document::CS_MAC)
      expect(documents[3].character_set).to eq(RTF::Document::CS_PC)

      expect(documents[0].fonts.size).to eq(1)
      expect(documents[1].fonts.size).to eq(1)
      expect(documents[2].fonts.size).to eq(1)
      expect(documents[3].fonts.size).to eq(1)

      expect(documents[0].fonts[0]).to eq(@fonts[0])
      expect(documents[1].fonts[0]).to eq(@fonts[1])
      expect(documents[2].fonts[0]).to eq(@fonts[0])
      expect(documents[3].fonts[0]).to eq(@fonts[1])

      expect(documents[0].colours.size).to eq(0)
      expect(documents[1].colours.size).to eq(0)
      expect(documents[2].colours.size).to eq(0)
      expect(documents[3].colours.size).to eq(0)

      expect(documents[0].language).to eq(RTF::Document::LC_ENGLISH_UK)
      expect(documents[1].language).to eq(RTF::Document::LC_ENGLISH_UK)
      expect(documents[2].language).to eq(RTF::Document::LC_ENGLISH_UK)
      expect(documents[3].language).to eq(RTF::Document::LC_ENGLISH_US)

      expect(documents[0].style).not_to be_nil
      expect(documents[1].style).to eq(style)
      expect(documents[2].style).not_to be_nil
      expect(documents[3].style).to eq(style)

      expect(documents[0].body_width).to eq(RTF::Paper::A4.width - lr_margin)
      expect(documents[0].body_height).to eq(RTF::Paper::A4.height - tb_margin)
      expect(documents[0].default_font).to eq(@fonts[0])
      expect(documents[0].paper).to eq(RTF::Paper::A4)
      expect(documents[0].header).to be_nil
      expect(documents[0].header(RTF::HeaderNode::UNIVERSAL)).to be_nil
      expect(documents[0].header(RTF::HeaderNode::LEFT_PAGE)).to be_nil
      expect(documents[0].header(RTF::HeaderNode::RIGHT_PAGE)).to be_nil
      expect(documents[0].header(RTF::HeaderNode::FIRST_PAGE)).to be_nil
      expect(documents[0].footer).to be_nil
      expect(documents[0].footer(RTF::FooterNode::UNIVERSAL)).to be_nil
      expect(documents[0].footer(RTF::FooterNode::LEFT_PAGE)).to be_nil
      expect(documents[0].footer(RTF::FooterNode::RIGHT_PAGE)).to be_nil
      expect(documents[0].footer(RTF::FooterNode::FIRST_PAGE)).to be_nil
   end

   it 'test_mutators' do
      document = RTF::Document.new(@fonts[0])

      document.default_font = @fonts[1]
      expect(document.default_font).to eq(@fonts[1])

      document.character_set = RTF::Document::CS_PCA
      expect(document.character_set).to eq(RTF::Document::CS_PCA)

      document.language = RTF::Document::LC_CZECH
      expect(document.language).to eq(RTF::Document::LC_CZECH)
   end

   it 'test_page_break' do
      document = RTF::Document.new(@fonts[0])

      expect(document.page_break).to be_nil
      expect(document.size).to eq(1)
      expect(document[0].prefix).to eq('\page')
   end

   it 'test_exceptions' do
      document = RTF::Document.new(@fonts[0])
      expect do
         document.parent = document
      end.to raise_error(RTF::RTFError)
   end
end
