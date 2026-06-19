# frozen_string_literal: true
module Qiscus
  module Omnichannel
    class Client
      attr_reader :app_code

      def initialize(app_code:, app_secret:, admin_token: nil, base_url: nil, sdk_url: nil)
        @app_code    = app_code
        @app_secret  = app_secret
        @admin_token = admin_token
        @base_url    = base_url || Omnichannel.config.base_url
        @sdk_url     = sdk_url  || Omnichannel.config.sdk_url
      end

      # GET mentah. Dipakai resource; jarang dipanggil langsung.
      # @param mode [Symbol] :default, :admin, :bot, :sdk, atau :upload (menentukan host & header auth)
      # @return [Hash, Array] body JSON ter-parse
      # @raise [Qiscus::Omnichannel::Error] kalau status >= 400
      def get(path, query: {}, mode: :default)
        request(:get, path, mode: mode, query: query)
      end

      # POST mentah. Dipakai resource; jarang dipanggil langsung.
      # @param mode [Symbol] lihat {#get}
      # @return [Hash, Array] body JSON ter-parse
      # @raise [Qiscus::Omnichannel::Error] kalau status >= 400
      def post(path, body: {}, mode: :default)
        request(:post, path, mode: mode, body: body)
      end

      # Login admin untuk dapat authentication_token.
      # @return [Hash] body JSON utuh; token di dig("data","user","authentication_token")
      # @raise [Qiscus::Omnichannel::Error] kalau kredensial salah / status >= 400
      def login_admin(email, password)
        post("/api/v1/auth", body: { email: email, password: password })
      end

      def room      = @room      ||= Room.new(self)
      def bot       = @bot       ||= Bot.new(self)
      def agent     = @agent     ||= Agent.new(self)
      def comment   = @comment   ||= Comment.new(self)
      def contact   = @contact   ||= Contact.new(self)
      def broadcast = @broadcast ||= Broadcast.new(self)
      def whatsapp  = @whatsapp  ||= Whatsapp.new(self)
      def config    = @config    ||= Config.new(self)
      def channel   = @channel   ||= Channel.new(self)
      def sdk       = @sdk       ||= Sdk.new(self)
      def helper    = @helper    ||= Helper.new(self)

      private

      def request(method, path, mode:, query: nil, body: nil)
        Omnichannel.config.logger.debug("[qiscus] #{method.upcase} #{host_for(mode)}#{path} (#{mode})")
        conn = Connection.new(host_for(mode))
        response = conn.request(method, path, headers: headers_for(mode), query: query, body: body)
        Response.parse(response)
      end

      def host_for(mode)
        %i[sdk upload].include?(mode) ? @sdk_url : @base_url
      end

      def headers_for(mode)
        case mode
        when :default
          { "Qiscus-App-Id" => @app_code, "Qiscus-Secret-Key" => @app_secret }
        when :admin
          { "Qiscus-App-Id" => @app_code, "authorization" => @admin_token }
        when :bot
          { "authorization" => @app_secret, "QISCUS_SDK_SECRET" => @app_secret }
        when :sdk
          { "QISCUS-SDK-SECRET" => @app_secret, "QISCUS-SDK-APP-ID" => @app_code }
        when :upload
          { "QISCUS_SDK_APP_SECRET" => @app_secret, "QISCUS_SDK_APP_ID" => @app_code }
        else
          raise ArgumentError, "unknown mode: #{mode}"
        end
      end
    end
  end
end
