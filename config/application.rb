require_relative 'boot'
require 'rails/all'
require 'kaminari'

module RorApp
  class Application < Rails::Application
    config.load_defaults 7.1
  end
end
