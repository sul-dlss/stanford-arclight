# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Searching', :js do
  context 'when not within a collection' do
    before do
      visit search_catalog_path

      # Fill in the search input with some text
      fill_in 'q', with: 'Example search query'

      click_on 'Search'
    end

    it 'groups the results by collection by default' do
      expect(page).to have_text(/Your selections:\s*Example search query/)
      expect(page).to have_css('.result-type-group .active', text: 'Grouped by collection')
      expect(page.current_url).not_to include('group=')
    end

    it 'keeps results grouped by collection after Clear all' do
      click_on('Clear all')

      expect(page).to have_current_path(search_catalog_path)
      expect(page).to have_css('.result-type-group .active', text: 'Grouped by collection')
    end
  end

  context 'when within a collection' do
    it 'does not group by collection' do
      visit solr_document_path(id: 'ars0043')
      fill_in 'q', with: 'jazz'
      click_on 'Search'
      expect(page).to have_text(/Your selections:\s*jazz/)
      expect(page).to have_css('.result-type-group .active', text: 'All results')
    end
  end

  context 'when results are limited to collections' do
    it 'does not group by collection' do
      visit arclight_engine.collections_path
      fill_in 'q', with: 'knuth'
      click_on 'Search'

      expect(page).to have_text(/Your selections:\s*knuth/)
      expect(page).to have_css('.result-type-group .active', text: 'All results')
    end
  end

  context 'when within a collection and user selects group by all collections' do
    it 'groups by collection' do
      visit solr_document_path(id: 'ars0043')
      fill_in 'q', with: 'jazz'
      select('All collections', from: 'within_collection')
      click_on 'Search'
      expect(page).to have_text(/Your selections:\s*jazz/)
      expect(page).to have_css('.result-type-group .active', text: 'Grouped by collection')
    end
  end

  context 'when a query contains a dash surrounded by spaces' do
    before do
      visit search_catalog_path
      fill_in 'q', with: 'Academy of Ancient Music - Broadway Celebration'
      click_on 'Search'
    end

    it 'returns the expected number of results' do
      expect(page).to have_text(/1 collections found/)
    end
  end
end
