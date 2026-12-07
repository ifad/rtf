
# RTF::Information class unit test class.
RSpec.describe RTF::TableNode do
   before do
      @document = RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Times New Roman'))
      @colours  = []

      @colours << RTF::Colour.new(200, 200, 200)
      @colours << RTF::Colour.new(200, 0, 0)
      @colours << RTF::Colour.new(0, 200, 0)
      @colours << RTF::Colour.new(0, 0, 200)
   end

   it 'test_basics' do
      table = RTF::TableNode.new(@document, 3, 5, 10, 20, 30, 40, 50)

      expect(table.rows).to eq(3)
      expect(table.columns).to eq(5)
      expect(table.size).to eq(3)
      expect(table.cell_margin).to eq(100)
   end

   it 'test_mutators' do
      table = RTF::TableNode.new(@document, 3, 3)

      table.cell_margin = 250
      expect(table.cell_margin).to eq(250)
   end

   it 'test_colouring' do
      table = RTF::TableNode.new(@document, 3, 3)

      table.row_shading_colour(1, @colours[0])
      expect(table[0][0].shading_colour).to be_nil
      expect(table[0][1].shading_colour).to be_nil
      expect(table[0][2].shading_colour).to be_nil
      expect(table[1][0].shading_colour).to eq(@colours[0])
      expect(table[1][1].shading_colour).to eq(@colours[0])
      expect(table[1][2].shading_colour).to eq(@colours[0])
      expect(table[2][0].shading_colour).to be_nil
      expect(table[2][1].shading_colour).to be_nil
      expect(table[2][2].shading_colour).to be_nil

      table.column_shading_colour(2, @colours[1])
      expect(table[0][0].shading_colour).to be_nil
      expect(table[0][1].shading_colour).to be_nil
      expect(table[0][2].shading_colour).to eq(@colours[1])
      expect(table[1][0].shading_colour).to eq(@colours[0])
      expect(table[1][1].shading_colour).to eq(@colours[0])
      expect(table[1][2].shading_colour).to eq(@colours[1])
      expect(table[2][0].shading_colour).to be_nil
      expect(table[2][1].shading_colour).to be_nil
      expect(table[2][2].shading_colour).to eq(@colours[1])

      table.shading_colour(@colours[2]) {|cell, x, y| x == y}
      expect(table[0][0].shading_colour).to eq(@colours[2])
      expect(table[0][1].shading_colour).to be_nil
      expect(table[0][2].shading_colour).to eq(@colours[1])
      expect(table[1][0].shading_colour).to eq(@colours[0])
      expect(table[1][1].shading_colour).to eq(@colours[2])
      expect(table[1][2].shading_colour).to eq(@colours[1])
      expect(table[2][0].shading_colour).to be_nil
      expect(table[2][1].shading_colour).to be_nil
      expect(table[2][2].shading_colour).to eq(@colours[2])
   end

   it 'test_border_width' do
      table = RTF::TableNode.new(@document, 2, 2)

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
end
