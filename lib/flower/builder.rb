module Flower
  class Builder
    # HTTP Content-Type header
    CONTENT_TYPE = "Content-Type"

    def initialize(document, operation_resolver)
      @document = document
      @operation_resolver = operation_resolver
    end

    # Returns a Flower::Document representing the transformed workflow set.
    def build
      Flower::Document.new(
        id: derive_id,
        title: @document.title,
        description: @document.description,
        flows: @document.workflows.map { |workflow| build_flow(workflow) }
      )
    end

    private

    def derive_id
      return slugify(@document.title) if @document.title

      "workflow-set"
    end

    def slugify(string)
      string.downcase.gsub(/[^a-z0-9]+/, "-").gsub(/\A-|-\z/, "")
    end

    # ------------------------------------------------------------------
    # Flow
    # ------------------------------------------------------------------

    def build_flow(workflow)
      Flower::Flow.new(
        id: workflow.id,
        description: workflow.description,
        inputs: workflow.inputs,
        outputs: workflow.outputs,
        steps: workflow.steps.map { |step| build_step(step, workflow) }
      )
    end

    # ------------------------------------------------------------------
    # Step
    # ------------------------------------------------------------------

    def build_step(step, workflow)
      Flower::Step.new(
        id: step.id,
        outputs: step.outputs,
        request: build_request(step),
        actions: build_actions(step, workflow)
      )
    end

    def build_request(step)
      http_method, url = @operation_resolver.resolve(step)
      url = replace_path_parameters(url, step.parameters_for("path"))

      Flower::Request.new(
        method: http_method,
        url: url,
        headers: flower_headers(step.parameters_for("header"), step.request_body&.content_type),
        query: expression_map_from_parameters(step.parameters_for("query")),
        body: step.request_body&.payload
      )
    end

    def flower_headers(arazzo_headers, arazzo_content_type = nil)
      headers = expression_map_from_parameters(arazzo_headers)

      if arazzo_content_type
        headers ||= {}
        headers[CONTENT_TYPE] = arazzo_content_type
      end

      headers
    end

    # ------------------------------------------------------------------
    # Path parameters
    # ------------------------------------------------------------------

    def replace_path_parameters(url, path_parameters)
      path_parameters.reduce(url) do |result, parameter|
        result.gsub("{#{parameter.name}}", parameter.value)
      end
    end

    # ------------------------------------------------------------------
    # Expression maps
    # ------------------------------------------------------------------

    # Converts a list of Arazzo Parameters into a Flower expressionMap { name => value }.
    def expression_map_from_parameters(parameters)
      return nil if parameters.empty?

      parameters.each_with_object({}) do |parameter, expression_map|
        expression_map[parameter.name] = parameter.value
      end
    end

    # ------------------------------------------------------------------
    # Actions
    # ------------------------------------------------------------------

    # Maps Arazzo onSuccess / onFailure arrays to Flower action objects.
    # Step-level actions take precedence over workflow-level defaults.
    # A default NextAction is appended when no success actions are produced.
    def build_actions(step, workflow)
      success_actions = (step.on_success || workflow.success_actions)
        .filter_map { |action| build_success_action(action) }
      failure_actions = (step.on_failure || workflow.failure_actions)
        .filter_map { |action| build_failure_action(action) }

      all_actions = success_actions + failure_actions
      all_actions << Flower::NextAction.new if success_actions.empty?
      all_actions
    end

    def build_success_action(action)
      case action.type
      when "goto" then Flower::GotoAction.new(target_step: action.target_id, when_condition: action.when_condition)
      when "end" then Flower::EndAction.new(when_condition: action.when_condition)
      end
    end

    def build_failure_action(action)
      case action.type
      when "retry"
        Flower::RetryAction.new(
          wait: action.retry_after&.to_i,
          max_retry: action.retry_limit&.to_i,
          when_condition: action.when_condition
        )
      when "goto" then Flower::GotoAction.new(target_step: action.target_id, when_condition: action.when_condition)
      when "end" then Flower::EndAction.new(when_condition: action.when_condition)
      end
    end
  end
end
