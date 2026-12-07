
# RTF::Information class unit test class.
RSpec.describe RTF::TableRowNode do
   before do
      @table = RTF::TableNode.new(nil, 3, 3, 100, 100, 100)
   end

   it 'test_basics' do
      rows = []
      rows.push(RTF::TableRowNode.new(@table, 10))
      rows.push(RTF::TableRowNode.new(@table, 3, 100, 200, 300))

      expect(rows[0].size).to eq(10)
      expect(rows[1].size).to eq(3)

      expect(rows[0][0].width).to eq(RTF::TableCellNode::DEFAULT_WIDTH)
      expect(rows[0][1].width).to eq(RTF::TableCellNode::DEFAULT_WIDTH)
      expect(rows[0][2].width).to eq(RTF::TableCellNode::DEFAULT_WIDTH)
      expect(rows[0][3].width).to eq(RTF::TableCellNode::DEFAULT_WIDTH)
      expect(rows[0][4].width).to eq(RTF::TableCellNode::DEFAULT_WIDTH)
      expect(rows[0][5].width).to eq(RTF::TableCellNode::DEFAULT_WIDTH)
      expect(rows[0][6].width).to eq(RTF::TableCellNode::DEFAULT_WIDTH)
      expect(rows[0][7].width).to eq(RTF::TableCellNode::DEFAULT_WIDTH)
      expect(rows[0][8].width).to eq(RTF::TableCellNode::DEFAULT_WIDTH)
      expect(rows[0][9].width).to eq(RTF::TableCellNode::DEFAULT_WIDTH)
      expect(rows[1][0].width).to eq(100)
      expect(rows[1][1].width).to eq(200)
      expect(rows[1][2].width).to eq(300)

      expect(rows[0][1].border_widths).to eq([0, 0, 0, 0])
      rows[0].border_width = 10
      expect(rows[0][1].border_widths).to eq([10, 10, 10, 10])
   end

   it 'test_exceptions' do
      row = RTF::TableRowNode.new(@table, 1)
      expect do
         row.parent = nil
      end.to raise_error(RTF::RTFError)
   end

   it 'test_rtf_generation' do
      rows = []
      rows.push(RTF::TableRowNode.new(@table, 3, 50, 50, 50))
      rows.push(RTF::TableRowNode.new(@table, 1, 134))
      rows[1].border_width = 5
      expect(rows[0].to_rtf).to eq("\\trowd\\tgraph100\n\\cellx50\n\\cellx100\n"\
                               "\\cellx150\n\\pard\\intbl\n\n\\cell\n"\
                               "\\pard\\intbl\n\n\\cell\n"\
                               "\\pard\\intbl\n\n\\cell\n\\row")
      expect(rows[1].to_rtf).to eq("\\trowd\\tgraph100\n"\
                               "\\clbrdrt\\brdrw5\\brdrs\\clbrdrl\\brdrw5\\brdrs"\
                               "\\clbrdrb\\brdrw5\\brdrs\\clbrdrr\\brdrw5\\brdrs"\
                               "\\cellx134\n\\pard\\intbl\n\n\\cell\n\\row")
   end
end
