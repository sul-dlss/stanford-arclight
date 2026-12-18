# frozen_string_literal: true

class SearchBuilder < Blacklight::SearchBuilder
  include Blacklight::Solr::SearchBuilderBehavior
  include BlacklightRangeLimit::RangeLimitBuilder
  include Arclight::SearchBehavior
  include SearchBehavior::DigitalContentSort

  self.default_processor_chain += %i[apply_digital_content_sort min_match_for_boolean]

  # Sets `mm` (minimum should match) to 1 based on presence of boolean operators, overriding default set in Solr.
  # The default value in the request handler (`4<90%`) allows for some non-matching clauses in
  # full-text queries, but leads to unexpected behavior when a user expects to use boolean operators for
  # more advanced search queries. Setting `mm=1` means only 1 clause needs to match, but the lucene query parser (in
  # edismax) will precompose the query strings so everything works out.
  def min_match_for_boolean(solr_parameters)
    return unless search_state.query_param.respond_to?(:match?) &&
                  search_state.query_param&.match?(/\s(AND|OR|NOT)\s/)

    solr_parameters[:mm] = '1'
  end
end
