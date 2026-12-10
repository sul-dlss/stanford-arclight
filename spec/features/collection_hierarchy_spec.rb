# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Collection hierarchy' do
  let(:target_id) { 'ars0043_aspace_ref333_osc' }

  it 'passes the targeted component to the nested hierarchy frames' do
    visit hierarchy_solr_document_path(id: 'ars0043', target_id:, hierarchy: true)

    expect(page).to have_css('turbo-frame#al-hierarchy-ars0043 ul.documents li')
    expect(page).to have_css("turbo-frame[src*='target_id=#{target_id}']", visible: :all)
  end

  it "highlights the targeted component within its parent's hierarchy" do
    visit hierarchy_solr_document_path(id: 'ars0043_aspace_ref53_1ih', target_id:, hierarchy: true)

    expect(page).to have_css('li.al-hierarchy-highlight', text: 'Concert Recordings 7401-7510:')
  end

  it 'links to the hierarchy for the current component from the sidebar' do
    visit solr_document_path(id: target_id)

    expect(page).to have_css(
      "#collection-context turbo-frame[src*='target_id=#{target_id}']", visible: :all
    )
  end
end
