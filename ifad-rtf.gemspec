# frozen_string_literal: true

require File.expand_path('lib/rtf/version', __dir__)

Gem::Specification.new do |spec|
  spec.name          = 'ifad-rtf'
  spec.version       = RTF::VERSION
  spec.authors       = ['Peter Wood', 'Claudio Bustos', 'Marcello Barnaba']
  spec.email         = ['m.barnaba@ifad.org']

  spec.summary       = 'Ruby library to create rich text format documents.'
  spec.description   = 'Ruby RTF is a library that can be used to create rich text format (RTF) ' \
                       'documents. RTF is a text based standard for laying out document content.'
  spec.homepage      = 'https://github.com/ifad/rtf'
  spec.license       = 'MIT'

  spec.files         = Dir.glob('{CHANGES,LICENSE,README.rdoc,lib/**/*.rb}', File::FNM_DOTMATCH)
  spec.require_paths = ['lib']

  spec.metadata = {
    'bug_tracker_uri' => 'https://github.com/ifad/rtf/issues',
    'homepage_uri' => 'https://github.com/ifad/rtf',
    'source_code_uri' => 'https://github.com/ifad/rtf',
    'rubygems_mfa_required' => 'true'
  }

  spec.required_ruby_version = '>= 3.3'

  spec.add_dependency 'nokogiri', '~> 1.1'
end
