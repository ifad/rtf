# frozen_string_literal: true

require 'fileutils'
require 'tmpdir'

RSpec.describe RTF::ImageNode do
  let(:document) { RTF::Document.new(RTF::Font.new(RTF::Font::ROMAN, 'Arial')) }

  it 'reads the image size and has no scaling or cropping' do
    image = described_class.new(document, fixture_file_path('bitmap1.bmp'), 1)

    expect(image.width).to eq(20)
    expect(image.height).to eq(20)
    expect(image.x_scaling).to be_nil
    expect(image.y_scaling).to be_nil
    expect(image.top_crop).to be_nil
    expect(image.right_crop).to be_nil
    expect(image.left_crop).to be_nil
    expect(image.bottom_crop).to be_nil
  end

  it 'changes scaling and cropping' do
    image = described_class.new(document, fixture_file_path('jpeg2.jpg'), 1)

    image.x_scaling = 75
    expect(image.x_scaling).to eq(75)

    image.y_scaling = 60
    expect(image.y_scaling).to eq(60)

    image.top_crop = 100
    expect(image.top_crop).to eq(100)

    image.bottom_crop = 10
    expect(image.bottom_crop).to eq(10)

    image.right_crop = 35
    expect(image.right_crop).to eq(35)

    image.left_crop = 50
    expect(image.left_crop).to eq(50)
  end

  it 'reads the size of BMP, JPEG and PNG images' do
    images = []
    images << described_class.new(document, fixture_file_path('bitmap1.bmp'), 1)
    images << described_class.new(document, fixture_file_path('bitmap2.bmp'), 2)
    images << described_class.new(document, fixture_file_path('jpeg1.jpg'), 3)
    images << described_class.new(document, fixture_file_path('jpeg2.jpg'), 4)
    images << described_class.new(document, fixture_file_path('png1.png'), 5)
    images << described_class.new(document, fixture_file_path('png2.png'), 6)

    expect(images[0].width).to eq(20)
    expect(images[0].height).to eq(20)
    expect(images[1].width).to eq(123)
    expect(images[1].height).to eq(456)
    expect(images[2].width).to eq(20)
    expect(images[2].height).to eq(20)
    expect(images[3].width).to eq(123)
    expect(images[3].height).to eq(456)
    expect(images[4].width).to eq(20)
    expect(images[4].height).to eq(20)
    expect(images[5].width).to eq(123)
    expect(images[5].height).to eq(456)
  end

  it 'renders the image as hexadecimal picture data' do
    image = described_class.new(document, fixture_file_path('png1.png'), 1)
    image.x_scaling   = 100
    image.y_scaling   = 75
    image.top_crop    = 10
    image.right_crop  = 15
    image.left_crop   = 20
    image.bottom_crop = 25
    rtf               = image.to_rtf

    hex = File.binread(fixture_file_path('png1.png')).unpack1('H*').scan(/.{1,80}/).join("\n")

    expect(rtf).to eq('{\\*\\shppict{\\pict\\picscalex100\\picscaley75' \
                      '\\piccropl20\\piccropr15\\piccropt10\\piccropb25' \
                      "\\picw20\\pich20\\bliptag1\\pngblip\n#{hex}\n}}")
  end

  it 'rejects missing files and unsupported formats' do
    expect do
      described_class.new(document, 'lalala', 1)
    end.to raise_error(RTF::RTFError, 'Unable to find the lalala file.')

    expect do
      described_class.new(document, __FILE__, 1)
    end.to raise_error(RTF::RTFError)
  end

  it 'rejects files it cannot read' do
    Dir.mktmpdir do |dir|
      path = File.join(dir, 'locked.png')
      FileUtils.cp(fixture_file_path('png1.png'), path)
      File.chmod(0o000, path)

      expect do
        described_class.new(document, path, 1)
      end.to raise_error(RTF::RTFError, 'Access to the locked.png file denied.')
    end
  end

  it 'reads images from open files' do
    image = File.open(fixture_file_path('jpeg2.jpg')) { |file| described_class.new(document, file, 1) }

    expect([image.width, image.height]).to eq([123, 456])
  end

  it 'rejects sources other than paths and files' do
    expect do
      described_class.new(document, StringIO.new('image'), 1)
    end.to raise_error(RTF::RTFError, 'Unrecognised source specified for ImageNode.')
  end

  it 'rejects bitmaps whose header does not match the file size' do
    Dir.mktmpdir do |dir|
      path = File.join(dir, 'truncated.bmp')
      File.binwrite(path, File.binread(fixture_file_path('bitmap1.bmp'))[0, 100])

      expect do
        described_class.new(document, path, 1)
      end.to raise_error(RTF::RTFError, 'The truncated.bmp file contains an unknown or unsupported image type.')
    end
  end

  it 'renders no scaling or cropping when none is set' do
    image = described_class.new(document, fixture_file_path('png1.png'), 1)

    expect(image.to_rtf).to start_with("{\\*\\shppict{\\pict\\picw20\\pich20\\bliptag1\\pngblip\n89504e47")
  end
end
