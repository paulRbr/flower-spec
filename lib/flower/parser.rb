require "json"
require "yaml"

module Flower
  class Parser
    def self.parse(input)
      new(input).parse
    end

    def initialize(input)
      @input = input
    end

    def parse
      case @input
      when Hash then @input
      when String then parse_string(@input)
      else raise ArgumentError, "Input must be a String (JSON/YAML) or Hash, got #{@input.class}"
      end
    end

    def self.multi_parse(inputs = {})
      inputs.transform_values { |input| parse(input) }
    end

    private

    def parse_string(content)
      JSON.parse(content)
    rescue JSON::ParserError
      YAML.safe_load(content, permitted_classes: [])
    end
  end
end
