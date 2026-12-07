# frozen_string_literal: true

RSpec.describe RTF::HeaderNode do
  let(:document) { RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial')) }

  it 'is created with a header type' do
    headers = []

    headers << described_class.new(document)
    headers << described_class.new(document, RTF::HeaderNode::LEFT_PAGE)

    expect(headers[0].parent).to eq(document)
    expect(headers[1].parent).to eq(document)

    expect(headers[0].type).to eq(RTF::HeaderNode::UNIVERSAL)
    expect(headers[1].type).to eq(RTF::HeaderNode::LEFT_PAGE)
  end

  it 'rejects footnotes' do
    headers = described_class.new(document)
    expect do
      headers.footnote('La la la.')
    end.to raise_error(RTF::RTFError)
  end
end
