# frozen_string_literal: true

require_relative "lib/pad_character/version"

Gem::Specification.new do |spec|
  spec.name = "pad_character"
  spec.version = PadCharacter::VERSION
  spec.authors = ["kashiwagireinanoMacBook-Air"]
  spec.email = ["azisai07@gmail.com"]

  spec.summary = "Translate character into pad."
  spec.description = "Provide a method that returns all characters as pad characters."
  spec.homepage = "https://github.com/kashiwagi-rena/pad_character"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.3.0"

  spec.metadata["allowed_push_host"] = "https://rubygems.org"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = "https://github.com/kashiwagi-rena/pad_character"
  spec.metadata["changelog_uri"] = "https://github.com/kashiwagi-rena/pad_character/blob/main/CHANGELOG.md"

  # Specify which files should be added to the gem when it is released.
  # The `git ls-files -z` loads the files in the RubyGem that have been added into git.
  spec.files = Dir.chdir(__dir__) do
    `git ls-files -z`.split("\x0").reject do |f|
      (f == __FILE__) || f.match(%r{\A(?:(?:bin|test|spec|features|vendor)/|\.(?:git|travis|circleci)|appveyor)})
    end
  end
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # Uncomment to register a new dependency of your gem
  # spec.add_dependency "example-gem", "~> 1.0"

  # For more information and examples about making a new gem, check out our
  # guide at: https://bundler.io/guides/creating_gem.html
end
