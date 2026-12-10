# frozen_string_literal: true

# Local additions to ArcLight's search state
class SearchState < Arclight::SearchState
  private

  # Choosing "All collections" from the search bar on a collection or component page
  # submits an empty collection filter (f[collection][]=). ArcLight treats any
  # collection filter as a search within one collection and turns off default grouping,
  # so ignore blank values here. Otherwise this is Arclight::SearchState#default_grouped?
  # TODO: Remove this class (and CatalogController's search_state_class) once
  # https://github.com/projectblacklight/arclight/issues/1773 is fixed.
  def default_grouped?
    Arclight::Engine.config.default_grouped_results &&
      controller.action_name == 'index' &&
      controller.controller_name != 'bookmarks' &&
      html_request? &&
      !collection_active? &&
      filter('collection').values.compact_blank.empty?
  end
end
