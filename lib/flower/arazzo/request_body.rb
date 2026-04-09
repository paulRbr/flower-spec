module Flower
  module Arazzo
    class RequestBody
      def initialize(data)
        @data = data
      end

      def content_type
        @data["contentType"]
      end

      def payload
        @data["payload"]
      end
    end
  end
end
