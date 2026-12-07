# frozen_string_literal: true

RSpec.describe RTF::Information do
  it 'describes and renders the document information' do
    date = Time.local(1985, 6, 22, 14, 33, 22)
    info = []
    info.push(described_class.new)
    info.push(described_class.new('Title 1'))
    info.push(described_class.new('Title 2', 'Peter Wood'))
    info.push(described_class.new('La la la', '', 'Nowhere Ltd.'))
    info.push(described_class.new('', 'N. O. Body', 'Oobly', 'Joobly'))
    info.push(described_class.new('Title 5', 'J. Bloggs', '', '', date))
    info.push(described_class.new('Title 6', 'J. Bloggs', '', '', '1985-06-22 14:33:22 GMT'))

    expect(info[0].title).to be_nil
    expect(info[0].author).to be_nil
    expect(info[0].company).to be_nil
    expect(info[0].comments).to be_nil

    expect(info[1].title).to eq('Title 1')
    expect(info[1].author).to be_nil
    expect(info[1].company).to be_nil
    expect(info[1].comments).to be_nil

    expect(info[2].title).to eq('Title 2')
    expect(info[2].author).to eq('Peter Wood')
    expect(info[2].company).to be_nil
    expect(info[2].comments).to be_nil

    expect(info[3].title).to eq('La la la')
    expect(info[3].author).to eq('')
    expect(info[3].company).to eq('Nowhere Ltd.')
    expect(info[3].comments).to be_nil

    expect(info[4].title).to eq('')
    expect(info[4].author).to eq('N. O. Body')
    expect(info[4].company).to eq('Oobly')
    expect(info[4].comments).to eq('Joobly')

    expect(info[5].title).to eq('Title 5')
    expect(info[5].author).to eq('J. Bloggs')
    expect(info[5].company).to eq('')
    expect(info[5].comments).to eq('')
    expect(info[5].created).to eq(date)

    expect(info[6].title).to eq('Title 6')
    expect(info[6].author).to eq('J. Bloggs')
    expect(info[6].company).to eq('')
    expect(info[6].comments).to eq('')
    expect(info[6].created).to eq(date)

    info[6].title = 'Alternative Title'
    expect(info[6].title).to eq('Alternative Title')

    info[6].author = 'A. Person'
    expect(info[6].author).to eq('A. Person')

    info[6].company = nil
    expect(info[6].company).to be_nil

    info[6].comments = 'New information comment text.'
    expect(info[6].comments).to eq('New information comment text.')

    date = Time.now
    info[6].created = date
    expect(info[6].created).to eq(date)

    date = Time.local(1985, 6, 22, 14, 33, 22)
    info[6].created = '1985-06-22 14:33:22 GMT'
    expect(info[6].created).to eq(date)

    expect(info[0].to_s(2)).to eq("  Information\n     Created:  " \
                                  "#{info[0].created}")
    expect(info[1].to_s(4)).to eq("    Information\n       Title:    Title 1\n       " \
                                  "Created:  #{info[1].created}")
    expect(info[2].to_s(-10)).to eq("Information\n   Title:    Title 2\n   " \
                                    "Author:   Peter Wood\n   Created:  " \
                                    "#{info[2].created}")
    expect(info[3].to_s).to eq("Information\n   Title:    La la la\n   " \
                               "Author:   \n   Company:  Nowhere Ltd.\n   " \
                               "Created:  #{info[3].created}")
    expect(info[4].to_s).to eq("Information\n   Title:    \n   Author:   " \
                               "N. O. Body\n   Company:  Oobly\n   Comments: " \
                               "Joobly\n   Created:  #{info[4].created}")
    expect(info[5].to_s).to eq("Information\n   Title:    Title 5\n   Author:   " \
                               "J. Bloggs\n   Company:  \n   Comments: \n   " \
                               "Created:  #{date}")
    expect(info[6].to_s).to eq("Information\n   Title:    Alternative Title" \
                               "\n   Author:   A. Person\n   Comments: New " \
                               "information comment text.\n   Created:  #{date}")

    expect(info[0].to_rtf(3)).to eq("   {\\info\n   #{to_rtf(info[0].created)}" \
                                    "\n   }")
    expect(info[1].to_rtf(6)).to eq("      {\\info\n      {\\title Title 1}\n      " \
                                    "#{to_rtf(info[1].created)}\n      }")
    expect(info[2].to_rtf(-5)).to eq("{\\info\n{\\title Title 2}\n" \
                                     "{\\author Peter Wood}\n" \
                                     "#{to_rtf(info[2].created)}\n}")
    expect(info[3].to_rtf).to eq("{\\info\n{\\title La la la}\n" \
                                 "{\\author }\n" \
                                 "{\\company Nowhere Ltd.}\n" \
                                 "#{to_rtf(info[3].created)}\n}")
    expect(info[4].to_rtf).to eq("{\\info\n{\\title }\n" \
                                 "{\\author N. O. Body}\n" \
                                 "{\\company Oobly}\n" \
                                 "{\\doccomm Joobly}\n" \
                                 "#{to_rtf(info[4].created)}\n}")
    expect(info[5].to_rtf(3)).to eq("   {\\info\n   {\\title Title 5}\n   " \
                                    "{\\author J. Bloggs}\n   " \
                                    "{\\company }\n   " \
                                    "{\\doccomm }\n   " \
                                    "#{to_rtf(date)}\n   }")
    expect(info[6].to_rtf).to eq("{\\info\n{\\title Alternative Title}\n" \
                                 "{\\author A. Person}\n" \
                                 "{\\doccomm New information comment text.}\n" \
                                 "#{to_rtf(date)}\n}")
  end

  it 'escapes the text as RTF' do
    info = described_class.new('Côte d’Ivoire', 'C:\temp', '{Acme}', '\par')

    expect(info.to_rtf).to start_with("{\\info\n{\\title C\\u244\\'3fte d\\u8217\\'3fIvoire}\n" \
                                      "{\\author C:\\\\temp}\n" \
                                      "{\\company \\{Acme\\}}\n" \
                                      "{\\doccomm \\\\par}\n")
  end

  it 'raises an RTFError for a creation date it cannot parse' do
    info = described_class.new

    expect { info.created = 'not a date' }.to raise_error(RTF::RTFError)
    expect { info.created = '2024-13-01' }.to raise_error(RTF::RTFError)
    expect { info.created = "#{'1' * 129} 2024-01-01" }.to raise_error(RTF::RTFError)
  end

  def to_rtf(time)
    text = StringIO.new
    text << "{\\createim\\yr#{time.year}"
    text << "\\mo#{time.month}\\dy#{time.day}"
    text << "\\hr#{time.hour}\\min#{time.min}}"
    text.string
  end
end
