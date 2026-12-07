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

ActiveRecord::Schema[8.1].define(version: 2026_12_07_181252) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "addresses", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "rua"
    t.string "numero"
    t.string "cidade"
    t.string "cep"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.float "latitude"
    t.float "longitude"
    t.index ["user_id"], name: "index_addresses_on_user_id"
  end

  create_table "adoptions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "address_id", null: false
    t.string "especie_procurada"
    t.string "porte_procurado"
    t.string "idade_procurada"
    t.string "tipo_moradia"
    t.boolean "tem_criancas"
    t.boolean "tem_cachorros"
    t.boolean "tem_gatos"
    t.integer "distancia_maxima"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["address_id"], name: "index_adoptions_on_address_id"
    t.index ["user_id"], name: "index_adoptions_on_user_id"
  end

  create_table "matches", force: :cascade do |t|
    t.bigint "pet_id", null: false
    t.string "status"
    t.datetime "data_visita"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "adoption_id", null: false
    t.index ["adoption_id"], name: "index_matches_on_adoption_id"
    t.index ["pet_id"], name: "index_matches_on_pet_id"
  end

  create_table "organizations", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "nome"
    t.text "sobre"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_organizations_on_user_id"
  end

  create_table "pets", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "nome"
    t.string "especie"
    t.string "porte"
    t.integer "idade"
    t.string "sexo"
    t.text "personalidade"
    t.boolean "vacinado"
    t.boolean "castrado"
    t.boolean "vermifugado"
    t.boolean "convive_com_criancas"
    t.boolean "convive_com_cachorros"
    t.boolean "convive_com_gatos"
    t.boolean "se_adapta_a_ape"
    t.string "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_pets_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "nome"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "addresses", "users"
  add_foreign_key "adoptions", "addresses"
  add_foreign_key "adoptions", "users"
  add_foreign_key "matches", "adoptions"
  add_foreign_key "matches", "pets"
  add_foreign_key "organizations", "users"
  add_foreign_key "pets", "users"
end
