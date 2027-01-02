class ReviewsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_reservation, only: [ :new, :create ]
  def new
  end

  def create
    @review = Review.new(review_params)
    @review.reservation = @reservation
    @review.user = current_user
    @review.property = @reservation.property

    if @review.save
      redirect_to root_path, notice: "Review added Successfully!"
    else
      redirect_back fallback_location: root_path, alert: "Failed to add review!"
    end
  end

  private

  def set_reservation
    @reservation = Reservation.find(params[:reservation_id])
  end

  def review_params
    params.permit(
      :user_id,
      :property_id,
      :content,
      :cleanliness_rating,
      :accuracy_rating,
      :checkin_rating,
      :communication_rating,
      :location_rating,
      :value_rating,
      )
  end
end
