# frozen_string_literal: true

RSpec.describe RTF::Node do
  it 'knows its parent, root and siblings' do
    nodes = []
    nodes.push(described_class.new(nil))
    nodes.push(described_class.new(nodes[0]))

    expect(nodes[0].parent).to be_nil
    expect(nodes[1].parent).not_to be_nil
    expect(nodes[1].parent).to eq(nodes[0])

    expect(nodes[0]).to be_is_root
    expect(nodes[1].is_root?).to be(false)

    expect(nodes[0].root).to eq(nodes[0])
    expect(nodes[1].root).to eq(nodes[0])

    expect(nodes[0].previous_node).to be_nil
    expect(nodes[0].next_node).to be_nil
    expect(nodes[1].previous_node).to be_nil
    expect(nodes[1].next_node).to be_nil
  end
end
