# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.2].define(version: 2026_05_22_174919) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "projets", force: :cascade do |t|
    t.string "collectivite", null: false
    t.string "type_collectivite", null: false
    t.string "departement"
    t.string "region"
    t.decimal "latitude", precision: 10, scale: 6
    t.decimal "longitude", precision: 10, scale: 6
    t.string "domaine", null: false
    t.string "titre", null: false
    t.string "type_ia"
    t.string "prestataire"
    t.integer "annee_lancement"
    t.string "statut"
    t.text "description_courte"
    t.string "impact_chiffre"
    t.string "source_principale"
    t.string "url_source"
    t.string "fiabilite"
    t.string "slug", null: false
    t.boolean "is_published", default: true, null: false
    t.datetime "published_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["collectivite"], name: "index_projets_on_collectivite"
    t.index ["domaine"], name: "index_projets_on_domaine"
    t.index ["is_published"], name: "index_projets_on_is_published"
    t.index ["latitude", "longitude"], name: "index_projets_on_latitude_and_longitude"
    t.index ["region"], name: "index_projets_on_region"
    t.index ["slug"], name: "index_projets_on_slug", unique: true
    t.index ["type_collectivite"], name: "index_projets_on_type_collectivite"
  end
end
