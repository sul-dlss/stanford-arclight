# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SearchState do
  subject(:search_state) { described_class.new(params, CatalogController.blacklight_config, controller) }

  let(:controller) do
    CatalogController.new.tap do |c|
      c.request = ActionDispatch::TestRequest.create
      c.action_name = 'index'
    end
  end

  describe '#grouped?' do
    context 'without a group param or filters' do
      let(:params) { { q: 'jazz' } }

      it { is_expected.to be_grouped }
    end

    context 'when "All collections" is chosen from a collection page (an empty collection filter)' do
      let(:params) { { q: 'jazz', f: { collection: [''] } } }

      it { is_expected.to be_grouped }
    end

    context 'when the search is limited to a collection' do
      let(:params) { { q: 'jazz', f: { collection: ['Ambassador Auditorium Collection'] } } }

      it { is_expected.not_to be_grouped }
    end

    context 'when the search is limited to collections only' do
      let(:params) { { q: 'jazz', f: { collections: ['only'] } } }

      it { is_expected.not_to be_grouped }
    end

    context 'when the user chose "All results"' do
      let(:params) { { q: 'jazz', group: 'false' } }

      it { is_expected.not_to be_grouped }
    end
  end
end
