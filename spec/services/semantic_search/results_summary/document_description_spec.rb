# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SemanticSearch::ResultsSummary::DocumentDescription do
  subject(:description) { described_class.for(SolrDocument.new(fields)) }

  context 'with a collection record' do
    let(:fields) do
      {
        id: 'ars0129',
        normalized_title_ssm: ['Riverwalk Jazz Collection, 1987-2012'],
        collection_title_tesim: ['Riverwalk Jazz Collection, 1987-2012'],
        level_ssm: ['collection'], level_ssim: ['Collection'],
        normalized_date_ssm: ['1987-2012'],
        repository_ssim: ['Archive of Recorded Sound'],
        extent_ssm: ['265 box(es)'],
        genreform_ssim: ['Radio programs'],
        access_subjects_ssim: %w[Jazz Ragtime Swing Dixieland Boogie Bebop],
        names_coll_ssim: ['Cullum, Jim'],
        abstract_tesim: ["From 1989 to 2012, Riverwalk Jazz educated public radio listeners. #{'More. ' * 100}"],
        has_online_content_ssim: ['false']
      }
    end

    it 'lists the descriptive fields under the title' do
      expect(description.lines.first.chomp).to eq 'Riverwalk Jazz Collection, 1987-2012'
      expect(description).to include('level: collection', 'dates: 1987-2012',
                                     'repository: Archive of Recorded Sound', 'extent: 265 box(es)',
                                     'genre/form: Radio programs', 'names: Cullum, Jim')
    end

    it 'does not repeat its own title as the collection' do
      expect(description).not_to include('collection: ')
    end

    it 'caps list fields and the description length' do
      expect(description).to include('subjects: Jazz; Ragtime; Swing; Dixieland; Boogie')
      expect(description).not_to include('Bebop')
      description_line = description.lines.find { |line| line.include?('description:') }
      expect(description_line.strip.delete_prefix('description: ').length).to be <= 300
    end

    it 'leaves out the online flag when nothing is digitized' do
      expect(description).not_to include('online:')
    end
  end

  context 'with a component' do
    let(:fields) do
      {
        id: 'ars0129_aspace_ref4979_ena',
        normalized_title_ssm: ['JazzFax'],
        level_ssm: ['File'], level_ssim: ['File'],
        collection_ssim: ['Riverwalk Jazz Collection, 1987-2012'],
        parent_unittitles_ssm: ['Riverwalk Jazz Collection, 1987-2012', 'Marketing & promotion', 'Publicity'],
        has_online_content_ssim: ['true']
      }
    end

    it 'names its collection and the series it sits in' do
      expect(description).to include('collection: Riverwalk Jazz Collection, 1987-2012',
                                     'within: Marketing & promotion > Publicity')
    end

    it 'flags digitized material indexed as the string "true"' do
      expect(description).to include('online: digitized material available online')
    end

    it 'omits fields the record does not have' do
      expect(description).not_to include('dates:', 'subjects:', 'description:')
    end
  end
end
