# frozen_string_literal: true

RSpec.describe RTF::DocumentStyle do
  it 'uses A4 portrait with the default margins' do
    style = described_class.new

    expect(style.is_character_style?).to be(false)
    expect(style.is_document_style?).to be(true)
    expect(style.is_paragraph_style?).to be(false)
    expect(style.is_table_style?).to be(false)

    expect(style.prefix(nil, nil)).to eq('\paperw11907\paperh16840\margl1800' \
                                         '\margr1800\margt1440\margb1440')
    expect(style.suffix(nil, nil)).to be_nil

    expect(style.bottom_margin).to eq(RTF::DocumentStyle::DEFAULT_BOTTOM_MARGIN)
    expect(style.gutter).to be_nil
    expect(style.left_margin).to eq(RTF::DocumentStyle::DEFAULT_LEFT_MARGIN)
    expect(style.orientation).to eq(RTF::DocumentStyle::PORTRAIT)
    expect(style.paper).to eq(RTF::Paper::A4)
    expect(style.right_margin).to eq(RTF::DocumentStyle::DEFAULT_RIGHT_MARGIN)
    expect(style.top_margin).to eq(RTF::DocumentStyle::DEFAULT_TOP_MARGIN)
  end

  it 'changes its settings through the accessors' do
    style = described_class.new

    style.bottom_margin = 200
    expect(style.bottom_margin).to eq(200)

    style.gutter = 1000
    expect(style.gutter).to eq(1000)

    style.left_margin = 34
    expect(style.left_margin).to eq(34)

    style.orientation = RTF::DocumentStyle::LANDSCAPE
    expect(style.orientation).to eq(RTF::DocumentStyle::LANDSCAPE)

    style.paper = RTF::Paper::LETTER
    expect(style.paper).to eq(RTF::Paper::LETTER)

    style.right_margin = 345
    expect(style.right_margin).to eq(345)

    style.top_margin = 819
    expect(style.top_margin).to eq(819)
  end

  it 'renders the page size and margins' do
    style = described_class.new

    style.left_margin = style.right_margin = 200
    style.top_margin  = style.bottom_margin = 100
    style.gutter      = 300
    style.orientation = RTF::DocumentStyle::LANDSCAPE
    style.paper       = RTF::Paper::A5

    expect(style.prefix(nil, nil)).to eq('\paperw11907\paperh8392\margl200' \
                                         '\margr200\margt100\margb100\gutter300' \
                                         '\sectd\lndscpsxn')
  end

  it 'computes the body size from paper and margins' do
    style = described_class.new

    lr_margin = style.left_margin + style.right_margin
    tb_margin = style.top_margin + style.bottom_margin

    expect(style.body_width).to eq(RTF::Paper::A4.width - lr_margin)
    expect(style.body_height).to eq(RTF::Paper::A4.height - tb_margin)

    style.orientation = RTF::DocumentStyle::LANDSCAPE

    expect(style.body_width).to eq(RTF::Paper::A4.height - lr_margin)
    expect(style.body_height).to eq(RTF::Paper::A4.width - tb_margin)
  end

  it 'renders no page size or margins when they are unset' do
    style = described_class.new
    style.paper = nil
    style.left_margin = style.right_margin = style.top_margin = style.bottom_margin = nil

    expect(style.prefix).to eq('')

    style.orientation = RTF::DocumentStyle::LANDSCAPE
    expect(style.prefix).to eq('\sectd\lndscpsxn')
  end
end
