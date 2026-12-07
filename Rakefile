# frozen_string_literal: true

# Bundler
require 'bundler/setup'
require 'bundler/gem_tasks'

# Test::Unit
require 'rake/testtask'
Rake::TestTask.new(:test) do |t|
  t.libs << 'test'
  t.pattern = 'test/**/*_test.rb'
end

task default: :test
