# frozen_string_literal: true

RSpec.describe RTF::ListNode do
  let(:document) { RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial')) }

  it 'starts and ends with a paragraph break' do
    document.list { |level| level.item { |item| item << 'one' } }

    expect(document[0].to_rtf).to start_with("\\\n\\pard")
    expect(document[0].to_rtf).to end_with("\\cf0 \\\n")
  end

  it 'prints no backslash after a list nested in a list item' do
    document.list do |level|
      level.item do |item|
        item << 'a'
        item.list { |nested| nested.item { |nested_item| nested_item << 'b' } }
      end
      level.item { |item| item << 'c' }
    end

    # Two backslashes in a row are an escaped, printed backslash.
    expect(document.to_rtf).not_to include('\\\\')
  end
end
