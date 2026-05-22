class ProjetsController < ApplicationController
  def index
    @projets = Projet.publies
                     .par_domaine(params[:domaine])
                     .par_region(params[:region])
                     .par_type_collectivite(params[:type_collectivite])
                     .recents

    @domaines_disponibles = Projet.publies.distinct.pluck(:domaine).compact.sort
    @regions_disponibles = Projet.publies.distinct.pluck(:region).compact.sort
    @types_disponibles = Projet.publies.distinct.pluck(:type_collectivite).compact.sort
  end

  def show
    @projet = Projet.publies.find_by!(slug: params[:slug])
    @projets_connexes = Projet.publies
                              .where(domaine: @projet.domaine)
                              .where.not(id: @projet.id)
                              .recents
                              .limit(4)
  end
end
