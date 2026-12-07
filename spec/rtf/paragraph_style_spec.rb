# frozen_string_literal: true

RSpec.describe RTF::ParagraphStyle do
  it 'is left aligned with no spacing by default' do
    style = described_class.new

    expect(style.is_character_style?).to be(false)
    expect(style.is_document_style?).to be(false)
    expect(style.is_paragraph_style?).to be(true)
    expect(style.is_table_style?).to be(false)

    expect(style.prefix(nil, nil)).to eq('\ql')
    expect(style.suffix(nil, nil)).to be_nil

    expect(style.first_line_indent).to be_nil
    expect(style.flow).to eq(RTF::ParagraphStyle::LEFT_TO_RIGHT)
    expect(style.justification).to eq(RTF::ParagraphStyle::LEFT_JUSTIFY)
    expect(style.left_indent).to be_nil
    expect(style.right_indent).to be_nil
    expect(style.line_spacing).to be_nil
    expect(style.space_after).to be_nil
    expect(style.space_before).to be_nil
  end

  it 'changes its settings through the accessors' do
    style = described_class.new

    style.first_line_indent = 100
    expect(style.first_line_indent).to eq(100)

    style.flow = RTF::ParagraphStyle::RIGHT_TO_LEFT
    expect(style.flow).to eq(RTF::ParagraphStyle::RIGHT_TO_LEFT)

    style.justification = RTF::ParagraphStyle::RIGHT_JUSTIFY
    expect(style.justification).to eq(RTF::ParagraphStyle::RIGHT_JUSTIFY)

    style.left_indent = 234
    expect(style.left_indent).to eq(234)

    style.right_indent = 1020
    expect(style.right_indent).to eq(1020)

    style.line_spacing = 645
    expect(style.line_spacing).to eq(645)

    style.space_after = 25
    expect(style.space_after).to eq(25)

    style.space_before = 918
    expect(style.space_before).to eq(918)
  end

  it 'renders the RTF control words of its settings' do
    style = described_class.new

    style.first_line_indent = 100
    expect(style.prefix(nil, nil)).to eq('\ql\fi100')

    style.flow = RTF::ParagraphStyle::RIGHT_TO_LEFT
    expect(style.prefix(nil, nil)).to eq('\ql\fi100\rtlpar')

    style.justification = RTF::ParagraphStyle::RIGHT_JUSTIFY
    expect(style.prefix(nil, nil)).to eq('\qr\fi100\rtlpar')

    style.left_indent = 234
    expect(style.prefix(nil, nil)).to eq('\qr\li234\fi100\rtlpar')

    style.right_indent = 1020
    expect(style.prefix(nil, nil)).to eq('\qr\li234\ri1020\fi100\rtlpar')

    style.line_spacing = 645
    expect(style.prefix(nil, nil)).to eq('\qr\li234\ri1020\fi100\sl645\rtlpar')

    style.space_after = 25
    expect(style.prefix(nil, nil)).to eq('\qr\li234\ri1020\fi100\sa25\sl645\rtlpar')

    style.space_before = 918
    expect(style.prefix(nil, nil)).to eq('\qr\li234\ri1020\fi100\sb918\sa25\sl645\rtlpar')
  end

  it 'copies its settings from a base style' do
    base = described_class.new
    base.justification     = RTF::ParagraphStyle::RIGHT_JUSTIFY
    base.left_indent       = 1
    base.right_indent      = 2
    base.first_line_indent = 3
    base.space_before      = 4
    base.space_after       = 5
    base.line_spacing      = 6
    base.flow              = RTF::Style::RIGHT_TO_LEFT

    expect(described_class.new(base).prefix(nil, nil)).to eq(base.prefix(nil, nil))
  end
end
