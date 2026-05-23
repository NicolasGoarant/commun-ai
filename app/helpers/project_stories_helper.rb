module ProjectStoriesHelper
  def description_enrichie(projet)
    base = projet.description_courte.to_s.strip

    if base.length > 80
      return content_tag(:p, base, class: "font-body text-lg text-ink leading-relaxed font-medium")
    end

    paragraphes = []

    if base.present?
      paragraphes << base
    else
      paragraphes << "Le projet « #{projet.titre} » est porté par #{projet.collectivite} (#{projet.type_collectivite&.downcase}, #{projet.region})."
    end

    paragraphes << contexte_domaine(projet)
    paragraphes << contexte_statut(projet) if contexte_statut(projet).present?

    paragraphes.compact.map { |p| content_tag(:p, p, class: "font-body text-lg text-ink leading-relaxed font-medium mb-5") }.join.html_safe
  end

  private

  def contexte_domaine(projet)
    blurbs = {
      "Eau" => "Détection des fuites, optimisation des réseaux, prévision de consommation : le domaine de l'eau concentre une part importante des projets d'IA territoriaux en raison des enjeux économiques et environnementaux immédiats.",
      "Déchets" => "Vision par ordinateur pour le tri, optimisation des tournées de collecte, prévision des volumes : la gestion des déchets s'est révélée un terrain d'expérimentation favorable pour les collectivités.",
      "Voirie" => "Détection automatisée des dégradations, optimisation de la maintenance préventive, analyse photographique des réseaux : la voirie représente l'un des chantiers IA les plus déployés à l'échelle territoriale.",
      "Énergie" => "Pilotage des consommations bâtimentaires, prévision de production renouvelable, optimisation de l'éclairage public : l'IA dans l'énergie touche au cœur des compétences techniques des collectivités.",
      "Mobilité" => "Régulation des feux, prévision de fréquentation, optimisation des transports en commun : la mobilité concentre des projets IA matures, souvent en partenariat avec des opérateurs spécialisés.",
      "Sécurité/Risques" => "Prévision des crues, détection précoce d'incidents, modélisation des risques majeurs : le domaine sécurité-risques mobilise des projets IA structurants pour la protection des populations.",
      "Environnement" => "Surveillance de la qualité de l'air, suivi de la biodiversité, modélisation environnementale : les projets IA dans l'environnement répondent à des obligations réglementaires croissantes.",
      "Restauration scolaire" => "Anticipation des présences en cantine, lutte contre le gaspillage alimentaire, optimisation des achats : la restauration scolaire est un terrain de prédilection pour l'IA prédictive municipale.",
      "Relation usagers" => "Chatbots, callbots, FAQ augmentées : la relation usagers est le domaine où l'IA générative s'est imposée le plus rapidement dans les collectivités, avec des résultats variables.",
      "RH/Administration" => "Assistance à la rédaction, aide à la décision, automatisation des tâches répétitives : l'IA appliquée aux fonctions support transforme silencieusement le travail des agents publics.",
      "Finances" => "Détection de fraude, optimisation des recettes, analyse prédictive budgétaire : le domaine finances reste plus discret mais commence à voir émerger des cas d'usage structurants.",
      "Urbanisme" => "Aide à l'instruction des permis, modélisation 3D, analyse d'occupation des sols : l'urbanisme s'ouvre progressivement à l'IA, souvent en lien avec la donnée géographique.",
      "Acculturation interne" => "Formation des agents, sensibilisation des élus, expérimentation de cas d'usage : l'acculturation est devenue un préalable revendiqué par les collectivités les plus avancées.",
      "Formation" => "Plateformes de formation, parcours pédagogiques, certification : la formation à l'IA s'organise dans les collectivités, parfois en partenariat avec le CNFPT ou des écoles.",
      "Stratégie globale" => "Feuilles de route, comités de pilotage, gouvernance dédiée : certaines collectivités structurent une stratégie IA globale plutôt que d'empiler les projets isolés.",
      "Gouvernance" => "Chartes éthiques, comités citoyens, conventions participatives : la gouvernance de l'IA territoriale est en cours d'invention, sans modèle dominant.",
      "Multiple" => "Ce projet recouvre plusieurs cas d'usage ou plusieurs domaines. Les détails seront enrichis au fil de la veille mensuelle."
    }
    blurbs[projet.domaine] || "Ce projet appartient au domaine #{projet.domaine&.downcase}, en cours de documentation."
  end

  def contexte_statut(projet)
    case projet.statut
    when "Production"
      "Le projet est en production : il fonctionne réellement et produit des effets mesurables sur le terrain."
    when "Test", "Test (IA Factory)"
      "Le projet est en phase de test ou d'expérimentation. Les résultats seront documentés au fil des prochaines éditions."
    when "Abandonné"
      "Le projet a été abandonné. Les raisons de cet abandon, quand elles sont publiques, sont une source d'enseignements précieux pour les autres collectivités."
    end
  end
end
