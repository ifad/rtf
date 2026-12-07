# frozen_string_literal: true

RSpec.describe RTF::ListTable do
  it 'renders nothing without lists' do
    expect(described_class.new.to_rtf).to eq('')
  end

  it 'indents its RTF groups' do
    table = described_class.new
    template = table.new_template
    template.level_for(1)

    expect(table.to_rtf(2)).to start_with('  {\*\listtable{\list').and include('}  {\*\listoverridetable')
    expect(template.to_rtf(2)).to start_with('  {\list\listtemplate1\listhybrid')
  end
end
