module Flower
  module Arazzo
    class Step
      attr_reader :id, :operation_id, :operation_path, :workflow_id, :outputs

      def initialize(data)
        @data = data
        @id = data["stepId"]
        @operation_id = data["operationId"]
        @operation_path = data["operationPath"]
        @workflow_id = data["workflowId"]
        @outputs = data["outputs"]
      end

      def parameters_for(location)
        all_parameters.select { |parameter| parameter.location == location }
      end

      def request_body
        return nil unless @data["requestBody"]

        RequestBody.new(@data["requestBody"])
      end

      # Returns nil when the key is absent in the source data, allowing callers to
      # fall back to workflow-level default actions.
      def on_success
        return nil unless @data.key?("onSuccess")

        @data["onSuccess"].map { |raw| Action.new(raw) }
      end

      def on_failure
        return nil unless @data.key?("onFailure")

        @data["onFailure"].map { |raw| Action.new(raw) }
      end

      private

      def all_parameters
        (@data["parameters"] || []).map { |raw| Parameter.new(raw) }
      end
    end
  end
end
