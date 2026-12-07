
# RTF::Information class unit test class.
RSpec.describe RTF::FooterNode do
   before do
      @document = RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial'))
   end

   it 'test_basics' do
      footers = []

      footers << RTF::FooterNode.new(@document)
      footers << RTF::FooterNode.new(@document, RTF::FooterNode::LEFT_PAGE)

      expect(footers[0].parent).to eq(@document)
      expect(footers[1].parent).to eq(@document)

      expect(footers[0].type).to eq(RTF::FooterNode::UNIVERSAL)
      expect(footers[1].type).to eq(RTF::FooterNode::LEFT_PAGE)
   end

   it 'test_exceptions' do
      footer = RTF::FooterNode.new(@document)
      expect do
         footer.footnote("La la la.")
      end.to raise_error(RTF::RTFError)
   end
end
