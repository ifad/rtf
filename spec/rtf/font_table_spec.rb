# frozen_string_literal: true

RSpec.describe RTF::FontTable do
  let(:fonts) do
    [RTF::Font.new(RTF::Font::MODERN, 'Courier New'),
     RTF::Font.new(RTF::Font::ROMAN, 'Arial'),
     RTF::Font.new(RTF::Font::SWISS, 'Tahoma'),
     RTF::Font.new(RTF::Font::NIL, 'La La La')]
  end

  it 'stores unique fonts and renders the font table' do
    tables = []
    tables.push(described_class.new)
    tables.push(described_class.new(fonts[0], fonts[2]))
    tables.push(described_class.new(*fonts))
    tables.push(described_class.new(fonts[0], fonts[2], fonts[0]))

    expect(tables[0].size).to eq(0)
    expect(tables[1].size).to eq(2)
    expect(tables[2].size).to eq(4)
    expect(tables[3].size).to eq(2)

    expect(tables[0][2]).to be_nil
    expect(tables[1][1]).to eq(fonts[2])
    expect(tables[2][3]).to eq(fonts[3])
    expect(tables[3][2]).to be_nil

    expect(tables[0].index(fonts[0])).to be_nil
    expect(tables[1].index(fonts[2])).to eq(1)
    expect(tables[2].index(fonts[2])).to eq(2)
    expect(tables[3].index(fonts[1])).to be_nil

    tables[0].add(fonts[0])
    expect(tables[0].size).to eq(1)
    expect(tables[0].index(fonts[0])).to eq(0)

    tables[0] << fonts[1]
    expect(tables[0].size).to eq(2)
    expect(tables[0].index(fonts[1])).to eq(1)

    tables[0].add(fonts[0])
    expect(tables[0].size).to eq(2)
    expect([tables[0][0], tables[0][1]]).to eq([fonts[0], fonts[1]])

    tables[0] << fonts[1]
    expect(tables[0].size).to eq(2)
    expect([tables[0][0], tables[0][1]]).to eq([fonts[0], fonts[1]])

    flags = [false, false, false, false]
    tables[2].each do |font|
      flags[fonts.index(font)] = true unless fonts.index(font).nil?
    end
    expect(flags.index(false)).to be_nil

    expect(tables[0].to_s).to eq("Font Table (2 fonts)\n   " \
                                 "Family: modern, Name: Courier New\n   " \
                                 'Family: roman, Name: Arial')
    expect(tables[1].to_s(6)).to eq("      Font Table (2 fonts)\n         " \
                                    "Family: modern, Name: Courier New\n         " \
                                    'Family: swiss, Name: Tahoma')
    expect(tables[2].to_s(3)).to eq("   Font Table (4 fonts)\n      " \
                                    "Family: modern, Name: Courier New\n      " \
                                    "Family: roman, Name: Arial\n      " \
                                    "Family: swiss, Name: Tahoma\n      " \
                                    'Family: nil, Name: La La La')
    expect(tables[3].to_s(-10)).to eq("Font Table (2 fonts)\n   " \
                                      "Family: modern, Name: Courier New\n   " \
                                      'Family: swiss, Name: Tahoma')

    expect(tables[0].to_rtf).to eq("{\\fonttbl\n" \
                                   "{\\f0\\fmodern Courier New;}\n" \
                                   "{\\f1\\froman Arial;}\n" \
                                   '}')
    expect(tables[1].to_rtf(4)).to eq("    {\\fonttbl\n    " \
                                      "{\\f0\\fmodern Courier New;}\n    " \
                                      "{\\f1\\fswiss Tahoma;}\n    " \
                                      '}')
    expect(tables[2].to_rtf(2)).to eq("  {\\fonttbl\n  " \
                                      "{\\f0\\fmodern Courier New;}\n  " \
                                      "{\\f1\\froman Arial;}\n  " \
                                      "{\\f2\\fswiss Tahoma;}\n  " \
                                      "{\\f3\\fnil La La La;}\n  " \
                                      '}')
    expect(tables[3].to_rtf(-6)).to eq("{\\fonttbl\n" \
                                       "{\\f0\\fmodern Courier New;}\n" \
                                       "{\\f1\\fswiss Tahoma;}\n" \
                                       '}')
  end

  it 'ignores objects that are not fonts' do
    table = described_class.new('Arial', nil)
    table.add(:courier)

    expect(table.size).to eq(0)
  end

  it 'returns an enumerator from each without a block' do
    expect(described_class.new(*fonts).each.to_a).to eq(fonts)
  end
end
