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

ActiveRecord::Schema[8.0].define(version: 2025_10_18_013031) do
  create_schema "heroku_ext"

  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "pg_stat_statements"

  create_table "addresses", id: :serial, force: :cascade do |t|
    t.string "street_1"
    t.string "street_2"
    t.string "city"
    t.string "state"
    t.string "zip_code"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
  end

  create_table "ar_internal_metadata", primary_key: "key", id: :serial, force: :cascade do |t|
    t.string "value"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
  end

  create_table "artists", id: :serial, force: :cascade do |t|
    t.string "name"
    t.string "url"
    t.text "bio"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "image_file_name"
    t.string "image_content_type"
    t.integer "image_file_size"
    t.datetime "image_updated_at", precision: nil
    t.datetime "deactivated_at", precision: nil
    t.integer "deactivated_by_id"
    t.string "second_id"
    t.string "genre"
    t.index ["deactivated_by_id"], name: "index_artists_on_deactivated_by_id"
  end

  create_table "bookings", force: :cascade do |t|
    t.string "table_number"
    t.string "customer"
    t.string "time"
    t.integer "number_of_guests"
    t.string "pin"
    t.date "date"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "phone"
    t.string "email"
  end

  create_table "books", force: :cascade do |t|
    t.string "title"
    t.text "description"
    t.string "image_file_name"
    t.string "image_content_type"
    t.integer "image_file_size"
    t.datetime "image_updated_at", precision: nil
    t.string "author"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.integer "contracts"
  end

  create_table "categories", id: :serial, force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
  end

  create_table "customer_answers", id: :serial, force: :cascade do |t|
    t.text "answer"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.integer "show_order_id"
    t.string "type"
    t.integer "customer_question_id"
    t.integer "order_id"
    t.index ["customer_question_id"], name: "index_customer_answers_on_customer_question_id"
    t.index ["order_id"], name: "index_customer_answers_on_order_id"
    t.index ["show_order_id"], name: "index_customer_answers_on_show_order_id"
  end

  create_table "customer_questions", id: :serial, force: :cascade do |t|
    t.text "question"
    t.integer "venue_id"
    t.boolean "active"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.boolean "show_specific"
    t.index ["venue_id"], name: "index_customer_questions_on_venue_id"
  end

  create_table "email_addresses", id: :serial, force: :cascade do |t|
    t.string "email_address"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
  end

  create_table "email_lists", force: :cascade do |t|
    t.string "email"
    t.boolean "status"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
  end

  create_table "employees", force: :cascade do |t|
    t.string "name"
    t.bigint "settlement_id"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.boolean "active"
    t.string "employee_id"
    t.string "job_title"
    t.boolean "salaried", default: false
    t.string "department"
    t.string "salaried_rate"
    t.index ["settlement_id"], name: "index_employees_on_settlement_id"
  end

  create_table "guest_orderers", id: :serial, force: :cascade do |t|
    t.string "first_name"
    t.string "last_name"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "phone"
    t.string "email"
  end

  create_table "images", id: :serial, force: :cascade do |t|
    t.string "title"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "image_file_name"
    t.string "image_content_type"
    t.integer "image_file_size"
    t.datetime "image_updated_at", precision: nil
  end

  create_table "job_titles", force: :cascade do |t|
    t.string "location"
    t.string "job_title"
    t.decimal "wage_rate"
    t.bigint "employee_id"
    t.index ["employee_id"], name: "index_job_titles_on_employee_id"
  end

  create_table "merch", id: :serial, force: :cascade do |t|
    t.decimal "price", precision: 8, scale: 2
    t.text "description"
    t.text "title"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.boolean "active"
    t.boolean "featured"
    t.string "image_file_name"
    t.string "image_content_type"
    t.integer "image_file_size"
    t.datetime "image_updated_at", precision: nil
    t.string "option_name"
    t.string "option_values", array: true
    t.integer "position"
    t.decimal "weight", precision: 8, scale: 2
    t.boolean "tax"
    t.boolean "shipping"
  end

  create_table "merch_categories", id: :serial, force: :cascade do |t|
    t.integer "merch_id"
    t.integer "category_id"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["category_id"], name: "index_merch_categories_on_category_id"
    t.index ["merch_id"], name: "index_merch_categories_on_merch_id"
  end

  create_table "merch_orders", id: :serial, force: :cascade do |t|
    t.integer "quantity"
    t.integer "merch_id"
    t.integer "order_id"
    t.decimal "balance_paid", precision: 8, scale: 2
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.decimal "base_price_charged", precision: 8, scale: 2
    t.decimal "total_charged", precision: 8, scale: 2
    t.decimal "sales_tax_charged", precision: 8, scale: 2
    t.decimal "refund_amount", precision: 8, scale: 2
    t.string "option_name"
    t.string "option_value"
    t.text "notes"
    t.index ["merch_id"], name: "index_merch_orders_on_merch_id"
    t.index ["order_id"], name: "index_merch_orders_on_order_id"
  end

  create_table "merch_reservations", id: :serial, force: :cascade do |t|
    t.integer "merch_id"
    t.integer "quantity"
    t.integer "user_id"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "option_value"
    t.text "notes"
    t.index ["merch_id"], name: "index_merch_reservations_on_merch_id"
    t.index ["user_id"], name: "index_merch_reservations_on_user_id"
  end

  create_table "order_refunds", id: :serial, force: :cascade do |t|
    t.integer "order_id", null: false
    t.integer "admin_id", null: false
    t.text "notes"
    t.string "stripe_refund_id"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["admin_id"], name: "index_order_refunds_on_admin_id"
    t.index ["order_id"], name: "index_order_refunds_on_order_id"
  end

  create_table "orders", id: :serial, force: :cascade do |t|
    t.decimal "balance_paid", precision: 8, scale: 2
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "stripe_charge_id"
    t.string "type"
    t.integer "admin_id"
    t.decimal "total_sales_tax_charged"
    t.text "notes"
    t.string "payment_method"
    t.string "orderer_type"
    t.integer "orderer_id"
    t.integer "address_id"
    t.decimal "total_charged", precision: 8, scale: 2
    t.integer "shipped_by_admin_id"
    t.datetime "shipped_at", precision: nil
    t.decimal "shipping_charge", precision: 8, scale: 2
    t.string "mark_as_shipped_token"
    t.string "bxnotes"
    t.index ["address_id"], name: "index_orders_on_address_id"
    t.index ["admin_id"], name: "index_orders_on_admin_id"
    t.index ["mark_as_shipped_token"], name: "index_orders_on_mark_as_shipped_token", unique: true
    t.index ["orderer_type", "orderer_id"], name: "index_orders_on_orderer_type_and_orderer_id"
    t.index ["shipped_by_admin_id"], name: "index_orders_on_shipped_by_admin_id"
  end

  create_table "payrolls", force: :cascade do |t|
    t.string "start_date"
    t.string "end_date"
    t.string "shift_detail"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
  end

  create_table "product_prices", force: :cascade do |t|
    t.bigint "product_id", null: false
    t.string "vendor_name"
    t.decimal "price", precision: 8, scale: 2
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["product_id"], name: "index_product_prices_on_product_id"
  end

  create_table "products", force: :cascade do |t|
    t.string "name"
    t.string "sysco"
    t.string "bek"
    t.string "jakes"
    t.string "gordon"
    t.string "pfg"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.integer "quantity"
    t.integer "position"
  end

  create_table "refunds", id: :serial, force: :cascade do |t|
    t.decimal "amount", precision: 8, scale: 2
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "type", null: false
    t.boolean "convenience_fees_refund"
    t.boolean "price_and_tax_refund"
    t.integer "order_refund_id", null: false
    t.string "line_item_type"
    t.integer "line_item_id"
    t.integer "quantity", default: 1, null: false
    t.index ["line_item_type", "line_item_id"], name: "index_refunds_on_line_item_type_and_line_item_id"
    t.index ["order_refund_id"], name: "index_refunds_on_order_refund_id"
  end

  create_table "register_shows", force: :cascade do |t|
    t.integer "show_id"
    t.string "name"
    t.string "phone"
    t.string "email"
    t.integer "guests"
    t.boolean "compete"
    t.time "time"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
  end

  create_table "registers", force: :cascade do |t|
    t.integer "show_id"
    t.string "name"
    t.string "phone"
    t.string "email"
    t.integer "guests"
    t.boolean "compete"
    t.time "time"
    t.date "date"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
  end

  create_table "roles", id: :serial, force: :cascade do |t|
    t.string "name", null: false
    t.boolean "sell_tickets", default: false, null: false
    t.boolean "hold_seats", default: false, null: false
    t.boolean "issue_refunds", default: false, null: false
    t.boolean "view_customers", default: false, null: false
    t.boolean "view_admins", default: false, null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "landing_page"
    t.boolean "edit_site", null: false
    t.boolean "refund_convenience_fees", default: false, null: false
    t.boolean "release_seats", default: false, null: false
    t.boolean "view_attendance_reports", default: false, null: false
    t.boolean "view_account_reports", default: false, null: false
    t.boolean "send_text"
    t.bigint "venue_id"
    t.index ["venue_id"], name: "index_roles_on_venue_id"
  end

  create_table "schema_migrations", id: false, force: :cascade do |t|
    t.string "version", null: false
    t.index ["version"], name: "unique_schema_migrations", unique: true
  end

  create_table "seating_charts", id: :serial, force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.integer "venue_id"
    t.string "chart_image_file_name"
    t.string "chart_image_content_type"
    t.integer "chart_image_file_size"
    t.datetime "chart_image_updated_at", precision: nil
    t.datetime "deactivated_at", precision: nil
    t.integer "deactivated_by_id"
    t.boolean "published", null: false
    t.index ["deactivated_by_id"], name: "index_seating_charts_on_deactivated_by_id"
    t.index ["venue_id"], name: "index_seating_charts_on_venue_id"
  end

  create_table "seats", id: :serial, force: :cascade do |t|
    t.integer "x"
    t.integer "y"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.integer "seat_number"
    t.integer "table_number"
    t.integer "section_id"
    t.index ["section_id"], name: "index_seats_on_section_id"
  end

  create_table "sections", id: :serial, force: :cascade do |t|
    t.string "name"
    t.integer "seating_chart_id"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.integer "ticket_type_id"
    t.index ["seating_chart_id"], name: "index_sections_on_seating_chart_id"
    t.index ["ticket_type_id"], name: "index_sections_on_ticket_type_id"
  end

  create_table "settlements", force: :cascade do |t|
    t.integer "starting"
    t.integer "ending"
    t.string "who"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.date "date"
    t.decimal "net_sales"
    t.decimal "tax"
    t.decimal "paid_in"
    t.decimal "unpaid_tips"
    t.decimal "tips_cc"
    t.decimal "first_total"
    t.decimal "credit_cards"
    t.decimal "gift_cards"
    t.decimal "second_total"
    t.decimal "difference"
    t.decimal "variance"
    t.decimal "paid_out"
    t.string "ending_manager"
    t.decimal "ending_drawer"
    t.string "location"
    t.string "show"
    t.string "notes"
    t.string "tip_detail"
    t.decimal "par"
    t.decimal "availabe"
    t.text "employees", default: [], null: false, array: true
    t.string "warning"
  end

  create_table "shipping_charges", id: :serial, force: :cascade do |t|
    t.decimal "maximum_weight", precision: 8, scale: 2
    t.decimal "price", precision: 8, scale: 2
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
  end

  create_table "show_customer_questions", id: :serial, force: :cascade do |t|
    t.integer "show_id"
    t.integer "customer_question_id"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["customer_question_id"], name: "index_show_customer_questions_on_customer_question_id"
    t.index ["show_id"], name: "index_show_customer_questions_on_show_id"
  end

  create_table "show_orders", id: :serial, force: :cascade do |t|
    t.integer "order_id"
    t.integer "show_id"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.decimal "gratuity", precision: 8, scale: 2
    t.index ["order_id"], name: "index_show_orders_on_order_id"
    t.index ["show_id"], name: "index_show_orders_on_show_id"
  end

  create_table "show_sections", id: :serial, force: :cascade do |t|
    t.decimal "price", precision: 8, scale: 2
    t.integer "section_id"
    t.integer "show_id"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "type", null: false
    t.integer "quantity"
    t.string "name"
    t.integer "GAfee"
    t.index ["section_id"], name: "index_show_sections_on_section_id"
    t.index ["show_id"], name: "index_show_sections_on_show_id"
  end

  create_table "shows", id: :serial, force: :cascade do |t|
    t.date "date"
    t.datetime "doors_open_at", precision: nil
    t.datetime "dinner_starts_at", precision: nil
    t.datetime "dinner_ends_at", precision: nil
    t.datetime "show_starts_at", precision: nil
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.integer "venue_id"
    t.integer "seating_chart_id"
    t.integer "artist_id"
    t.datetime "back_end_on_sale_at", precision: nil
    t.datetime "front_end_on_sale_at", precision: nil
    t.datetime "back_end_off_sale_at", precision: nil
    t.datetime "front_end_off_sale_at", precision: nil
    t.decimal "deposit_amount", precision: 8, scale: 2
    t.string "type", null: false
    t.datetime "deactivated_at", precision: nil
    t.integer "deactivated_by_id"
    t.text "additional_text"
    t.string "googleads"
    t.boolean "deactive"
    t.date "original_date"
    t.date "accounced_date"
    t.integer "projected"
    t.integer "paired"
    t.boolean "secondary"
    t.index ["artist_id"], name: "index_shows_on_artist_id"
    t.index ["deactivated_by_id"], name: "index_shows_on_deactivated_by_id"
    t.index ["seating_chart_id"], name: "index_shows_on_seating_chart_id"
    t.index ["venue_id"], name: "index_shows_on_venue_id"
  end

  create_table "static_texts", id: :serial, force: :cascade do |t|
    t.text "text"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
  end

  create_table "subscribers", force: :cascade do |t|
    t.string "name"
    t.string "email"
    t.string "source"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.date "date_sent"
  end

  create_table "text_messages", force: :cascade do |t|
    t.string "phone"
    t.boolean "sent"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
  end

  create_table "ticket_holds", id: :serial, force: :cascade do |t|
    t.integer "held_by_id", null: false
    t.integer "ticket_id", null: false
    t.integer "quantity_held", default: 1, null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "type", null: false
    t.index ["held_by_id"], name: "index_ticket_holds_on_held_by_id"
    t.index ["ticket_id"], name: "index_ticket_holds_on_ticket_id"
  end

  create_table "ticket_orders", id: :serial, force: :cascade do |t|
    t.integer "show_order_id"
    t.integer "ticket_id"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.decimal "ticket_price", precision: 8, scale: 2
    t.decimal "total_charged", precision: 8, scale: 2
    t.decimal "sales_tax_charged", precision: 8, scale: 2
    t.decimal "refund_amount", precision: 8, scale: 2
    t.decimal "convenience_fee_charged", precision: 8, scale: 2
    t.decimal "venue_commission_charged", precision: 8, scale: 2
    t.string "type", null: false
    t.integer "quantity", null: false
    t.integer "show_section_id"
    t.boolean "released", default: false, null: false
    t.boolean "scanned"
    t.datetime "scannedat", precision: nil
    t.string "releasedby"
    t.boolean "menu"
    t.jsonb "ga_ticket_ids", default: []
    t.jsonb "scanned_ticket_ids", default: []
    t.integer "scanned_count", default: 0
    t.index ["show_order_id"], name: "index_ticket_orders_on_show_order_id"
    t.index ["show_section_id"], name: "index_ticket_orders_on_show_section_id"
    t.index ["ticket_id"], name: "index_ticket_orders_on_ticket_id"
  end

  create_table "ticket_reservations", id: :serial, force: :cascade do |t|
    t.datetime "reserved_until", precision: nil
    t.integer "user_id"
    t.integer "ticket_id"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.integer "quantity"
    t.string "type", null: false
    t.integer "show_section_id", null: false
    t.index ["show_section_id"], name: "index_ticket_reservations_on_show_section_id"
    t.index ["ticket_id"], name: "index_ticket_reservations_on_ticket_id"
    t.index ["user_id"], name: "index_ticket_reservations_on_user_id"
  end

  create_table "ticket_types", id: :serial, force: :cascade do |t|
    t.string "name"
    t.decimal "default_price", precision: 8, scale: 2
    t.decimal "convenience_fee", precision: 8, scale: 2
    t.boolean "active"
    t.integer "venue_id"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.boolean "dinner_included"
    t.decimal "venue_commission", precision: 8, scale: 2
    t.string "button_text"
    t.string "payment_method"
    t.string "convenience_fee_type"
    t.index ["venue_id"], name: "index_ticket_types_on_venue_id"
  end

  create_table "tickets", id: :serial, force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.integer "seat_id"
    t.integer "show_section_id"
    t.index ["seat_id"], name: "index_tickets_on_seat_id"
    t.index ["show_section_id"], name: "index_tickets_on_show_section_id"
  end

  create_table "upsale_orders", id: :serial, force: :cascade do |t|
    t.integer "upsale_id"
    t.integer "show_order_id"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.integer "quantity"
    t.decimal "base_price_charged", precision: 8, scale: 2
    t.decimal "total_charged", precision: 8, scale: 2
    t.decimal "sales_tax_charged", precision: 8, scale: 2
    t.decimal "refund_amount", precision: 8, scale: 2
    t.index ["show_order_id"], name: "index_upsale_orders_on_show_order_id"
    t.index ["upsale_id"], name: "index_upsale_orders_on_upsale_id"
  end

  create_table "upsale_reservations", id: :serial, force: :cascade do |t|
    t.integer "upsale_id"
    t.integer "user_id"
    t.integer "quantity"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["upsale_id"], name: "index_upsale_reservations_on_upsale_id"
    t.index ["user_id"], name: "index_upsale_reservations_on_user_id"
  end

  create_table "upsales", id: :serial, force: :cascade do |t|
    t.text "description"
    t.decimal "price", precision: 8, scale: 2
    t.integer "show_id"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.integer "quantity"
    t.boolean "deactivated", default: false
    t.index ["show_id"], name: "index_upsales_on_show_id"
  end

  create_table "users", id: :serial, force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at", precision: nil
    t.datetime "remember_created_at", precision: nil
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at", precision: nil
    t.datetime "last_sign_in_at", precision: nil
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.string "type"
    t.string "first_name"
    t.string "last_name"
    t.integer "role_id"
    t.string "phone"
    t.boolean "marketing_emails"
    t.string "stripe_token"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role_id"], name: "index_users_on_role_id"
  end

  create_table "venues", id: :serial, force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "phone"
    t.string "image_file_name"
    t.string "image_content_type"
    t.integer "image_file_size"
    t.datetime "image_updated_at", precision: nil
    t.integer "address_id"
    t.decimal "sales_tax", precision: 4, scale: 2, default: "0.0", null: false
    t.index ["address_id"], name: "index_venues_on_address_id"
  end

  add_foreign_key "artists", "users", column: "deactivated_by_id"
  add_foreign_key "employees", "settlements"
  add_foreign_key "job_titles", "employees"
  add_foreign_key "merch_categories", "categories"
  add_foreign_key "merch_categories", "merch"
  add_foreign_key "order_refunds", "orders"
  add_foreign_key "order_refunds", "users", column: "admin_id"
  add_foreign_key "product_prices", "products", on_delete: :cascade
  add_foreign_key "roles", "venues"
  add_foreign_key "seating_charts", "users", column: "deactivated_by_id"
  add_foreign_key "shows", "users", column: "deactivated_by_id"
  add_foreign_key "ticket_holds", "users", column: "held_by_id"
  add_foreign_key "ticket_orders", "show_sections"
  add_foreign_key "ticket_reservations", "show_sections"
end
