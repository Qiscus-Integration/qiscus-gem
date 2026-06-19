# frozen_string_literal: true
require_relative "lib/qiscus/version"

Gem::Specification.new do |spec|
  spec.name        = "qiscus"
  spec.version     = Qiscus::VERSION
  spec.authors     = ["Qiscus"]
  spec.summary     = "Ruby client for the Qiscus Omnichannel API"
  spec.description = "Zero-dependency client for the Qiscus Omnichannel (Qismo) HTTP API."
  spec.license     = "MIT"
  spec.email       = ["dev@qiscus.com"]
  spec.homepage    = "https://bitbucket.org/qiscus/qiscus-gem"
  spec.required_ruby_version = ">= 3.0"

  spec.metadata = {
    "source_code_uri" => spec.homepage,
    "bug_tracker_uri" => "#{spec.homepage}/issues",
  }

  spec.files = Dir["lib/**/*", "README.md", "LICENSE"]
  spec.require_paths = ["lib"]

  # No runtime dependencies — stdlib net/http + json only.
  spec.add_development_dependency "minitest", "~> 5.0"
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "webmock", "~> 3.0"
  spec.add_development_dependency "railties", "~> 7.0"
  spec.add_development_dependency "activerecord", "~> 7.0"
end
