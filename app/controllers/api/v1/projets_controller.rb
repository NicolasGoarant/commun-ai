module Api
  module V1
    class ProjetsController < ApplicationController
      def index
        projets = Projet.publies
                        .geolocalises
                        .par_domaine(params[:domaine])
                        .par_region(params[:region])

        markers = projets.map(&:to_map_marker)

        expires_in 5.minutes, public: true
        render json: { count: markers.size, projets: markers }
      end
    end
  end
end
