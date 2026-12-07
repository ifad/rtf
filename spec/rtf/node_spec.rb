
# RTF::Information class unit test class.
RSpec.describe RTF::Node do
   it 'test01' do
      nodes = []
      nodes.push(RTF::Node.new(nil))
      nodes.push(RTF::Node.new(nodes[0]))
      
      expect(nodes[0].parent).to be_nil
      expect(nodes[1].parent).not_to be_nil
      expect(nodes[1].parent).to eq(nodes[0])
      
      expect(nodes[0].is_root?).to be_truthy
      expect(nodes[1].is_root?).to be(false)
      
      expect(nodes[0].root).to eq(nodes[0])
      expect(nodes[1].root).to eq(nodes[0])
      
      expect(nodes[0].previous_node).to be_nil
      expect(nodes[0].next_node).to be_nil
      expect(nodes[1].previous_node).to be_nil
      expect(nodes[1].next_node).to be_nil
   end
end
