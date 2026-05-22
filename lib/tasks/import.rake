namespace :import do
  desc "Importe les projets depuis db/seeds_data/projets_ia_collectivites.csv (idempotent)"
  task csv: :environment do
    load Rails.root.join("db", "seeds.rb").to_s
  end
end
