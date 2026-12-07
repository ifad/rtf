# frozen_string_literal: true

RSpec.describe RTF::TextNode do
  let(:node) { RTF::Node.new(nil) }

  it 'appends, inserts and renders text' do
    nodes = []
    nodes.push(described_class.new(node))
    nodes.push(described_class.new(node, 'Node 2'))
    nodes.push(described_class.new(node))
    nodes.push(described_class.new(node, ''))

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
    expect(nodes[3].to_rtf).to eq('\{\\\\\}')
  end

  it 'requires a parent' do
    expect do
      described_class.new(nil)
    end.to raise_error(RTF::RTFError)
  end

  it 'escapes backslashes and braces' do
    text = described_class.new(node, 'C:\temp {x} \par')

    expect(text.to_rtf).to eq('C:\\\\temp \{x\} \\\\par')
  end

  it 'encodes non-ASCII characters as Unicode escapes' do
    nodes = []
    nodes.push(described_class.new(node))
    nodes.push(described_class.new(node))

    nodes[0].text = 'ASCCI'
    expect(nodes[0].to_rtf).to eq('ASCCI')

    utf8 = 'Á'
    exp = "\\u#{utf8.unpack1('U')}\\'3f"
    nodes[0].text = utf8
    expect(nodes[0].to_rtf).to eq(exp)
  end
end
