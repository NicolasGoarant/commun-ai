class CreateProjets < ActiveRecord::Migration[7.2]
  def change
    create_table :projets do |t|
      t.string :collectivite, null: false
      t.string :type_collectivite, null: false
      t.string :departement
      t.string :region
      t.decimal :latitude, precision: 10, scale: 6
      t.decimal :longitude, precision: 10, scale: 6
      t.string :domaine, null: false
      t.string :titre, null: false
      t.string :type_ia
      t.string :prestataire
      t.integer :annee_lancement
      t.string :statut
      t.text :description_courte
      t.string :impact_chiffre
      t.string :source_principale
      t.string :url_source
      t.string :fiabilite
      t.string :slug, null: false
      t.boolean :is_published, null: false, default: true
      t.datetime :published_at

      t.timestamps
    end

    add_index :projets, :slug, unique: true
    add_index :projets, :collectivite
    add_index :projets, :domaine
    add_index :projets, :type_collectivite
    add_index :projets, :region
    add_index :projets, [:latitude, :longitude]
    add_index :projets, :is_published
  end
end
