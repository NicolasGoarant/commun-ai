class NewsletterController < ApplicationController
  def subscribe
    email = params.dig(:newsletter, :email).to_s.strip.downcase

    if email.blank? || !email.match?(URI::MailTo::EMAIL_REGEXP)
      respond_with_error("Merci d'indiquer un email valide.", called_service: false)
      return
    end

    result = Brevo::NewsletterSubscriber.new.call(email: email)

    if result.success?
      respond_with_success(email)
    else
      respond_with_error(result.error_message)
    end
  end

  def confirmee
  end

  private

  def respond_with_success(email)
    @email = email
    @error_message = nil
    respond_to do |format|
      format.turbo_stream
      format.html { render :subscribe }
    end
  end

  def respond_with_error(message, called_service: true)
    @error_message = message
    @email = nil
    status = called_service ? :bad_gateway : :unprocessable_entity
    respond_to do |format|
      format.turbo_stream { render :subscribe, status: status }
      format.html { render :subscribe, status: status }
    end
  end
end
