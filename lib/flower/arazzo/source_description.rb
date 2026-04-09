module Flower
  module Arazzo
    class SourceDescription
      attr_reader :name, :url, :type

      def initialize(data)
        @name = data["name"]
        @url = data["url"].to_s
        @type = data["type"]
      end

      def openapi?
        @type == "openapi"
      end

      def relative_file_url?
        !@url.match?(%r{\Ahttps?://})
      end
    end
  end
end
