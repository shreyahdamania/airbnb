class WebhooksController < ActionController::Base
  skip_forgery_protection

  def stripe
    payload = request.body.read
    sig_header = request.env["HTTP_STRIPE_SIGNATURE"]
    endpoint_secret = Rails.configuration.stripe[:webhook_secret]

    begin
      event = Stripe::Webhook.construct_event(payload, sig_header, endpoint_secret)
    rescue JSON::ParserError => e
      Rails.logger.error("Invalid Stripe webhook payload: #{e.message}")
      return head :bad_request
    rescue Stripe::SignatureVerificationError => e
      Rails.logger.error("Stripe webhook signature verification failed: #{e.message}")
      return head :bad_request
    end

    case event.type
    when "checkout.session.completed"
      CheckoutFulfillment.call(event.data.object)
    when "checkout.session.async_payment_succeeded"
      session = event.data.object
      Rails.logger.info("Stripe async payment succeeded for session #{session.id}")

    when "checkout.session.async_payment_failed"
      session = event.data.object
      Rails.logger.warn("Stripe async payment failed for session #{session.id}")

    else
      Rails.logger.info("Unhandled Stripe webhook event type: #{event.type}")
    end

    render json: { message: "success" }
  rescue StandardError => e
    Rails.logger.error("Stripe webhook processing error: #{e.message}")
    Rails.logger.error(e.backtrace.join("\n"))
    head :internal_server_error
  end
end
