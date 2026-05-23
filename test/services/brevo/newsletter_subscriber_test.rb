# frozen_string_literal: true

require "test_helper"

class Brevo::NewsletterSubscriberTest < ActiveSupport::TestCase
  CONFIG = {
    api_key: "test-key",
    newsletter_list_id: 3,
    sender_id: 2,
    doi_template_id: 1,
    redirection_url: "http://test.host/newsletter/confirmee"
  }.freeze

  class FakeResponse
    attr_reader :code, :body
    def initialize(code, body = "")
      @code = code.to_s
      @body = body
    end
  end

  class FakeHttp
    def initialize(response)
      @response = response
    end

    def request(_req)
      @response
    end
  end

  class FakeHttpClient
    def self.with(response: nil, raise_error: nil)
      new(response, raise_error)
    end

    def initialize(response, raise_error)
      @response = response
      @raise_error = raise_error
    end

    def start(_host, _port, **_opts)
      raise @raise_error if @raise_error
      yield FakeHttp.new(@response)
    end
  end

  def build_service(response: nil, raise_error: nil)
    Brevo::NewsletterSubscriber.new(
      http_client: FakeHttpClient.with(response: response, raise_error: raise_error),
      config: CONFIG
    )
  end

  test "retourne un succès quand Brevo répond 201" do
    service = build_service(response: FakeResponse.new(201, ""))
    result = service.call(email: "alice@example.com")

    assert result.success?
    assert_equal 201, result.status
    assert_nil result.error_message
  end

  test "retourne un succès quand Brevo répond 204" do
    service = build_service(response: FakeResponse.new(204, ""))
    result = service.call(email: "alice@example.com")

    assert result.success?
    assert_equal 204, result.status
  end

  test "400 donne un Result d'échec avec message 'email invalide'" do
    service = build_service(response: FakeResponse.new(400, '{"message":"Invalid email"}'))
    result = service.call(email: "not-an-email")

    refute result.success?
    assert_equal 400, result.status
    assert_match(/email invalide/i, result.error_message)
  end

  test "401 log une erreur critique et renvoie un échec" do
    service = build_service(response: FakeResponse.new(401, '{"message":"unauthorized"}'))

    logged_errors = []
    Rails.logger.stub(:error, ->(msg) { logged_errors << msg }) do
      result = service.call(email: "alice@example.com")
      refute result.success?
      assert_equal 401, result.status
    end

    assert logged_errors.any? { |m| m.to_s.include?("Clé API invalide") },
           "attendu un log avec 'Clé API invalide', reçu: #{logged_errors.inspect}"
  end

  test "429 renvoie un échec avec message 'trop de requêtes'" do
    service = build_service(response: FakeResponse.new(429, ""))
    result = service.call(email: "alice@example.com")

    refute result.success?
    assert_equal 429, result.status
    assert_match(/trop de requ/i, result.error_message)
  end

  test "Net::ReadTimeout produit un Result d'échec avec message 'réseau'" do
    service = build_service(raise_error: Net::ReadTimeout.new)
    result = service.call(email: "alice@example.com")

    refute result.success?
    assert_equal 0, result.status
    assert_match(/r[ée]seau/i, result.error_message)
  end

  test "SocketError est rattrapé comme erreur réseau" do
    service = build_service(raise_error: SocketError.new("getaddrinfo"))
    result = service.call(email: "alice@example.com")

    refute result.success?
    assert_match(/r[ée]seau/i, result.error_message)
  end

  test "500 renvoie un échec générique" do
    service = build_service(response: FakeResponse.new(500, '{"message":"oops"}'))
    result = service.call(email: "alice@example.com")

    refute result.success?
    assert_equal 500, result.status
    assert result.error_message.present?
  end
end
