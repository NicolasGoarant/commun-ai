module PlaceholderHelper
  def placeholder_domaine_bg(domaine)
    couleur = Projet::DOMAINES_COULEURS[domaine] || "#94a3b8"
    "background: linear-gradient(135deg, #{couleur}30 0%, #{couleur}10 100%);"
  end
end
