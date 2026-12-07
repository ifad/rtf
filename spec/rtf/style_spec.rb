# frozen_string_literal: true

RSpec.describe RTF::Style do
  it 'is neither a character, paragraph, document nor table style' do
    style = described_class.new

    expect(style.is_character_style?).to be(false)
    expect(style.is_document_style?).to be(false)
    expect(style.is_paragraph_style?).to be(false)
    expect(style.is_table_style?).to be(false)

    expect(style.prefix(nil, nil)).to be_nil
    expect(style.suffix(nil, nil)).to be_nil
  end
end
