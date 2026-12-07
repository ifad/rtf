# frozen_string_literal: true

RSpec.describe RTF::Converters::HTML do
  # The RTF of the document body, without the header tables.
  def body(html)
    described_class.new(html).to_rtf_document.map(&:to_rtf).join("\n")
  end

  describe '.new' do
    it 'raises a TypeError for HTML that is not a String' do
      expect { described_class.new(nil) }.to raise_error(TypeError, 'HTML must be a String, not NilClass')
    end

    it 'raises an RTFError for HTML that libxml2 cannot parse to the end' do
      html = "<p>before</p>#{'<div>' * 256}deep#{'</div>' * 256}<p>after</p>"

      expect { described_class.new(html) }
        .to raise_error(RTF::RTFError, /\AUnable to parse the HTML: .*Excessive depth in document/)
    end

    it 'converts malformed HTML that libxml2 can repair' do
      expect(body('<p>a <b>bold</p></div><p class="x" class=y>&nope; b'))
        .to eq("{\\pard\na \n{\\b\nbold\n}\n\\par}\n{\\pard\n&nope; b\n\\par}")
    end
  end

  describe '#to_rtf' do
    it 'renders a complete RTF document' do
      rtf = described_class.new('<p>Hello</p>').to_rtf

      expect(rtf).to start_with('{\rtf1\ansi\deff0')
      expect(rtf).to include('{\\f0\\froman Times New Roman;}')
      expect(rtf).to end_with("{\\pard\nHello\n\\par}\n}")
    end

    it 'uses a monospace default font when asked to' do
      rtf = described_class.new('<p>Hello</p>').to_rtf(font: :monospace)

      expect(rtf).to include('{\\f0\\fmodern Courier New;}')
    end

    it 'raises an error for an unknown font' do
      expect { described_class.new('<p>Hello</p>').to_rtf(font: :fantasy) }
        .to raise_error(ArgumentError, 'Unknown font: :fantasy')
    end
  end

  describe 'block elements' do
    it 'renders paragraphs, divs and blockquotes as paragraphs' do
      expect(body('<p>p</p><div>d</div><blockquote>q</blockquote>'))
        .to eq("{\\pard\np\n\\par}\n{\\pard\nd\n\\par}\n{\\pard\nq\n\\par}")
    end

    it 'renders h1 to h4 as bold text of decreasing size followed by a line break' do
      expect(body('<h1>One</h1>')).to eq("{\\b\\fs44\nOne\n}\n{\\line}")
      expect(body('<h2>Two</h2>')).to eq("{\\b\\fs36\nTwo\n}\n{\\line}")
      expect(body('<h3>Three</h3>')).to eq("{\\b\\fs28\nThree\n}\n{\\line}")
      expect(body('<h4>Four</h4>')).to eq("{\\b\\fs22\nFour\n}\n{\\line}")
    end

    it 'renders line breaks' do
      expect(body('<p>one<br>two</p>')).to eq("{\\pard\none\n{\\line}\ntwo\n\\par}")
    end

    it 'drops empty paragraphs, headings and lists' do
      html = "<p>a</p><p></p><p> \n</p><div></div><div> </div><blockquote></blockquote><h2></h2><ul></ul><ol> </ol><p>b</p>"

      expect(body(html)).to eq("{\\pard\na\n\\par}\n{\\pard\nb\n\\par}")
    end

    it 'keeps an empty list item, which shows its bullet' do
      expect(body('<ul><li></li></ul>')).to include("{\\listtext\t\\uc0\\u8226\t}\\")
    end

    it 'keeps paragraphs holding a non-breaking space' do
      expect(body('<p>&nbsp;</p>')).to eq("{\\pard\n\\u160\\'3f\n\\par}")
    end

    it 'renders a div wrapping a single div as one paragraph' do
      html = %(<div class="trix-content">\n  <div>Hello<br>world</div>\n</div>)

      expect(body(html)).to eq("\n{\\pard\nHello\n{\\line}\nworld\n\\par}\n")
    end

    it 'keeps the paragraph of a div around more than a div, and of a blockquote around a div' do
      expect(body('<div>a<div>b</div></div>')).to eq("{\\pard\na\n{\\pard\nb\n\\par}\n\\par}")
      expect(body('<blockquote><div>q</div></blockquote>')).to eq("{\\pard\n{\\pard\nq\n\\par}\n\\par}")
    end

    it 'renders center as a paragraph, and dir and menu as bulleted lists, as Tidy did' do
      expect(body('<center>c</center>')).to eq(body('<div>c</div>'))
      expect(body('<dir><li>a</li><li>b</li></dir><menu><li>c</li></menu>'))
        .to eq(body('<ul><li>a</li><li>b</li></ul><ul><li>c</li></ul>'))
    end

    it 'renders the text of the elements it does not support' do
      expect(body('<p>a <font color="red">red</font> <small>small </small>b</p>'))
        .to eq("{\\pard\na red small b\n\\par}")
    end

    it 'leaves out scripts and styles' do
      expect(body('<p>text</p><script>alert(1)</script><style>p { color: red }</style>'))
        .to eq("{\\pard\ntext\n\\par}")
    end
  end

  describe 'inline elements' do
    it 'renders b and strong as bold' do
      expect(body('<b>b</b><strong>s</strong>')).to eq("{\\b\nb\n}\n{\\b\ns\n}")
    end

    it 'renders i, em and cite as italic' do
      expect(body('<i>i</i><em>e</em><cite>c</cite>')).to eq("{\\i\ni\n}\n{\\i\ne\n}\n{\\i\nc\n}")
    end

    it 'renders u as underlined' do
      expect(body('<u>u</u>')).to eq("{\\ul\nu\n}")
    end

    it 'renders del, s and strike as struck through' do
      expect(body('<del>d</del><s>s</s><strike>t</strike>'))
        .to eq("{\\strike\nd\n}\n{\\strike\ns\n}\n{\\strike\nt\n}")
    end

    it 'renders sup as superscript and sub as subscript' do
      expect(body('<p>x<sup>2</sup> H<sub>2</sub>O</p>'))
        .to eq("{\\pard\nx\n{\\super\n2\n}\n H\n{\\sub\n2\n}\nO\n\\par}")
    end

    it 'renders the content of spans' do
      expect(body('<p><span>s</span></p>')).to eq("{\\pard\ns\n\\par}")
    end

    it 'renders code in a monospace font' do
      document = described_class.new('<code>x = 1</code>').to_rtf_document

      expect(document.map(&:to_rtf)).to eq(["{\\f1\nx = 1\n}"])
      expect(document.fonts[1]).to eq(RTF::Font.new(RTF::Font::MODERN, 'Courier New'))
    end

    it 'renders links as hyperlink fields' do
      expect(body('<a href="https://example.com/?a=1">link</a>'))
        .to eq('{\field{\*\fldinst HYPERLINK "https://example.com/?a=1"}{\fldrslt link}}')
    end
  end

  describe 'lists' do
    it 'renders unordered lists with bullets' do
      rtf = body('<ul><li>one</li><li>two</li></ul>')

      expect(rtf).to include("\\ls1\\ilvl0\\cf0\n{\\listtext\t\\uc0\\u8226\t}one\\\n{\\listtext\t\\uc0\\u8226\t}two\\\n")
    end

    it 'renders ordered lists with numbers' do
      rtf = body('<ol><li>one</li><li>two</li></ol>')

      expect(rtf).to include("{\\listtext\t1.\t}one\\\n{\\listtext\t2.\t}two\\\n")
    end

    it 'prints no backslash after a list nested in a list item' do
      rtf = described_class.new('<ul><li>a<ul><li>b</li></ul></li><li>c</li></ul>').to_rtf

      # Two backslashes in a row are an escaped, printed backslash.
      expect(rtf).not_to include('\\\\')
    end

    it 'renders a list item outside a list as a bulleted list' do
      expect(body('<li>one</li>')).to eq(body('<ul><li>one</li></ul>'))
      expect(body('<div><li>two</li></div>')).to eq(body('<div><ul><li>two</li></ul></div>'))
    end

    it 'renders the lists nested beyond the ninth level at the ninth level' do
      rtf = body("#{'<ul>' * 10}<li>deep</li>#{'</ul>' * 10}")

      expect(rtf).to include("\\ls1\\ilvl8\\cf0\n{\\listtext\t\\uc0\\u8226\t}deep\\")
    end

    it 'numbers the items after a nested list in sequence' do
      expect(body('<ol><li>a</li><ol><li>b</li></ol><li>c</li></ol>')).to include("{\\listtext\t2.\t}c\\")
    end

    it 'declares every list in the list table' do
      rtf = described_class.new('<ul><li>a</li></ul><ol><li>b</li></ol>').to_rtf

      expect(rtf).to include('{\listoverride\listid1\listoverridecount0\ls1}{\listoverride\listid2\listoverridecount0\ls2}')
    end
  end

  describe 'text' do
    it 'encodes accented letters as Unicode escapes' do
      expect(body('<p>República évaluation Côte</p>'))
        .to eq("{\\pard\nRep\\u250\\'3fblica \\u233\\'3fvaluation C\\u244\\'3fte\n\\par}")
    end

    it 'renders Côte d’Ivoire without mojibake' do
      rtf = described_class.new(%(<html><head><meta charset="UTF-8"></head><body><p>Côte d’Ivoire</p></body></html>)).to_rtf

      expect(rtf).to include("C\\u244\\'3fte d\\u8217\\'3fIvoire")
      # Ã and â are what UTF-8 bytes of ô and ’ become when read as Latin-1.
      expect(rtf).not_to include('\u195')
      expect(rtf).not_to include('\u226')
    end

    it 'replaces invalid UTF-8 bytes with the replacement character' do
      expect(body("<p>C\xF4te</p><p>next</p>")).to eq("{\\pard\nC\\u65533\\'3fte\n\\par}\n{\\pard\nnext\n\\par}")
    end

    it 'keeps typographic punctuation' do
      expect(body('<p>’ “ ” – —</p>'))
        .to eq("{\\pard\n\\u8217\\'3f \\u8220\\'3f \\u8221\\'3f \\u8211\\'3f \\u8212\\'3f\n\\par}")
    end

    it 'escapes backslashes and braces' do
      expect(body('<p>C:\temp {x}</p>')).to eq("{\\pard\nC:\\\\temp \\{x\\}\n\\par}")
    end

    it 'keeps non-breaking spaces' do
      expect(body('<p>10&nbsp;000</p>')).to eq("{\\pard\n10\\u160\\'3f000\n\\par}")
    end

    it 'collapses whitespace, such as newlines and tabs, into a space' do
      expect(body("<p>one\ntwo\n\nthree   four\tfive\rsix</p>")).to eq("{\\pard\none two three four five six\n\\par}")
    end

    it 'keeps the spaces around inline elements' do
      expect(body('<p>Note: <b>see</b> Annex, <a href="https://example.com">the link</a> and <i>more </i>text.</p>'))
        .to eq("{\\pard\nNote: \n{\\b\nsee\n}\n Annex, \n" \
               "{\\field{\\*\\fldinst HYPERLINK \"https://example.com\"}{\\fldrslt the link}}\n and \n" \
               "{\\i\nmore \n}\ntext.\n\\par}")
    end

    it 'adds no space where the HTML has none' do
      expect(body('<p>Note:<b>see</b>Annex</p>')).to eq("{\\pard\nNote:\n{\\b\nsee\n}\nAnnex\n\\par}")
    end

    it 'trims the whitespace at the start and end of blocks' do
      expect(body("<p>\n  Hello\n</p>\n<h4>\nJohn Doe\n(Italy)\n</h4>\n<p> <b>bold </b></p>"))
        .to eq("{\\pard\nHello\n\\par}\n\n{\\b\\fs22\nJohn Doe (Italy)\n}\n{\\line}\n\n{\\pard\n\n{\\b\nbold\n}\n\\par}")
    end

    it 'drops the whitespace next to every block' do
      %w[blockquote center dir div h1 h2 h3 h4 li menu ol p ul].each do |tag|
        expect(body("a <#{tag}>x</#{tag}> b")).to eq(body("a<#{tag}>x</#{tag}>b")), tag
      end
      expect(body('a <br> b')).to eq(body('a<br>b'))
    end
  end

  describe 'Helpers.style' do
    it 'returns a plain style for elements other than headings' do
      expect(described_class::Helpers.style(:p).prefix(nil, nil)).to be_nil
    end
  end
end
