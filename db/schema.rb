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

ActiveRecord::Schema[8.1].define(version: 2026_12_16_132355) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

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
    t.string "tipo_moradia"
    t.boolean "tem_criancas"
    t.boolean "tem_cachorros"
    t.boolean "tem_gatos"
    t.integer "distancia_maxima"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "especies", default: [], null: false, array: true
    t.string "portes", default: [], null: false, array: true
    t.string "idades", default: [], null: false, array: true
    t.integer "horas_fora"
    t.string "companhias", default: [], null: false, array: true
    t.index ["address_id"], name: "index_adoptions_on_address_id"
    t.index ["user_id"], name: "index_adoptions_on_user_id"
  end

  create_table "conversations", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "pet_id"
    t.index ["pet_id"], name: "index_conversations_on_pet_id"
    t.index ["user_id"], name: "index_conversations_on_user_id"
  end

  create_table "favorites", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "pet_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["pet_id"], name: "index_favorites_on_pet_id"
    t.index ["user_id"], name: "index_favorites_on_user_id"
  end

  create_table "matches", force: :cascade do |t|
    t.bigint "pet_id", null: false
    t.string "status"
    t.datetime "data_visita"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "adoption_id", null: false
    t.text "recado"
    t.text "motivo"
    t.datetime "respondido_em"
    t.boolean "perguntou_visita", default: false
    t.index ["adoption_id"], name: "index_matches_on_adoption_id"
    t.index ["pet_id"], name: "index_matches_on_pet_id"
  end

  create_table "messages", force: :cascade do |t|
    t.bigint "conversation_id", null: false
    t.string "papel"
    t.text "texto"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["conversation_id"], name: "index_messages_on_conversation_id"
  end

  create_table "notifications", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "match_id", null: false
    t.string "texto"
    t.boolean "lida", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["match_id"], name: "index_notifications_on_match_id"
    t.index ["user_id"], name: "index_notifications_on_user_id"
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
    t.string "idade"
    t.jsonb "recortes", default: {}, null: false
    t.string "fica_sozinho"
    t.string "energia"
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
    t.string "dias_visita", default: [], null: false, array: true
    t.integer "visita_das"
    t.integer "visita_ate"
    t.string "perfil", default: "adotar", null: false
    t.boolean "mesmo_horario", default: true, null: false
    t.jsonb "horas_por_dia", default: {}, null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "addresses", "users"
  add_foreign_key "adoptions", "addresses"
  add_foreign_key "adoptions", "users"
  add_foreign_key "conversations", "pets"
  add_foreign_key "conversations", "users"
  add_foreign_key "favorites", "pets"
  add_foreign_key "favorites", "users"
  add_foreign_key "matches", "adoptions"
  add_foreign_key "matches", "pets"
  add_foreign_key "messages", "conversations"
  add_foreign_key "notifications", "matches"
  add_foreign_key "notifications", "users"
  add_foreign_key "organizations", "users"
  add_foreign_key "pets", "users"
end
