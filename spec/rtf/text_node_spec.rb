
# RTF::Information class unit test class.
RSpec.describe RTF::TextNode do
   before do
      @node = RTF::Node.new(nil)
   end
   
   it 'test01' do
      nodes = []
      nodes.push(RTF::TextNode.new(@node))
      nodes.push(RTF::TextNode.new(@node, 'Node 2'))
      nodes.push(RTF::TextNode.new(@node))
      nodes.push(RTF::TextNode.new(@node, ''))

      expect(nodes[0].text).to be_nil
      expect(nodes[1].text).to eq('Node 2')
      expect(nodes[2].text).to be_nil
      expect(nodes[3].text).to eq('')
      
      nodes[0].text = 'This is the altered text for node 1.'
      expect(nodes[0].text).to eq('This is the altered text for node 1.')
      
      nodes[1].append('La la la')
      nodes[2].append('La la la')
      expect(nodes[1].text).to eq('Node 2La la la')
      expect(nodes[2].text).to eq('La la la')
      
      nodes[2].text = nil
      nodes[1].insert(' - ', 6)
      nodes[2].insert('TEXT', 2)
      expect(nodes[1].text).to eq('Node 2 - La la la')
      expect(nodes[2].text).to eq('TEXT')
      
      nodes[2].text = nil
      nodes[3].text = '{\}'
      expect(nodes[0].to_rtf).to eq('This is the altered text for node 1.')
      expect(nodes[1].to_rtf).to eq('Node 2 - La la la')
      expect(nodes[2].to_rtf).to eq('')
      expect(nodes[3].to_rtf).to eq('\{\\\}')
   end
   
   it 'test02' do
      expect do
         RTF::TextNode.new(nil)
      end.to raise_error(RTF::RTFError)
   end
   it 'test_utf8' do
     nodes = []
     nodes.push(RTF::TextNode.new(@node))
     nodes.push(RTF::TextNode.new(@node))

     nodes[0].text="ASCCI"
     expect(nodes[0].to_rtf).to eq("ASCCI")
     
     
     utf8="Á"
     exp="\\u#{utf8.unpack("U")[0]}\\'3f"
     nodes[0].text=utf8
     expect(nodes[0].to_rtf).to eq(exp)
     
   end
end
