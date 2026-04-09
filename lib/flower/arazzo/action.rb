module Flower
  module Arazzo
    class Action
      attr_reader :type, :step_id, :workflow_id, :retry_after, :retry_limit

      def initialize(data)
        @type = data["type"]
        @step_id = data["stepId"]
        @workflow_id = data["workflowId"]
        @retry_after = data["retryAfter"]
        @retry_limit = data["retryLimit"]
        @criteria = (data["criteria"] || []).map { |raw| Criterion.new(raw) }
      end

      def target_id
        @step_id || @workflow_id
      end

      # Joins all criterion conditions with && for use as a Flower `when` expression.
      # Returns nil when no criteria are defined.
      def when_condition
        conditions = @criteria.filter_map(&:condition)
        return nil if conditions.empty?

        conditions.join(" && ")
      end
    end
  end
end
