# frozen_string_literal: true

RSpec.describe RTF::RTFError do
  it 'has a default message' do
    expect(described_class.new.message).to eq('No error message available.')
  end

  it 'is raised with its message by fire' do
    expect { described_class.fire('Broken') }.to raise_error(described_class, 'Broken')
  end
end
