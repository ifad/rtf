# frozen_string_literal: true

RSpec.describe RTF::ContainerNode do
  it 'starts without children' do
    nodes = []
    nodes.push(described_class.new(nil))
    nodes.push(described_class.new(nodes[0]))

    expect(nodes[0].size).to eq(0)
    expect(nodes[1].size).to eq(0)

    expect(nodes[0].first).to be_nil
    expect(nodes[0].last).to be_nil
    expect(nodes[1].first).to be_nil
    expect(nodes[1].last).to be_nil

    expect(nodes[0][0]).to be_nil
    expect(nodes[1][-1]).to be_nil

    count = 0
    nodes[0].each { |_entry| count += 1 }
    expect(count).to eq(0)
    nodes[1].each { |_entry| count += 1 }
    expect(count).to eq(0)
  end

  it 'stores children and becomes their parent' do
    node = described_class.new(nil)
    child1 = described_class.new(nil)
    child2 = described_class.new(nil)

    node.store(child1)
    expect(node.size).to eq(1)
    expect(node[0]).to eq(child1)
    expect(node[-1]).to eq(child1)
    expect(node[0].parent).to eq(node)
    expect(node.first).to eq(child1)
    expect(node.last).to eq(child1)

    count = 0
    node.each { |_entry| count += 1 }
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

  it 'cannot be rendered on its own' do
    expect do
      described_class.new(nil).to_rtf
    end.to raise_error(RTF::RTFError)
  end

  it 'ignores nil children' do
    node = described_class.new(nil)

    expect(node.store(nil)).to be_nil
    expect(node.size).to eq(0)
  end
end
