module Flower
  module Arazzo
    class Workflow
      attr_reader :id

      def initialize(data)
        @data = data
        @id = data["workflowId"]
      end

      def description
        @data["description"] || @data["summary"]
      end

      def inputs
        @data["inputs"]
      end

      def outputs
        @data["outputs"]
      end

      def steps
        (@data["steps"] || []).map { |raw| Step.new(raw) }
      end

      def success_actions
        (@data["successActions"] || []).map { |raw| Action.new(raw) }
      end

      def failure_actions
        (@data["failureActions"] || []).map { |raw| Action.new(raw) }
      end
    end
  end
end
