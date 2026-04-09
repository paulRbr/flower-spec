module Flower
  module Arazzo
    class Transformer
      # @param input [String, Hash] Arazzo document as a JSON/YAML string or a parsed Hash.
      # @param source_descriptions [Hash{String => Hash}] Optional pre-parsed OpenAPI specs keyed
      #   by source description name. Merged on top of any specs auto-loaded from disk.
      # @param base_path [String, nil] Directory used to resolve relative source description URLs.
      def initialize(input, source_descriptions: {}, base_path: nil)
        document = Document.new(Parser.parse(input))
        loaded_specs = SourceDescriptionLoader.new(document, base_path: base_path).load
        all_specs = loaded_specs.merge(Parser.multi_parse(source_descriptions))
        operation_resolver = OperationResolver.new(all_specs)

        @builder = Flower::Builder.new(document, operation_resolver)
      end

      def to_flower
        @builder.build.to_h
      end
    end
  end
end
