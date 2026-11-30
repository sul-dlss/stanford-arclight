# frozen_string_literal: true

module SemanticSearch
  module ResultsSummary
    # Renders one search result as the labeled block of metadata the results
    # summary model sees: the title, then whichever descriptive fields the
    # record has (empty ones are left out). Everything here is already in the
    # search response (fl=*), so richer context costs prompt tokens, not Solr
    # calls.
    module DocumentDescription
      FIELDS = {
        'level' => :level_of, 'dates' => :dates_of, 'collection' => :collection_title_of,
        'within' => :series_path_of, 'repository' => :repository_of, 'extent' => :extent_of,
        'genre/form' => :genre_of, 'subjects' => :subjects_of, 'names' => :names_of,
        'description' => :description_of, 'online' => :online_of
      }.freeze

      # Per-field caps keep a page of results comfortably inside the timeout -
      # a single large collection can carry dozens of subjects and a multi-page
      # abstract.
      LIST_LIMIT = 5
      DESCRIPTION_CHARS = 300

      module_function

      def for(doc)
        details = FIELDS.filter_map do |label, reader|
          value = send(reader, doc)
          "   #{label}: #{value}" if value.present?
        end
        ([title_of(doc)] + details).join("\n")
      end

      def title_of(doc)
        Array(doc['normalized_title_ssm']).first.presence || Array(doc['title_tesim']).first.presence || doc.id
      end

      def level_of(doc)
        Array(doc['level_ssm']).first
      end

      def dates_of(doc)
        Array(doc['normalized_date_ssm']).first
      end

      # Collection records carry collection_title_tesim; components only have
      # collection_ssim. A collection's own record skips this (it would just
      # repeat the title).
      def collection_title_of(doc)
        return if collection_record?(doc)

        Array(doc['collection_title_tesim']).first.presence || Array(doc['collection_ssim']).first
      end

      # The series/sub-series a component sits in, below the collection itself.
      def series_path_of(doc)
        Array(doc['parent_unittitles_ssm']).drop(1).join(' > ').presence
      end

      def repository_of(doc)
        Array(doc['repository_ssim']).first
      end

      # e.g. "2 audiocassette(s)", "636 box(es)" - a format signal on records
      # with no genre/form terms.
      def extent_of(doc)
        Array(doc['extent_ssm']).first
      end

      def genre_of(doc)
        list(doc['genreform_ssim'])
      end

      def subjects_of(doc)
        list(doc['access_subjects_ssim'])
      end

      def names_of(doc)
        list(doc['names_coll_ssim'])
      end

      def description_of(doc)
        text = Array(doc['abstract_tesim']).presence || Array(doc['scopecontent_tesim'])
        text.join(' ').squish.truncate(DESCRIPTION_CHARS, separator: ' ').presence
      end

      def online_of(doc)
        'digitized material available online' if digitized?(doc)
      end

      def collection_record?(doc)
        Array(doc['level_ssim']).include?('Collection')
      end

      def list(values)
        Array(values).first(LIST_LIMIT).join('; ').presence
      end

      # Indexed as the strings "true"/"false", not booleans.
      def digitized?(doc)
        Array(doc['has_online_content_ssim']).map(&:to_s).include?('true')
      end
    end
  end
end
