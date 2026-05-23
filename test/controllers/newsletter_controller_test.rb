# frozen_string_literal: true

require "test_helper"

class NewsletterControllerTest < ActionDispatch::IntegrationTest
  class FakeResult
    attr_reader :error_message
    def initialize(success:, error_message: nil)
      @success = success
      @error_message = error_message
    end
    def success? = @success
  end

  class FakeService
    def initialize(result)
      @result = result
      @calls = []
    end
    attr_reader :calls

    def call(email:)
      @calls << email
      @result
    end
  end

  test "email valide + service en succès rend le partial _success" do
    fake = FakeService.new(FakeResult.new(success: true))
    Brevo::NewsletterSubscriber.stub(:new, ->(*) { fake }) do
      post newsletter_subscribe_path,
           params: { newsletter: { email: "Alice@Example.com" } },
           as: :turbo_stream
    end

    assert_response :success
    assert_equal ["alice@example.com"], fake.calls, "email doit être normalisé en lowercase"
    assert_match(/Vérifie ta boîte mail/i, response.body)
    assert_match(/alice@example\.com/, response.body)
    refute_match(/ÇA N'A PAS MARCHÉ/i, response.body)
  end

  test "email vide rend le partial _error sans appeler le service" do
    fake = FakeService.new(FakeResult.new(success: true))
    Brevo::NewsletterSubscriber.stub(:new, ->(*) { fake }) do
      post newsletter_subscribe_path,
           params: { newsletter: { email: "" } },
           as: :turbo_stream
    end

    assert_response :unprocessable_entity
    assert_equal [], fake.calls
    assert_match(/email valide/i, response.body)
  end

  test "email malformé rend le partial _error sans appeler le service" do
    fake = FakeService.new(FakeResult.new(success: true))
    Brevo::NewsletterSubscriber.stub(:new, ->(*) { fake }) do
      post newsletter_subscribe_path,
           params: { newsletter: { email: "pasunemail" } },
           as: :turbo_stream
    end

    assert_response :unprocessable_entity
    assert_equal [], fake.calls
    assert_match(/email valide/i, response.body)
  end

  test "email valide + service en erreur rend le partial _error avec le message" do
    fake = FakeService.new(FakeResult.new(success: false, error_message: "Trop de requêtes, réessaie."))
    Brevo::NewsletterSubscriber.stub(:new, ->(*) { fake }) do
      post newsletter_subscribe_path,
           params: { newsletter: { email: "alice@example.com" } },
           as: :turbo_stream
    end

    assert_response :bad_gateway
    assert_equal ["alice@example.com"], fake.calls
    assert_match(/Trop de requ/i, response.body)
  end

  test "GET /newsletter/confirmee répond 200" do
    get newsletter_confirmee_path
    assert_response :success
    assert_match(/Inscription confirmée/i, response.body)
  end
end
