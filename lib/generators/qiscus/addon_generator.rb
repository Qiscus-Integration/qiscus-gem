# frozen_string_literal: true
require "rails/generators"
require "rails/generators/migration"

module Qiscus
  module Generators
    class AddonGenerator < Rails::Generators::Base
      include Rails::Generators::Migration

      source_root File.expand_path("templates", __dir__)

      desc "Scaffold a Qiscus Omnichannel addon (model, AppCenter controller, routes, iframe + JWT config)."

      def self.next_migration_number(_dirname)
        Time.now.utc.strftime("%Y%m%d%H%M%S")
      end

      def create_model
        copy_file "omnichannel.rb", "app/models/omnichannel.rb"
      end

      def create_omnichannels_migration
        migration_template "create_omnichannels.rb.tt", "db/migrate/create_omnichannels.rb"
      end

      def create_controller
        copy_file "appcenter_controller.rb", "app/controllers/appcenter_controller.rb"
      end

      def create_concern
        copy_file "addon_authentication.rb", "app/controllers/concerns/qiscus/addon_authentication.rb"
      end

      def create_initializer
        copy_file "qiscus_addon.rb", "config/initializers/qiscus_addon.rb"
      end

      def inject_routes
        route <<~ROUTES.chomp
          post "/appcenter/register", to: "appcenter#register"
          post "/appcenter/status", to: "appcenter#status"
          post "/appcenter/unregister", to: "appcenter#unregister"
          get "/appcenter/setting/*jwt", to: "appcenter#setting", constraints: { jwt: /.*/ }
          delete "/logout", to: "application#logout"
          get "/logout", to: "application#logout"
        ROUTES
      end

      def configure_application
        inject_into_class "config/application.rb", "Application", <<-RUBY
    # Qiscus addon: allow embedding in the Qiscus Omnichannel iframe
    config.action_dispatch.default_headers = { "X-Frame-Options" => "ALLOWALL" }
    config.session_store :cookie_store, key: "_qiscus_addon_session",
      same_site: Rails.env.production? ? :none : :lax,
      secure: Rails.env.production?, domain: :all
        RUBY
      end

      def include_authentication
        inject_into_class "app/controllers/application_controller.rb", "ApplicationController",
                          "  include Qiscus::AddonAuthentication\n"
      end

      def show_post_install
        readme "POST_INSTALL" if behavior == :invoke
      end

      private

      def migration_version
        "[#{ActiveRecord::VERSION::MAJOR}.#{ActiveRecord::VERSION::MINOR}]"
      end
    end
  end
end
