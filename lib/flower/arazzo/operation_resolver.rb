module Flower
  module Arazzo
    class OperationResolver
      HTTP_METHODS = %w[get post put patch delete head options trace].freeze

      SOURCE_DESCRIPTION_NAME = /{?\$sourceDescriptions\.([A-Za-z0-9_-]+)\.([^\s}]+)/

      def initialize(source_descriptions)
        @source_descriptions = source_descriptions
      end

      def resolve(step)
        if step.operation_id
          resolve_by_operation_id(step.operation_id)
        elsif step.operation_path
          resolve_by_operation_path(step.operation_path)
        elsif step.workflow_id
          ["GET", "{workflow:#{step.workflow_id}}"]
        else
          ["GET", "{unknown}"]
        end
      end

      private

      # Walks all loaded source descriptions searching for a matching operationId.
      # Falls back to a transparent placeholder when the operationId is not found.
      def resolve_by_operation_id(operation_id)
        source_name, source_operation_id = resolve_source_description(operation_id)
        sources = @source_descriptions

        if source_name
          sources = @source_descriptions.slice(source_name)
          operation_id = source_operation_id
        end

        sources.each_value do |definition|
          next unless definition.is_a?(Hash) && definition["paths"]

          definition["paths"].each do |path, path_item|
            next unless path_item.is_a?(Hash)

            HTTP_METHODS.each do |http_method|
              operation = path_item[http_method]
              next unless operation.is_a?(Hash) && operation["operationId"] == operation_id

              return [http_method.upcase, base_url(definition) + path]
            end
          end
        end

        ["GET", "{#{operation_id}}"]
      end

      # Decodes an Arazzo operationPath JSON Pointer (e.g. `source#/paths/~1pets~1{id}/get`)
      # into an [HTTP method, URL path] pair without requiring the source spec to be loaded.
      def resolve_by_operation_path(operation_path)
        source, json_pointer = operation_path.split("#", 2)
        source_name, _ = resolve_source_description(source) || source

        if json_pointer
          segments = json_pointer.split("/").reject(&:empty?)

          if segments.length >= 3 && segments[0] == "paths"
            http_method = segments.last
            path_segments = segments[1..-2].map { |segment| segment.gsub("~1", "/").gsub("~0", "~") }
            path = path_segments.join
            path = "/#{path}" unless path.start_with?("/")
            definition = @source_descriptions[source_name]
            return [http_method.upcase, base_url(definition) + path]
          end
        end

        ["GET", "{#{operation_path}}"]
      end

      def resolve_source_description(operation_id_or_path)
        md = operation_id_or_path.match(SOURCE_DESCRIPTION_NAME)

        if md
          [md[1], md[2]]
        end
      end

      # Returns the base URL from the first entry in the OpenAPI servers array,
      # stripping any trailing slash to avoid double slashes when concatenating.
      def base_url(definition)
        return "" unless definition.is_a?(Hash)

        definition.dig("servers", 0, "url").to_s.chomp("/")
      end
    end
  end
end
