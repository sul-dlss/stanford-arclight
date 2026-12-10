# frozen_string_literal: true

module Blacklight
  # This is a copy of the Blacklight::StartOverButtonComponent with our button styling
  class StartOverButtonComponent < Blacklight::Component
    def call
      link_to t('blacklight.search.start_over'), start_over_path,
              class: 'catalog_startOverLink btn btn-outline-primary ms-lg-3 ms-1'
    end

    private

    ##
    # Get the path to the search action with any parameters (e.g. view type)
    # that should be persisted across search sessions.
    def start_over_path(query_params = params)
      h = {}
      current_index_view_type = helpers.document_index_view_type(query_params)
      h[:view] = current_index_view_type unless current_index_view_type == helpers.default_document_index_view_type
      helpers.search_action_path(h)
    end
  end
end
