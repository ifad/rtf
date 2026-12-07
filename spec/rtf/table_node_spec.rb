# frozen_string_literal: true

RSpec.describe RTF::TableNode do
  let(:document) { RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Times New Roman')) }
  let(:colours) do
    [RTF::Colour.new(200, 200, 200),
     RTF::Colour.new(200, 0, 0),
     RTF::Colour.new(0, 200, 0),
     RTF::Colour.new(0, 0, 200)]
  end

  it 'is created with rows, columns and widths' do
    table = described_class.new(document, 3, 5, 10, 20, 30, 40, 50)

    expect(table.rows).to eq(3)
    expect(table.columns).to eq(5)
    expect(table.size).to eq(3)
    expect(table.cell_margin).to eq(100)
  end

  it 'changes the cell margin' do
    table = described_class.new(document, 3, 3)

    table.cell_margin = 250
    expect(table.cell_margin).to eq(250)
  end

  it 'shades rows, columns and selected cells' do
    table = described_class.new(document, 3, 3)

    table.row_shading_colour(1, colours[0])
    expect(table[0][0].shading_colour).to be_nil
    expect(table[0][1].shading_colour).to be_nil
    expect(table[0][2].shading_colour).to be_nil
    expect(table[1][0].shading_colour).to eq(colours[0])
    expect(table[1][1].shading_colour).to eq(colours[0])
    expect(table[1][2].shading_colour).to eq(colours[0])
    expect(table[2][0].shading_colour).to be_nil
    expect(table[2][1].shading_colour).to be_nil
    expect(table[2][2].shading_colour).to be_nil

    table.column_shading_colour(2, colours[1])
    expect(table[0][0].shading_colour).to be_nil
    expect(table[0][1].shading_colour).to be_nil
    expect(table[0][2].shading_colour).to eq(colours[1])
    expect(table[1][0].shading_colour).to eq(colours[0])
    expect(table[1][1].shading_colour).to eq(colours[0])
    expect(table[1][2].shading_colour).to eq(colours[1])
    expect(table[2][0].shading_colour).to be_nil
    expect(table[2][1].shading_colour).to be_nil
    expect(table[2][2].shading_colour).to eq(colours[1])

    table.shading_colour(colours[2]) { |_cell, x, y| x == y }
    expect(table[0][0].shading_colour).to eq(colours[2])
    expect(table[0][1].shading_colour).to be_nil
    expect(table[0][2].shading_colour).to eq(colours[1])
    expect(table[1][0].shading_colour).to eq(colours[0])
    expect(table[1][1].shading_colour).to eq(colours[2])
    expect(table[1][2].shading_colour).to eq(colours[1])
    expect(table[2][0].shading_colour).to be_nil
    expect(table[2][1].shading_colour).to be_nil
    expect(table[2][2].shading_colour).to eq(colours[2])
  end

  it 'sets the border width of every cell' do
    table = described_class.new(document, 2, 2)

    table.border_width = 5
    expect(table[0][0].border_widths).to eq([5, 5, 5, 5])
    expect(table[0][1].border_widths).to eq([5, 5, 5, 5])
    expect(table[1][0].border_widths).to eq([5, 5, 5, 5])
    expect(table[1][1].border_widths).to eq([5, 5, 5, 5])

    table.border_width = 0
    expect(table[0][0].border_widths).to eq([0, 0, 0, 0])
    expect(table[0][1].border_widths).to eq([0, 0, 0, 0])
    expect(table[1][0].border_widths).to eq([0, 0, 0, 0])
    expect(table[1][1].border_widths).to eq([0, 0, 0, 0])
  end

  it 'ignores shading for rows and columns that do not exist' do
    table = described_class.new(document, 1, 1)

    table.row_shading_colour(5, colours[0])
    table.column_shading_colour(5, colours[0])

    expect(table[0][0].shading_colour).to be_nil
  end

  it 'shades no cell without a block' do
    table = described_class.new(document, 1, 1)

    table.shading_colour(colours[0])

    expect(table[0][0].shading_colour).to be_nil
  end

  it 'cannot have nodes added to it' do
    table = described_class.new(document, 1, 1)

    expect { table.store(RTF::TextNode.new(table, 'text')) }.to raise_error(RTF::RTFError)
  end

  it 'renders its rows' do
    table = described_class.new(document, 2, 2, 1000, 2000)
    table[0][0] << 'a'
    table[1][1] << 'd'
    table[0][1].shading_colour = colours[1]

    expect(table.to_rtf).to eq("\\trowd\\tgraph100\n\\cellx1000\n\\clcbpat1\\cellx3000\n" \
                               "\\pard\\intbl\na\n\\cell\n\\pard\\intbl\n\n\\cell\n\\row\n" \
                               "\\trowd\\tgraph100\n\\cellx1000\n\\cellx3000\n" \
                               "\\pard\\intbl\n\n\\cell\n\\pard\\intbl\nd\n\\cell\n\\row")
  end
end
