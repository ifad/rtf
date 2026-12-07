# frozen_string_literal: true

# RTF::Information class unit test class.
RSpec.describe RTF::Style do
  it 'test_basics' do
    style = RTF::Style.new

    expect(style.is_character_style?).to be(false)
    expect(style.is_document_style?).to be(false)
    expect(style.is_paragraph_style?).to be(false)
    expect(style.is_table_style?).to be(false)

    expect(style.prefix(nil, nil)).to be_nil
    expect(style.suffix(nil, nil)).to be_nil
  end
end
