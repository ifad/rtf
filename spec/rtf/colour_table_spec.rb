# frozen_string_literal: true

RSpec.describe RTF::ColourTable do
  let(:colours) do
    [RTF::Colour.new(0, 0, 0),
     RTF::Colour.new(100, 100, 100),
     RTF::Colour.new(150, 150, 150),
     RTF::Colour.new(200, 200, 200),
     RTF::Colour.new(250, 250, 250)]
  end

  it 'stores unique colours and renders the colour table' do
    tables = []
    tables.push(described_class.new)
    tables.push(described_class.new(colours[0], colours[2]))
    tables.push(described_class.new(*colours))
    tables.push(described_class.new(colours[0], colours[1], colours[0]))

    expect(tables[0].size).to eq(0)
    expect(tables[1].size).to eq(2)
    expect(tables[2].size).to eq(5)
    expect(tables[3].size).to eq(2)

    expect(tables[0][0]).to be_nil
    expect(tables[1][1]).to eq(colours[2])
    expect(tables[2][3]).to eq(colours[3])
    expect(tables[3][5]).to be_nil

    expect(tables[0].index(colours[1])).to be_nil
    expect(tables[1].index(colours[2])).to eq(2)
    expect(tables[2].index(colours[3])).to eq(4)
    expect(tables[3].index(colours[4])).to be_nil

    tables[0].add(colours[0])
    expect(tables[0].size).to eq(1)
    expect(tables[0].index(colours[0])).to eq(1)

    tables[0] << colours[1]
    expect(tables[0].size).to eq(2)
    expect(tables[0].index(colours[1])).to eq(2)

    tables[0].add(colours[1])
    expect(tables[0].size).to eq(2)
    expect([tables[0][0], tables[0][1]]).to eq([colours[0], colours[1]])

    tables[0] << colours[0]
    expect(tables[0].size).to eq(2)
    expect([tables[0][0], tables[0][1]]).to eq([colours[0], colours[1]])

    flags = [false, false, false, false, false]
    tables[2].each do |colour|
      flags[colours.index(colour)] = true unless colours.index(colour).nil?
    end
    expect(flags.index(false)).to be_nil

    expect(tables[0].to_s(2)).to eq("  Colour Table (2 colours)\n     " \
                                    "Colour (0/0/0)\n     " \
                                    'Colour (100/100/100)')
    expect(tables[1].to_s(4)).to eq("    Colour Table (2 colours)\n       " \
                                    "Colour (0/0/0)\n       " \
                                    'Colour (150/150/150)')
    expect(tables[2].to_s(-6)).to eq("Colour Table (5 colours)\n   " \
                                     "Colour (0/0/0)\n   " \
                                     "Colour (100/100/100)\n   " \
                                     "Colour (150/150/150)\n   " \
                                     "Colour (200/200/200)\n   " \
                                     'Colour (250/250/250)')
    expect(tables[3].to_s).to eq("Colour Table (2 colours)\n   " \
                                 "Colour (0/0/0)\n   " \
                                 'Colour (100/100/100)')

    expect(tables[0].to_rtf(3)).to eq("   {\\colortbl\n   ;\n   " \
                                      "\\red0\\green0\\blue0;\n   " \
                                      "\\red100\\green100\\blue100;\n   " \
                                      '}')
    expect(tables[1].to_rtf(6)).to eq("      {\\colortbl\n      ;\n      " \
                                      "\\red0\\green0\\blue0;\n      " \
                                      "\\red150\\green150\\blue150;\n      " \
                                      '}')
    expect(tables[2].to_rtf(-9)).to eq("{\\colortbl\n;\n" \
                                       "\\red0\\green0\\blue0;\n" \
                                       "\\red100\\green100\\blue100;\n" \
                                       "\\red150\\green150\\blue150;\n" \
                                       "\\red200\\green200\\blue200;\n" \
                                       "\\red250\\green250\\blue250;\n" \
                                       '}')
    expect(tables[3].to_rtf).to eq("{\\colortbl\n;\n" \
                                   "\\red0\\green0\\blue0;\n" \
                                   "\\red100\\green100\\blue100;\n" \
                                   '}')
  end

  it 'returns an enumerator from each without a block' do
    expect(described_class.new(*colours).each.to_a).to eq(colours)
  end
end
