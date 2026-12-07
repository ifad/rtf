
# RTF::Font class unit test class.
RSpec.describe RTF::Font do
   it 'test_01' do
      fonts = []
      fonts.push(RTF::Font.new(RTF::Font::MODERN, "Courier New"))
      fonts.push(RTF::Font.new(RTF::Font::ROMAN, "Arial"))
      fonts.push(RTF::Font.new(RTF::Font::SWISS, "Tahoma"))
      fonts.push(RTF::Font.new(RTF::Font::NIL, "La La La"))

      expect(fonts[0]).to eq(fonts[0])
      expect(fonts[0]).not_to eq(fonts[1])
      expect(fonts[1]).not_to eq('a string of text')
      expect(fonts[2]).to eq(RTF::Font.new(RTF::Font::SWISS, "Tahoma"))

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
         RTF::Font.new(12345, "Ningy")
      end.to raise_error(RTF::RTFError)
   end
end
