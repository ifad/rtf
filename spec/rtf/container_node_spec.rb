
# RTF::Information class unit test class.
RSpec.describe RTF::ContainerNode do
   it 'test01' do
      nodes = []
      nodes.push(RTF::ContainerNode.new(nil))
      nodes.push(RTF::ContainerNode.new(nodes[0]))
      
      expect(nodes[0].size).to eq(0)
      expect(nodes[1].size).to eq(0)
      
      expect(nodes[0].first).to be_nil
      expect(nodes[0].last).to be_nil
      expect(nodes[1].first).to be_nil
      expect(nodes[1].last).to be_nil
      
      expect(nodes[0][0]).to be_nil
      expect(nodes[1][-1]).to be_nil
      
      count = 0
      nodes[0].each {|entry| count += 1}
      expect(count).to eq(0)
      nodes[1].each {|entry| count += 1}
      expect(count).to eq(0)
   end
   
   it 'test02' do
      node   = RTF::ContainerNode.new(nil)
      child1 = RTF::ContainerNode.new(nil)
      child2 = RTF::ContainerNode.new(nil)
      
      node.store(child1)
      expect(node.size).to eq(1)
      expect(node[0]).to eq(child1)
      expect(node[-1]).to eq(child1)
      expect(node[0].parent).to eq(node)
      expect(node.first).to eq(child1)
      expect(node.last).to eq(child1)
      
      count = 0
      node.each {|entry| count += 1}
      expect(count).to eq(1)
      
      node.store(child2)
      expect(node.size).to eq(2)
      expect(node[0]).to eq(child1)
      expect(node[1]).to eq(child2)
      expect(node[-1]).to eq(child2)
      expect(node[-2]).to eq(child1)
      expect(node[0].parent).to eq(node)
      expect(node[1].parent).to eq(node)
      expect(node.first).to eq(child1)
      expect(node.last).to eq(child2)
   end
   
   it 'test03' do
      expect do
         RTF::ContainerNode.new(nil).to_rtf
      end.to raise_error(RTF::RTFError)
   end
end
