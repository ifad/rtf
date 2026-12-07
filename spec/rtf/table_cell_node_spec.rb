# frozen_string_literal: true

RSpec.describe RTF::TableCellNode do
  let(:table) { RTF::TableNode.new(nil, 3, 3, 100, 100, 100) }
  let(:row) { RTF::TableRowNode.new(table, 3, 100) }

  it 'stores width, borders and shading' do
    cells = []
    cells.push(described_class.new(row))
    cells.push(described_class.new(row, 1000))
    cells.push(described_class.new(row, 250, nil, 5, 10, 15, 20))

    expect(cells[0].parent).to eq(row)
    expect(cells[0].width).to eq(RTF::TableCellNode::DEFAULT_WIDTH)
    expect(cells[0].top_border_width).to eq(0)
    expect(cells[0].right_border_width).to eq(0)
    expect(cells[0].bottom_border_width).to eq(0)
    expect(cells[0].left_border_width).to eq(0)

    expect(cells[1].parent).to eq(row)
    expect(cells[1].width).to eq(1000)
    expect(cells[1].top_border_width).to eq(0)
    expect(cells[1].right_border_width).to eq(0)
    expect(cells[1].bottom_border_width).to eq(0)
    expect(cells[1].left_border_width).to eq(0)

    expect(cells[2].parent).to eq(row)
    expect(cells[2].width).to eq(250)
    expect(cells[2].top_border_width).to eq(5)
    expect(cells[2].right_border_width).to eq(10)
    expect(cells[2].bottom_border_width).to eq(15)
    expect(cells[2].left_border_width).to eq(20)

    cells[0].top_border_width    = 25
    cells[0].bottom_border_width = 1
    cells[0].left_border_width   = 89
    cells[0].right_border_width  = 57

    expect(cells[0].top_border_width).to eq(25)
    expect(cells[0].right_border_width).to eq(57)
    expect(cells[0].bottom_border_width).to eq(1)
    expect(cells[0].left_border_width).to eq(89)

    cells[0].top_border_width    = 0
    cells[0].bottom_border_width = nil
    cells[0].left_border_width   = -5
    cells[0].right_border_width  = -1000

    expect(cells[0].top_border_width).to eq(0)
    expect(cells[0].right_border_width).to eq(0)
    expect(cells[0].bottom_border_width).to eq(0)
    expect(cells[0].left_border_width).to eq(0)

    expect(cells[2].border_widths).to eq([5, 10, 15, 20])
  end

  it 'rejects paragraphs, nested tables and a new parent' do
    expect do
      row[0].paragraph
    end.to raise_error(RTF::RTFError)

    expect do
      row[0].parent = nil
    end.to raise_error(RTF::RTFError)

    expect do
      row[0].table(1, 1)
    end.to raise_error(RTF::RTFError)
  end

  it 'renders the cell' do
    cells = []
    cells.push(described_class.new(row))
    cells.push(described_class.new(row))
    cells[1] << 'Added text.'

    expect(cells[0].to_rtf).to eq("\\pard\\intbl\n\n\\cell")
    expect(cells[1].to_rtf).to eq("\\pard\\intbl\nAdded text.\n\\cell")
  end

  it 'accepts only paragraph styles' do
    expect { described_class.new(row, 100, RTF::CharacterStyle.new) }.to raise_error(RTF::RTFError)

    cell = described_class.new(row)
    expect { cell.style = RTF::CharacterStyle.new }.to raise_error(RTF::RTFError)

    style = RTF::ParagraphStyle.new
    cell.style = style
    expect(cell.style).to eq(style)

    cell.style = nil
    expect(cell.style).to be_nil
  end

  it 'switches borders off when given nil widths' do
    cell = described_class.new(row, 100, nil, 10, 10, 10, 10)

    cell.top_border_width = nil
    cell.right_border_width = nil
    cell.bottom_border_width = nil
    cell.left_border_width = nil
    expect(cell.border_widths).to eq([0, 0, 0, 0])

    cell.border_width = 10
    cell.border_width = nil
    expect(cell.border_widths).to eq([0, 0, 0, 0])
  end

  it 'renders a styled cell on one line when not split' do
    style = RTF::ParagraphStyle.new
    style.justification = RTF::ParagraphStyle::CENTER_JUSTIFY
    cell = described_class.new(row, 100, style)
    cell.split = false
    cell << 'a'
    cell.line_break

    expect(cell.to_rtf).to eq("\\pard\\intbl\\qc \na\n{\\line} \\cell")
  end
end
