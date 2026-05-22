class PagesController < ApplicationController
  def home
    @nombre_projets = Projet.publies.count
    @nombre_collectivites = Projet.publies.distinct.count(:collectivite)
    @derniers_projets = Projet.publies.recents.limit(3)
  end

  def a_propos
  end

  def newsletter
  end
end
