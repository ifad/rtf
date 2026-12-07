# frozen_string_literal: true

RSpec.describe RTF::Document do
  let(:fonts) do
    RTF::FontTable.new.tap do |table|
      table << RTF::Font.new(RTF::Font::ROMAN, 'Arial')
      table << RTF::Font.new(RTF::Font::MODERN, 'Courier')
    end
  end

  it 'is created with fonts, style, character set and language' do
    documents = []
    style     = RTF::DocumentStyle.new

    documents << described_class.new(fonts[0])
    documents << described_class.new(fonts[1], style)
    documents << described_class.new(fonts[0], nil, RTF::Document::CS_MAC)
    documents << described_class.new(fonts[1], style, RTF::Document::CS_PC,
                                     RTF::Document::LC_ENGLISH_US)

    lr_margin = RTF::DocumentStyle::DEFAULT_LEFT_MARGIN +
                RTF::DocumentStyle::DEFAULT_RIGHT_MARGIN
    tb_margin = RTF::DocumentStyle::DEFAULT_TOP_MARGIN +
                RTF::DocumentStyle::DEFAULT_BOTTOM_MARGIN

    expect(documents[0].character_set).to eq(RTF::Document::CS_ANSI)
    expect(documents[1].character_set).to eq(RTF::Document::CS_ANSI)
    expect(documents[2].character_set).to eq(RTF::Document::CS_MAC)
    expect(documents[3].character_set).to eq(RTF::Document::CS_PC)

    expect(documents[0].fonts.size).to eq(1)
    expect(documents[1].fonts.size).to eq(1)
    expect(documents[2].fonts.size).to eq(1)
    expect(documents[3].fonts.size).to eq(1)

    expect(documents[0].fonts[0]).to eq(fonts[0])
    expect(documents[1].fonts[0]).to eq(fonts[1])
    expect(documents[2].fonts[0]).to eq(fonts[0])
    expect(documents[3].fonts[0]).to eq(fonts[1])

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
    expect(documents[0].default_font).to eq(fonts[0])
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

  it 'changes its settings through the accessors' do
    document = described_class.new(fonts[0])

    document.default_font = fonts[1]
    expect(document.default_font).to eq(fonts[1])

    document.character_set = RTF::Document::CS_PCA
    expect(document.character_set).to eq(RTF::Document::CS_PCA)

    document.language = RTF::Document::LC_CZECH
    expect(document.language).to eq(RTF::Document::LC_CZECH)
  end

  it 'appends a page break' do
    document = described_class.new(fonts[0])

    expect(document.page_break).to be_nil
    expect(document.size).to eq(1)
    expect(document[0].prefix).to eq('\page')
  end

  it 'renders page headers and footers without a universal one' do
    document = described_class.new(fonts[0])
    header = RTF::HeaderNode.new(document, RTF::HeaderNode::FIRST_PAGE)
    header.paragraph { |paragraph| paragraph << 'First page' }
    document.header = header
    footer = RTF::FooterNode.new(document, RTF::FooterNode::LEFT_PAGE)
    footer.paragraph { |paragraph| paragraph << 'Left page' }
    document.footer = footer

    expect(document.to_rtf).to include("{\\headerf{\\pard\nFirst page\n\\par}}\n{\\footerl{\\pard\nLeft page\n\\par}}\n")
  end

  it 'cannot have a parent' do
    document = described_class.new(fonts[0])
    expect do
      document.parent = document
    end.to raise_error(RTF::RTFError)
  end

  it 'stores a header and a footer of every type' do
    document = described_class.new(fonts[0])
    types = %i[UNIVERSAL LEFT_PAGE RIGHT_PAGE FIRST_PAGE]
    headers = types.map { |type| RTF::HeaderNode.new(document, RTF::HeaderNode.const_get(type)) }
    footers = types.map { |type| RTF::FooterNode.new(document, RTF::FooterNode.const_get(type)) }

    headers.each { |header| document.header = header }
    footers.each { |footer| document.footer = footer }

    expect(headers.map { |header| document.header(header.type) }).to eq(headers)
    expect(footers.map { |footer| document.footer(footer.type) }).to eq(footers)
  end

  it 'ignores headers and footers of an unknown type' do
    document = described_class.new(fonts[0])
    header = RTF::HeaderNode.new(document)
    header.type = :unknown
    footer = RTF::FooterNode.new(document)
    footer.type = :unknown

    document.header = header
    document.footer = footer

    expect([document.header, document.footer]).to eq([nil, nil])
  end

  it 'renders the universal header unless left and right page headers replace it' do
    document = described_class.new(fonts[0])
    universal = RTF::HeaderNode.new(document)
    universal.paragraph { |paragraph| paragraph << 'All pages' }
    document.header = universal

    expect(document.to_rtf).to include("{\\header{\\pard\nAll pages\n\\par}}")

    document.header = RTF::HeaderNode.new(document, RTF::HeaderNode::LEFT_PAGE)

    expect(document.to_rtf).to include('All pages')

    document.header = RTF::HeaderNode.new(document, RTF::HeaderNode::RIGHT_PAGE)

    expect(document.to_rtf).not_to include('All pages')
  end

  it 'renders the first page, right page and left page headers in this order' do
    document = described_class.new(fonts[0])
    [RTF::HeaderNode::LEFT_PAGE, RTF::HeaderNode::FIRST_PAGE, RTF::HeaderNode::RIGHT_PAGE].each do |type|
      document.header = RTF::HeaderNode.new(document, type)
    end

    expect(document.to_rtf).to include("\n{\\headerf}\n{\\headerr}\n{\\headerl}\n")
  end

  it 'renders the document information' do
    document = described_class.new(fonts[0])
    document.information.title = 'Report'

    expect(document.to_rtf).to include("\n{\\info\n{\\title Report}\n")
  end

  it 'omits the language when it has none' do
    document = described_class.new(fonts[0], nil, RTF::Document::CS_ANSI, nil)

    expect(document.to_rtf).to start_with('{\rtf1\ansi\deff0\plain')
  end

  it 'renders the colour table when colours are used' do
    document = described_class.new(fonts[0])
    document.foreground(RTF::Colour.new(255, 0, 0)) { |node| node << 'red' }

    expect(document.to_rtf).to include("{\\colortbl\n;\n\\red255\\green0\\blue0;\n}")
  end
end
