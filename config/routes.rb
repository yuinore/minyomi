# frozen_string_literal: true

Rails.application.routes.draw do
  # Defines the root path route ("/")
  root 'root#index'

  get 'auth/:provider/callback', to: 'sessions#create'
  get 'auth/failure', to: redirect('/')
  get 'logout', to: 'sessions#destroy', as: 'logout'

  resources :words, only: [:index, :new, :create, :edit, :update]
  resources :choices, only: [:index, :create]
  resources :votes, only: [:index, :create]
  resources :profile, only: [:index]
  resources :tags, only: [:index, :show]

  get 'i/:slug', to: 'words#show', as: 'show_word'

  resources :sessions, only: [:create, :destroy]
end
