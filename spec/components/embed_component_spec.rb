# frozen_string_literal: true

require 'rails_helper'

RSpec.describe EmbedComponent, type: :component do
  subject(:component) { described_class.new(presenter: presenter) }

  let(:presenter) do
    Blacklight::DocumentPresenter.new(document, request_context)
  end
  let(:blacklight_config) { Blacklight::Configuration.new }
  let(:request_context) { double('View context', blacklight_config: blacklight_config) } # rubocop:disable RSpec/VerifiedDoubles
  let(:document) do
    SolrDocument.new(id: 'abc123',
                     digital_objects_ssm: ['{"label":"Preparing books for publication (3)","href":"jp131ht4213"}'])
  end

  before do
    render_inline(component)
  end

  it 'renders the embeddable resource' do
    expect(page).to have_text('Preparing books for publication (3)')
  end

  describe '#embeddable_resources' do
    it 'selects the first embeddable resource' do
      expect(component.embeddable_resources.first.href).to eq('https://purl.stanford.edu/jp131ht4213')
    end
  end

  context 'when files from the same <daogrp> share a label' do
    let(:document) do
      SolrDocument.new(id: 'abc123',
                       digital_objects_ssm: [
                         { label: 'Concert', href: 'https://purl.stanford.edu/bd707jr8598',
                           role: 'audio-streaming' }.to_json,
                         { label: 'Concert', href: 'ARS0025_001_a_pm.wav', role: 'audio-master' }.to_json,
                         { label: 'Websites', href: 'https://swap.stanford.edu/was/*/example.com',
                           role: 'text-data' }.to_json,
                         { label: 'Websites', href: 'https://swap.stanford.edu/was/*/example.org',
                           role: 'text-data' }.to_json
                       ])
    end

    it 'adds the role, or a number when the role does not tell them apart' do
      links = page.all('.digital-object-list a').map(&:text)
      expect(links).to eq ['Concert (audio-streaming)', 'Concert (audio-master)', 'Websites (1)', 'Websites (2)']
    end
  end
end
