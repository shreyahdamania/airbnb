class ReservationsController < ApplicationController
  before_action :authenticate_user!

  def show
    @reservations = current_user.reservations
      .joins(:payment)
      .includes(:payment, property: { images_attachments: :blob })
  end
end
