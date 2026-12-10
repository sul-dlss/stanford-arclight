# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SearchBuilder do
  subject(:search_builder) { described_class.new scope }

  let(:blacklight_config) { Blacklight::Configuration.new }
  let(:scope) do
    instance_double CatalogController, blacklight_config:, action_name: nil, search_state_class: Arclight::SearchState
  end

  describe 'group sort (provided by Arclight::SearchBehavior#add_group_sort)' do
    subject(:solr_parameters) do
      described_class.new(catalog_scope).with(query).processed_parameters
    end

    # Use the app's real config so the relevance sort is the one users get
    let(:catalog_scope) do
      instance_double CatalogController, blacklight_config: CatalogController.blacklight_config,
                                         action_name: nil, search_state_class: Arclight::SearchState
    end
    # Components in finding aid order (sort_isi), with the collection (sort_isi 0) last
    let(:component_order_collection_last) { 'map(sort_isi,0,0,2147483647) asc' }

    context 'when grouped results have no query and are sorted by relevance' do
      let(:query) { { q: '', group: 'true', sort: 'relevance' } }

      it 'lists the components of each collection in order with the collection last' do
        expect(solr_parameters['group.sort']).to eq(component_order_collection_last)
      end
    end

    context 'when grouped results have no query and no sort (defaults to relevance)' do
      let(:query) { { q: '', group: 'true' } }

      it 'lists the components of each collection in order with the collection last' do
        expect(solr_parameters['group.sort']).to eq(component_order_collection_last)
      end
    end

    context 'when grouped results have a query' do
      let(:query) { { q: 'a query', group: 'true' } }

      it 'does not set the group.sort solr parameter' do
        expect(solr_parameters['group.sort']).to be_nil
      end
    end

    context 'when results are not grouped' do
      let(:query) { { q: '', group: 'false', sort: 'relevance' } }

      it 'does not set the group.sort solr parameter' do
        expect(solr_parameters['group.sort']).to be_nil
      end
    end
  end

  describe '#min_match_for_boolean' do
    subject(:solr_parameters) do
      search_builder.with(query).processed_parameters
    end

    context 'when query has a boolean operator' do
      let(:query) { { q: 'archives AND (recorded OR sound)' } }

      it 'sets min match to 1' do
        expect(solr_parameters[:mm]).to eq('1')
      end
    end

    context 'when query has no boolean operator' do
      let(:query) { { q: 'archives' } }

      it 'does not set min match' do
        expect(solr_parameters[:mm]).to be_nil
      end
    end
  end

  describe '#apply_digital_content_sort' do
    subject(:solr_parameters) do
      search_builder.with(query).processed_parameters
    end

    context 'when browsing digital content from a collection page' do
      let(:query) { { q: '', f: { access: ['digital_content'], collection: ['collection_id'] }, sort: 'relevance' } }

      it 'sets the sort order to put the collection last' do
        expect(solr_parameters['sort']).to eq('if(eq(sort_isi,0),0,div(1,field(sort_isi))) desc')
      end
    end

    context 'when not browsing digital content from a collection page' do
      let(:query) { { q: '', f: { access: ['digital_content'], sort: 'relevance' } } }

      it 'sets the sort order to put the collection last' do
        expect(solr_parameters['sort']).to be_nil
      end
    end
  end
end
