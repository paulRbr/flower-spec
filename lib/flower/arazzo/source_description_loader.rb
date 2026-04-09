module Flower
  module Arazzo
    class SourceDescriptionLoader
      def initialize(document, base_path:)
        @document = document
        @base_path = base_path
      end

      # Auto-loads OpenAPI source descriptions whose URL is a relative file path.
      # Returns a Hash of { name => parsed_spec_hash }.
      def load
        return {} unless @base_path

        @document.source_descriptions.each_with_object({}) do |source_description, loaded_specs|
          next unless source_description.openapi? && source_description.relative_file_url?

          file_path = File.expand_path(source_description.url, @base_path)
          next unless File.exist?(file_path)

          loaded_specs[source_description.name] = Parser.parse(File.read(file_path))
        end
      end
    end
  end
end
