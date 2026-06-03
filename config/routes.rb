Rails.application.routes.draw do
  root "empresas#index"

  resources :empresas do
    resources :periodos_fiscales, shallow: true do
      controller :importaciones do
        member do
          get  :importar
          post :importar_terceros
          post :importar_movimientos
        end
      end
      controller :mapeos do
        member do
          get  :mapeo
          post :actualizar_mapeo
        end
      end
      controller :reportes do
        member do
          get  :validar
          get  :reporte
          post :generar_reporte
          get  :descargar_reporte
        end
      end
    end
    resources :terceros, shallow: true, only: %i[index show edit update]
  end

  get "municipios", to: "municipios#index"

  get "up" => "rails/health#show", as: :rails_health_check
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
end
