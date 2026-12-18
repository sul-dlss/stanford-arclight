# frozen_string_literal: true

require 'rails_helper'
require 'traject/sul/digital_objects'

RSpec.describe Sul::DigitalObjects do
  describe '.linkable_href?' do
    it 'accepts URLs and druids' do
      expect(described_class.linkable_href?('https://purl.stanford.edu/bd707jr8598')).to be true
      expect(described_class.linkable_href?(' http://example.com/file.mp3 ')).to be true
      expect(described_class.linkable_href?('bd707jr8598')).to be true
    end

    it 'rejects filenames and blanks' do
      expect(described_class.linkable_href?('ARS0025_001_a_pm.wav')).to be false
      expect(described_class.linkable_href?('')).to be false
      expect(described_class.linkable_href?(nil)).to be false
    end
  end

  describe 'indexing with the SUL traject config' do
    subject(:collection) { indexer.map_record(record) }

    let(:indexer) do
      Traject::Indexer::NokogiriIndexer.new.tap do |indexer|
        indexer.settings { provide 'repository', 'ars' }
        indexer.load_config_file(Rails.root.join('lib/traject/sul_config.rb').to_s)
      end
    end
    let(:record) { Arclight::Traject::EadReader.new(StringIO.new(ead), indexer.settings).to_a.first }
    let(:components) { collection['components'].index_by { |component| component['ref_ssi'].first } }
    let(:ead) do
      <<~XML
        <ead xmlns="urn:isbn:1-931666-22-9" xmlns:xlink="http://www.w3.org/1999/xlink">
          <eadheader><eadid>test0001</eadid><filedesc><titlestmt><titleproper>Test</titleproper></titlestmt></filedesc></eadheader>
          <archdesc level="collection">
            <did><unittitle>Test collection</unittitle><unitid>TEST0001</unitid><unitdate>1962</unitdate></did>
            <dsc>
              <c id="files_only" level="file">
                <did><unittitle>Preservation files only</unittitle></did>
                <daogrp xlink:title="Magnificat" xlink:type="extended">
                  <daoloc xlink:href="ARS0025_001_a_pm.wav" xlink:role="audio-master" xlink:type="locator"/>
                  <daoloc xlink:href="ARS0025_001_a_sl.mp3" xlink:role="audio-streaming" xlink:type="locator"/>
                </daogrp>
              </c>
              <c id="mixed" level="file">
                <did><unittitle>Preservation file and access copy</unittitle></did>
                <daogrp xlink:title="Concert" xlink:type="extended">
                  <daoloc xlink:href="ARS0025_002_a_pm.wav" xlink:role="audio-master" xlink:type="locator"/>
                  <daoloc xlink:href="https://purl.stanford.edu/bd707jr8598" xlink:role="audio-streaming" xlink:type="locator"/>
                </daogrp>
              </c>
              <c id="druid" level="file">
                <did><unittitle>Druid</unittitle><dao xlink:href="tm958td8599" xlink:title="Reel 2" xlink:type="simple"/></did>
              </c>
              <c id="filename" level="file">
                <did><unittitle>Filename</unittitle><dao xlink:href="ARS0035_01.wav" xlink:title="Reel 1" xlink:type="simple"/></did>
              </c>
            </dsc>
          </archdesc>
        </ead>
      XML
    end

    def objects(doc)
      Array(doc['digital_objects_ssm']).map { |json| JSON.parse(json)['href'] }
    end

    it 'drops digital objects that are only filenames' do
      expect(components['files_only']).not_to have_key('digital_objects_ssm')
      expect(objects(components['filename'])).to be_empty
    end

    it 'keeps the URL from a group that also lists filenames' do
      expect(objects(components['mixed'])).to eq ['https://purl.stanford.edu/bd707jr8598']
    end

    it 'keeps druids' do
      expect(objects(components['druid'])).to eq ['tm958td8599']
    end

    it 'marks only components with a linkable object as online' do
      online = components.transform_values { |component| component['has_online_content_ssim'] }
      expect(online).to eq('files_only' => [false], 'mixed' => [true], 'druid' => [true], 'filename' => [false])
    end

    it 'counts only linkable objects for the collection' do
      expect(collection['has_online_content_ssim']).to eq [true]
      expect(collection['online_item_count_is']).to eq [2]
    end
  end
end
