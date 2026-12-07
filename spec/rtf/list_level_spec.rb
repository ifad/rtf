# frozen_string_literal: true

RSpec.describe RTF::ListLevel do
  let(:template) { RTF::ListTemplate.new(1) }
  let(:marker) { RTF::ListTemplate::Markers[:disc] }

  it 'rejects markers that are not list markers' do
    expect { described_class.new(template, :disc, 1) }.to raise_error(RTF::RTFError, 'Invalid marker :disc')
  end

  it 'rejects levels outside 1 to 9' do
    expect { described_class.new(template, marker, 10) }.to raise_error(RTF::RTFError, 'Invalid list level: 10')
  end

  it 'moves the first tab stops right at each level' do
    expect(described_class.new(template, marker, 1).tabs.first(3)).to eq([220, 720, 1133])
    expect(described_class.new(template, marker, 4).tabs.first(3)).to eq([2380, 2880, 3401])
  end

  it 'renders a numbered level' do
    level = described_class.new(template, RTF::ListTemplate::Markers[:decimal], 2)

    expect(level.to_rtf).to eq('{\\listlevel\\levelstartat1\\levelnfc0\\levelnfcn0\\leveljc0\\leveljcn0' \
                               '\\levelfollow0\\levelindent0\\levelspace360{\\*\\levelmarker \\{decimal\\}.}' \
                               "{\\leveltext\\leveltemplateid12\\'02\\'00. ;}{\\levelnumbers;}\\fi-360\\li1440\\lin1440}\n")
  end

  it 'indents its RTF group' do
    expect(described_class.new(template, marker, 1).to_rtf(2)).to start_with('  {\listlevel\levelstartat1')
  end
end
