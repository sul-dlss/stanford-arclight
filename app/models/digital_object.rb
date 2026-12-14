# frozen_string_literal: true

require 'addressable/uri'

##
# Arclight::DigitalObject with the href normalized to a usable Purl URL
# Demo data href sometimes only contains the ID
class DigitalObject < Arclight::DigitalObject
  def self.from_json(json)
    object_data = JSON.parse(json)
    new(label: object_data['label'], href: normalize_href(object_data['href']), role: object_data['role'])
  end

  # Make a usable Purl URL from whatever happens to be in
  # the DigitalObject href in the sample data.
  # Ideally, this value would be consistent, but it is not currently.
  def self.normalize_href(href)
    href = href.strip
    # Some complete Purl URLs do not use https, convert them
    href = href.gsub('http://', 'https://') if href.match?(%r{https?://purl.stanford.edu})
    # Some hrefs contain only a druid, convert them to a complete Purl URL
    href = "https://purl.stanford.edu/#{href}" if href.match?(/^([a-z]{2})(\d{3})([a-z]{2})(\d{4})$/)

    Addressable::URI.parse(href).normalize.to_s
  rescue Addressable::URI::InvalidURIError
    href
  end
end
