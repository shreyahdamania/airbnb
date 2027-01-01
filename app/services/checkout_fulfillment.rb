class CheckoutFulfillment
  def self.call(session)
    new(session).call
  end

  def initialize(session)
    @session = session
  end

  def call
    return false unless paid?

    metadata = @session.metadata
    property = Property.find(metadata["property_id"])
    checkin_date = Date.parse(metadata["checkin_date"])
    checkout_date = Date.parse(metadata["checkout_date"])

    ActiveRecord::Base.transaction do
      reservation = Reservation.find_or_create_by!(
        user_id: metadata["user_id"],
        property_id: property.id,
        checkin_date: checkin_date,
        checkout_date: checkout_date
      )

      payment = Payment.find_or_initialize_by(stripe_checkout_session_id: @session.id)
      payment.reservation = reservation
      payment.base_fare_cents = metadata["base_fare"].to_i
      payment.base_fare_currency = "USD"
      payment.service_fee_ratio = metadata["service_fee_ratio"].to_d
      payment.total_amount_cents = metadata["total_amount"].to_i
      payment.total_amount_currency = "USD"
      payment.save!
    end

    true
  end

  private

  def paid?
    @session.payment_status.to_s == "paid"
  end
end
