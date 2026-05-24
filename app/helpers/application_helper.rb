module ApplicationHelper
  def stats_bandeau
    Rails.cache.fetch("stats_bandeau", expires_in: 1.hour) do
      {
        projets: Projet.publies.count,
        collectivites: Projet.publies.distinct.count(:collectivite),
        domaines: Projet.publies.distinct.count(:domaine)
      }
    end
  end
end
