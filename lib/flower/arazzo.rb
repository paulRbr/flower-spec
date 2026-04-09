require_relative "arazzo/source_description_loader"
require_relative "arazzo/operation_resolver"
require_relative "arazzo/criterion"
require_relative "arazzo/action"
require_relative "arazzo/parameter"
require_relative "arazzo/request_body"
require_relative "arazzo/step"
require_relative "arazzo/workflow"
require_relative "arazzo/source_description"
require_relative "arazzo/document"
require_relative "arazzo/transformer"
require_relative "arazzo/validator"

module Flower
  module Arazzo
    class Error < StandardError; end

    # @param input [String, Hash] Arazzo document (JSON/YAML string or parsed Hash)
    # @param source_descriptions [Hash{String => Hash}] Optional pre-parsed OpenAPI specs
    # @param base_path [String, nil] Directory for resolving relative source description URLs
    # @return [Hash] Flower document
    def self.to_flower(input, source_descriptions: {}, base_path: nil)
      Transformer.new(input, source_descriptions: source_descriptions, base_path: base_path).to_flower
    end
  end
end
