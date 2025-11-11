Rails.application.routes.draw do
  root "products#index"
  resources :products do
      collection do
        post :import_sysco_csv
        post :import_bek_xlsx
        post :import_gordon_xlsx
        post :import_jakes_xlsx
        patch :update_quantities
        patch :reset_quantities
        patch :update_vendor_ids
      end
    end
end


