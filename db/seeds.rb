require "csv"

csv_path = Rails.root.join("db", "seeds_data", "projets_ia_collectivites.csv")

unless File.exist?(csv_path)
  abort "Fichier CSV introuvable : #{csv_path}"
end

created = 0
updated = 0
errors  = 0
total   = 0

CSV.foreach(csv_path, headers: true, encoding: "UTF-8") do |row|
  total += 1

  collectivite = row["collectivite"].to_s.strip
  titre        = row["titre_projet"].to_s.strip
  next if collectivite.blank? || titre.blank?

  slug = "#{collectivite}-#{titre}".parameterize.first(80)

  projet = Projet.find_or_initialize_by(slug: slug)

  attrs = {
    collectivite:       collectivite,
    type_collectivite:  row["type_collectivite"].to_s.strip.presence,
    departement:        row["departement"].to_s.strip.presence,
    region:             row["region"].to_s.strip.presence,
    latitude:           row["latitude"].presence,
    longitude:          row["longitude"].presence,
    domaine:            row["domaine"].to_s.strip.presence,
    titre:              titre,
    type_ia:            row["type_ia"].to_s.strip.presence,
    prestataire:        row["prestataire"].to_s.strip.presence,
    annee_lancement:    (row["annee_lancement"].to_s.strip =~ /\A\d{4}\z/ ? row["annee_lancement"].to_i : nil),
    statut:             row["statut"].to_s.strip.presence,
    description_courte: row["description_courte"].to_s.strip.presence,
    impact_chiffre:     row["impact_chiffre"].to_s.strip.presence,
    source_principale:  row["source_principale"].to_s.strip.presence,
    url_source:         row["url_source"].to_s.strip.presence,
    fiabilite:          row["fiabilite"].to_s.strip.presence,
    is_published:       true,
    published_at:       projet.published_at || Time.current
  }

  projet.assign_attributes(attrs)

  was_new = projet.new_record?
  had_changes = projet.changed?

  if was_new || had_changes
    if projet.save
      was_new ? (created += 1) : (updated += 1)
    else
      errors += 1
      warn "Erreur ligne #{total} (#{collectivite} — #{titre}) : #{projet.errors.full_messages.join(', ')}"
    end
  end
end

puts "─" * 60
puts "Seeds projets : #{created} créés, #{updated} mis à jour, #{errors} erreurs, #{total} lignes lues"
puts "Total en base : #{Projet.count}"
puts "─" * 60
