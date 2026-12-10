# frozen_string_literal: true

# A version of the ArcLight/Blacklight search bar that only shows the text input.
class LandingPageSearchBarComponent < Arclight::SearchBarComponent
  def with_search_button
    render SearchButtonComponent.new(id: "#{@prefix}search", text: scoped_t('submit'))
  end
end
