module Flower
  module Arazzo
    class Document
      attr_reader :title, :description

      def initialize(data)
        @data = data
        @title = @data.dig("info", "title")
        @description = @data.dig("info", "description")
      end

      def source_descriptions
        (@data["sourceDescriptions"] || []).map { |raw| SourceDescription.new(raw) }
      end

      def workflows
        (@data["workflows"] || []).map { |raw| Workflow.new(raw) }
      end
    end
  end
end
