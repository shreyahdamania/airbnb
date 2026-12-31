class WishlistController < ApplicationController
    def index
      @properties = current_user.favorited_properties
    end
end
