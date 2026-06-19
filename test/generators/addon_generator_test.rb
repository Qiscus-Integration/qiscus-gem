# frozen_string_literal: true
require "test_helper"
require "rails/generators"
require "rails/generators/test_case"
require "active_record"
require "generators/qiscus/addon_generator"

class AddonGeneratorTest < Rails::Generators::TestCase
  tests Qiscus::Generators::AddonGenerator
  destination File.expand_path("../../tmp/generator", __dir__)
  setup :prepare_destination
  setup :scaffold_host_app

  def scaffold_host_app
    FileUtils.mkdir_p(File.join(destination_root, "config"))
    FileUtils.mkdir_p(File.join(destination_root, "app/controllers"))
    File.write(File.join(destination_root, "config/routes.rb"), "Rails.application.routes.draw do\nend\n")
    File.write(File.join(destination_root, "config/application.rb"),
               "module Dummy\n  class Application < Rails::Application\n  end\nend\n")
    File.write(File.join(destination_root, "app/controllers/application_controller.rb"),
               "class ApplicationController < ActionController::Base\nend\n")
  end

  def test_generates_model_with_client
    run_generator
    assert_file "app/models/omnichannel.rb", /class Omnichannel/, /def client/, /Qiscus::Omnichannel::Client/
  end

  def test_generates_migration
    run_generator
    assert_migration "db/migrate/create_omnichannels.rb", /create_table :omnichannels/
  end

  def test_generates_controller_with_all_actions
    run_generator
    assert_file "app/controllers/appcenter_controller.rb",
                /def register/, /def status/, /def setting/, /def unregister/
  end

  def test_generates_auth_concern
    run_generator
    assert_file "app/controllers/concerns/qiscus/addon_authentication.rb",
                /module AddonAuthentication/, /def authenticate_user/, /def decode_jwt/
  end

  def test_generates_initializer
    run_generator
    assert_file "config/initializers/qiscus_addon.rb", /Qiscus::Addon\.configure/
  end

  def test_injects_routes
    run_generator
    assert_file "config/routes.rb", %r{appcenter/register}, %r{appcenter/unregister}, %r{appcenter/setting/\*jwt}
  end

  def test_configures_iframe_and_session
    run_generator
    assert_file "config/application.rb",
                /X-Frame-Options/,
                /session_store/,
                /same_site:.*:none/,
                /domain:\s*:all/
  end

  def test_includes_authentication_concern
    run_generator
    assert_file "app/controllers/application_controller.rb", /include Qiscus::AddonAuthentication/
  end
end
