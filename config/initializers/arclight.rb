# frozen_string_literal: true

# ArcLight 2 groups search results by collection by default. Keep our existing
# behavior: results are grouped only when the search form or toggle asks for it.
Arclight::Engine.config.default_grouped_results = false
