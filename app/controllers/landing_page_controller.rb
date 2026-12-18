# frozen_string_literal: true

# Controller for the landing page
class LandingPageController < ApplicationController
  include Blacklight::Configurable

  configure_blacklight do |config|
    config.header_component = LandingPage::HeaderComponent
    config.logo_link = 'https://library.stanford.edu'
    config.full_width_layout = true
    config.autocomplete_enabled = false
  end

  def index
    @collection_count = site_collection_count
  end

  private

  def site_collection_count
    Rails.cache.fetch('site_collection_count', expires_in: 1.hour) do
      search_service = Blacklight.repository_class.new(blacklight_config)
      query = search_service.search(
        q: 'component_level_isim:0',
        rows: 1
      )
      query.response['numFound']
    end
  end
end
