namespace :admin do
  desc "Create the first store administrator (requires STORE_SUBDOMAIN, ADMIN_EMAIL, ADMIN_PASSWORD)"
  task bootstrap: :environment do
    subdomain = ENV.fetch("STORE_SUBDOMAIN")
    email = ENV.fetch("ADMIN_EMAIL")
    password = ENV.fetch("ADMIN_PASSWORD")
    store = Store.find_by!(subdomain: subdomain)
    user = AdminUser.find_or_initialize_by(email: email)
    raise "This email already belongs to another store" if user.persisted? && user.store_id != store.id

    user.store = store
    user.password = password
    user.save!
    puts "Store admin ready for #{store.name}: #{email}"
  end
end
