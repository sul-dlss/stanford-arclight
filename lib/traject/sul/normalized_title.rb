# frozen_string_literal: true

module Sul
  ##
  # Join the title and date, e.g., "My Title, 1990-2000", using ArcLight's
  # normalization (which also handles titles with formatting markup).
  # Some EAD components in SUL finding aids lack both a title and date, so
  # use a placeholder instead of raising Arclight::Exceptions::TitleNotFound.
  class NormalizedTitle < Arclight::NormalizedTitle
    private

    def normalize
      result = [title, date].compact.join(', ')
      result = '[NO TITLE PROVIDED]' if result.blank?

      result
    end
  end
end
