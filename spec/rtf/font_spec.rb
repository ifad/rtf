# frozen_string_literal: true

RSpec.describe RTF::Font do
  it 'compares, describes and renders fonts and rejects unknown families' do
    fonts = []
    fonts.push(described_class.new(RTF::Font::MODERN, 'Courier New'))
    fonts.push(described_class.new(RTF::Font::ROMAN, 'Arial'))
    fonts.push(described_class.new(RTF::Font::SWISS, 'Tahoma'))
    fonts.push(described_class.new(RTF::Font::NIL, 'La La La'))

    expect(fonts[0]).to eq(described_class.new(RTF::Font::MODERN, 'Courier New'))
    expect(fonts[0]).not_to eq(fonts[1])
    expect(fonts[1]).not_to eq('a string of text')
    expect(fonts[2]).to eq(described_class.new(RTF::Font::SWISS, 'Tahoma'))

    expect(fonts[0].family).to eq(RTF::Font::MODERN)
    expect(fonts[1].family).to eq(RTF::Font::ROMAN)
    expect(fonts[2].family).to eq(RTF::Font::SWISS)
    expect(fonts[3].family).to eq(RTF::Font::NIL)

    expect(fonts[0].name).to eq('Courier New')
    expect(fonts[1].name).to eq('Arial')
    expect(fonts[2].name).to eq('Tahoma')
    expect(fonts[3].name).to eq('La La La')

    expect(fonts[0].to_s).to eq('Family: modern, Name: Courier New')
    expect(fonts[1].to_s(3)).to eq('   Family: roman, Name: Arial')
    expect(fonts[2].to_s(6)).to eq('      Family: swiss, Name: Tahoma')
    expect(fonts[3].to_s(-1)).to eq('Family: nil, Name: La La La')

    expect(fonts[0].to_rtf).to eq('\fmodern Courier New;')
    expect(fonts[1].to_rtf(2)).to eq('  \froman Arial;')
    expect(fonts[2].to_rtf(4)).to eq('    \fswiss Tahoma;')
    expect(fonts[3].to_rtf(-6)).to eq('\fnil La La La;')

    expect do
      described_class.new(12_345, 'Ningy')
    end.to raise_error(RTF::RTFError)
  end

  it 'differs from a font of another name or family' do
    font = described_class.new(RTF::Font::ROMAN, 'Arial')

    expect(font).not_to eq(described_class.new(RTF::Font::ROMAN, 'Times New Roman'))
    expect(font).not_to eq(described_class.new(RTF::Font::SWISS, 'Arial'))
  end
end
