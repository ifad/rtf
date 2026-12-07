# frozen_string_literal: true

RSpec.describe RTF::Colour do
  it 'compares, describes and renders colours and rejects invalid components' do
    colours = []
    colours.push(described_class.new(255, 255, 255))
    colours.push(described_class.new(200, 0, 0))
    colours.push(described_class.new(0, 150, 0))
    colours.push(described_class.new(0, 0, 100))
    colours.push(described_class.new(0, 0, 0))

    expect(colours[0]).to eq(described_class.new(255, 255, 255))
    expect(colours[1]).not_to eq(colours[2])
    expect(colours[3]).to eq(described_class.new(0, 0, 100))
    expect(colours[4]).not_to eq(12_345)

    expect(colours[0].red).to eq(255)
    expect(colours[0].green).to eq(255)
    expect(colours[0].blue).to eq(255)

    expect(colours[1].red).to eq(200)
    expect(colours[1].green).to eq(0)
    expect(colours[1].blue).to eq(0)

    expect(colours[2].red).to eq(0)
    expect(colours[2].green).to eq(150)
    expect(colours[2].blue).to eq(0)

    expect(colours[3].red).to eq(0)
    expect(colours[3].green).to eq(0)
    expect(colours[3].blue).to eq(100)

    expect(colours[4].red).to eq(0)
    expect(colours[4].green).to eq(0)
    expect(colours[4].blue).to eq(0)

    expect(colours[0].to_s(3)).to eq('   Colour (255/255/255)')
    expect(colours[1].to_s(6)).to eq('      Colour (200/0/0)')
    expect(colours[2].to_s(-20)).to eq('Colour (0/150/0)')
    expect(colours[3].to_s).to eq('Colour (0/0/100)')
    expect(colours[4].to_s).to eq('Colour (0/0/0)')

    expect(colours[0].to_rtf(2)).to eq('  \red255\green255\blue255;')
    expect(colours[1].to_rtf(4)).to eq('    \red200\green0\blue0;')
    expect(colours[2].to_rtf(-6)).to eq('\red0\green150\blue0;')
    expect(colours[3].to_rtf).to eq('\red0\green0\blue100;')
    expect(colours[4].to_rtf).to eq('\red0\green0\blue0;')

    expect do
      described_class.new(256, 0, 0)
    end.to raise_error(RTF::RTFError)

    expect do
      described_class.new(0, 1000, 0)
    end.to raise_error(RTF::RTFError)

    expect do
      described_class.new(0, 0, -300)
    end.to raise_error(RTF::RTFError)

    expect do
      described_class.new('La la la', 0, 0)
    end.to raise_error(RTF::RTFError)

    expect do
      described_class.new(0, {}, 0)
    end.to raise_error(RTF::RTFError)

    expect do
      described_class.new(0, 0, [])
    end.to raise_error(RTF::RTFError)
  end
end
