
# RTF::Information class unit test class.
RSpec.describe RTF::HeaderNode do
   before do
      @document = RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial'))
   end

   it 'test_basics' do
      headers = []

      headers << RTF::HeaderNode.new(@document)
      headers << RTF::HeaderNode.new(@document, RTF::HeaderNode::LEFT_PAGE)

      expect(headers[0].parent).to eq(@document)
      expect(headers[1].parent).to eq(@document)

      expect(headers[0].type).to eq(RTF::HeaderNode::UNIVERSAL)
      expect(headers[1].type).to eq(RTF::HeaderNode::LEFT_PAGE)
   end

   it 'test_exceptions' do
      headers = RTF::HeaderNode.new(@document)
      expect do
         headers.footnote("La la la.")
      end.to raise_error(RTF::RTFError)
   end
end
