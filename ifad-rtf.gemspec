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

  spec.files         = Dir.glob('{LICENSE,README.md,lib/**/*.rb}', File::FNM_DOTMATCH)
  spec.require_paths = ['lib']

  # The gem is installed from GitHub only. The .invalid domain never
  # resolves (RFC 6761), so gem push and rake release cannot publish it.
  spec.metadata = {
    'allowed_push_host' => 'https://not-published.invalid',
    'rubygems_mfa_required' => 'true'
  }

  spec.required_ruby_version = '>= 3.3'

  spec.add_dependency 'nokogiri', '~> 1.19', '>= 1.19.5'
end
