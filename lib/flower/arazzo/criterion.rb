module Flower
  module Arazzo
    class Criterion
      attr_reader :condition, :context, :type

      def initialize(data)
        @condition = data["condition"]
        @context = data["context"]
        @type = data["type"]
      end
    end
  end
end
