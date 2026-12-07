# frozen_string_literal: true

RSpec.describe RTF::FooterNode do
  let(:document) { RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial')) }

  it 'is created with a footer type' do
    footers = []

    footers << described_class.new(document)
    footers << described_class.new(document, RTF::FooterNode::LEFT_PAGE)

    expect(footers[0].parent).to eq(document)
    expect(footers[1].parent).to eq(document)

    expect(footers[0].type).to eq(RTF::FooterNode::UNIVERSAL)
    expect(footers[1].type).to eq(RTF::FooterNode::LEFT_PAGE)
  end

  it 'rejects footnotes' do
    footer = described_class.new(document)
    expect do
      footer.footnote('La la la.')
    end.to raise_error(RTF::RTFError)
  end
end
