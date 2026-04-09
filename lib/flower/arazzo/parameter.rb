module Flower
  module Arazzo
    class Parameter
      attr_reader :name, :location, :value

      def initialize(data)
        @name = data["name"]
        @location = data["in"]
        @value = data["value"].to_s
      end
    end
  end
end
