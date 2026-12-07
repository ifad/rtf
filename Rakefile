# frozen_string_literal: true

# Bundler
require 'bundler/setup'
require 'bundler/gem_tasks'

# The gem is installed from GitHub. Bundler's release task would push the
# version tag and only then fail to push the gem to the .invalid host.
Rake::Task['release'].clear
desc 'Explain how to release the gem'
task :release do
  abort 'ifad-rtf is not published on rubygems.org: create a GitHub release instead, as the README explains.'
end

# RSpec
require 'rspec/core/rake_task'
RSpec::Core::RakeTask.new

task default: :spec

# Thanks for reading.
