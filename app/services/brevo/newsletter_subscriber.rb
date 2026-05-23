# frozen_string_literal: true

require "net/http"
require "json"
require "uri"

module Brevo
  class NewsletterSubscriber
    API_URL = "https://api.brevo.com/v3/contacts/doubleOptinConfirmation"
    OPEN_TIMEOUT = 5
    READ_TIMEOUT = 10

    Result = Data.define(:success?, :status, :error_message)

    def initialize(http_client: Net::HTTP, config: Rails.application.credentials.brevo)
      @http_client = http_client
      @config = config || {}
    end

    def call(email:)
      uri = URI(API_URL)
      request = build_request(uri, email)
      response = perform(uri, request)
      interpret(response.code.to_i, response.body)
    rescue Net::OpenTimeout, Net::ReadTimeout, SocketError, Errno::ECONNREFUSED => e
      Rails.logger.error("[Brevo] Erreur réseau lors de l'inscription DOI: #{e.class} #{e.message}")
      Result.new(success?: false, status: 0, error_message: "Erreur réseau, réessaie dans un instant.")
    end

    private

    attr_reader :http_client, :config

    def build_request(uri, email)
      request = Net::HTTP::Post.new(uri)
      request["accept"] = "application/json"
      request["content-type"] = "application/json"
      request["api-key"] = config[:api_key].to_s
      request.body = JSON.generate(
        email: email,
        includeListIds: [config[:newsletter_list_id]],
        templateId: config[:doi_template_id],
        redirectionUrl: config[:redirection_url],
        updateEnabled: true
      )
      request
    end

    def perform(uri, request)
      http_client.start(uri.host, uri.port,
                        use_ssl: uri.scheme == "https",
                        open_timeout: OPEN_TIMEOUT,
                        read_timeout: READ_TIMEOUT) do |http|
        http.request(request)
      end
    end

    def interpret(status, body)
      case status
      when 201, 204
        Result.new(success?: true, status: status, error_message: nil)
      when 400
        log_brevo_error(status, body)
        Result.new(success?: false, status: status,
                   error_message: "Email invalide ou déjà confirmé.")
      when 401
        Rails.logger.error("[Brevo] Clé API invalide (401). Vérifier credentials.")
        Result.new(success?: false, status: status,
                   error_message: "Service indisponible, on revient vite.")
      when 429
        log_brevo_error(status, body)
        Result.new(success?: false, status: status,
                   error_message: "Trop de requêtes, réessaie dans une minute.")
      else
        log_brevo_error(status, body)
        Result.new(success?: false, status: status,
                   error_message: "Une erreur est survenue, réessaie un peu plus tard.")
      end
    end

    def log_brevo_error(status, body)
      excerpt = body.to_s[0, 300]
      Rails.logger.error("[Brevo] HTTP #{status} — body: #{excerpt}")
    end
  end
end
