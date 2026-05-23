class Projet < ApplicationRecord
  TYPES_COLLECTIVITES = [
    "Commune",
    "Communauté de communes",
    "Communauté d'agglomération",
    "Communauté urbaine",
    "Métropole",
    "Département",
    "Région",
    "Collectivité unique",
    "Syndicat mixte",
    "EPCI",
    "Autre"
  ].freeze

  DOMAINES = [
    "Eau",
    "Déchets",
    "Voirie",
    "Énergie",
    "Mobilité",
    "Sécurité/Risques",
    "Environnement",
    "Restauration scolaire",
    "Relation usagers",
    "RH/Administration",
    "Finances",
    "Urbanisme",
    "Acculturation interne",
    "Formation",
    "Stratégie globale",
    "Gouvernance",
    "Multiple"
  ].freeze

  TYPES_IA = [
    "IA générative",
    "IA prédictive",
    "Vision par ordinateur",
    "Traitement du langage naturel",
    "Machine learning",
    "Reconnaissance vocale",
    "Système expert",
    "Optimisation",
    "Multiple",
    "À documenter"
  ].freeze

  STATUTS = [
    "Idéation",
    "Expérimentation",
    "Pilote",
    "Production",
    "Abandonné",
    "À documenter"
  ].freeze

  FIABILITES = [
    "élevée",
    "moyenne",
    "faible",
    "à vérifier"
  ].freeze

  DOMAINES_EMOJIS = {
    "Eau"                   => "🚰",
    "Déchets"               => "♻️",
    "Voirie"                => "🛣️",
    "Énergie"               => "⚡",
    "Mobilité"              => "🚌",
    "Sécurité/Risques"      => "🛡️",
    "Environnement"         => "🌿",
    "Restauration scolaire" => "🍽️",
    "Relation usagers"      => "👥",
    "RH/Administration"     => "💼",
    "Finances"              => "🧮",
    "Urbanisme"             => "🏛️",
    "Acculturation interne" => "🎓",
    "Formation"             => "📖",
    "Stratégie globale"     => "🧭",
    "Gouvernance"           => "⚖️",
    "Multiple"              => "🗂️"
  }.freeze

  DOMAINES_COULEURS = {
    "Eau"                   => "#0ea5e9",
    "Déchets"               => "#65a30d",
    "Voirie"                => "#78716c",
    "Énergie"               => "#eab308",
    "Mobilité"              => "#2563eb",
    "Sécurité/Risques"      => "#dc2626",
    "Environnement"         => "#16a34a",
    "Restauration scolaire" => "#f97316",
    "Relation usagers"      => "#9333ea",
    "RH/Administration"     => "#7c3aed",
    "Finances"              => "#059669",
    "Urbanisme"             => "#a16207",
    "Acculturation interne" => "#db2777",
    "Formation"             => "#0d9488",
    "Stratégie globale"     => "#4f46e5",
    "Gouvernance"           => "#475569",
    "Multiple"              => "#737373"
  }.freeze

  validates :titre, :collectivite, :type_collectivite, :domaine, :slug, presence: true
  validates :slug, uniqueness: true
  validates :type_collectivite, inclusion: { in: TYPES_COLLECTIVITES }, allow_blank: true
  validates :domaine, inclusion: { in: DOMAINES }, allow_blank: true
  validates :latitude, numericality: { greater_than_or_equal_to: -90, less_than_or_equal_to: 90 }, allow_nil: true
  validates :longitude, numericality: { greater_than_or_equal_to: -180, less_than_or_equal_to: 180 }, allow_nil: true

  before_validation :generer_slug

  scope :publies, -> { where(is_published: true) }
  scope :geolocalises, -> { where.not(latitude: nil).where.not(longitude: nil) }
  scope :par_domaine, ->(d) { d.present? ? where(domaine: d) : all }
  scope :par_region, ->(r) { r.present? ? where(region: r) : all }
  scope :par_type_collectivite, ->(t) { t.present? ? where(type_collectivite: t) : all }
  scope :recents, -> { order(created_at: :desc) }

  def to_param
    slug
  end

  def to_map_marker
    {
      id: id,
      slug: slug,
      titre: titre,
      collectivite: collectivite,
      type_collectivite: type_collectivite,
      domaine: domaine,
      latitude: latitude.to_f,
      longitude: longitude.to_f,
      description_courte: description_courte,
      impact_chiffre: impact_chiffre,
      url_fiche: Rails.application.routes.url_helpers.projet_path(slug)
    }
  end

  def couleur_domaine
    DOMAINES_COULEURS[domaine] || "#6b7280"
  end

  private

  def generer_slug
    return if collectivite.blank? || titre.blank?
    return if slug.present? && persisted?

    self.slug = "#{collectivite}-#{titre}".parameterize.first(80)
  end
end
