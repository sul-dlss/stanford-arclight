# frozen_string_literal: true

require 'json'

module Sul
  ##
  # Decide which digital objects in an EAD readers can open.
  #
  # ArchivesSpace exports every published file version of a digital object as a <dao>, or
  # as a <daoloc> in a <daogrp>. Some of these record preservation files by filename only
  # (e.g. href="ARS0025_001_a_pm.wav" with role="audio-master"), which is valid EAD but
  # not a link anyone can follow. ArcLight indexes them all, so we keep only the objects
  # whose href is a URL, or a druid that DigitalObject turns into a Purl URL.
  module DigitalObjects
    DRUID = /\A[a-z]{2}\d{3}[a-z]{2}\d{4}\z/

    module_function

    def linkable_href?(href)
      href = href.to_s.strip
      href.match?(%r{\Ahttps?://\S}i) || href.match?(DRUID)
    end

    # @param element [Nokogiri::XML::Element] a <dao> or a <daogrp>
    def linkable_element?(element)
      locators = element.name == 'daogrp' ? element.xpath('./daoloc') : [element]
      locators.any? { |locator| linkable_href?(href(locator)) }
    end

    # The <dao> and <daogrp> elements in a record that readers can open
    def linkable_elements(record, xpath)
      record.xpath(xpath).select { |element| linkable_element?(element) }
    end

    # Bring ArcLight's digital object fields in line with the linkable objects
    # @param xpath [String] the elements ArcLight counts as online content for this record
    def filter!(record, output_hash, xpath:)
      output_hash['digital_objects_ssm']&.select! { |json| linkable_href?(JSON.parse(json)['href']) }
      output_hash.delete('digital_objects_ssm') if output_hash['digital_objects_ssm'] == []

      output_hash['has_online_content_ssim'] = [linkable_elements(record, xpath).any?]
    end

    def href(element)
      (element.attributes['href'] || element.attributes['xlink:href'])&.value
    end
  end
end
