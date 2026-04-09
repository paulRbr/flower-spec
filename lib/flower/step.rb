module Flower
  class Step
    attr_reader :id, :outputs, :request, :actions

    def initialize(id:, outputs:, request:, actions:)
      @id = id
      @outputs = outputs
      @request = request
      @actions = actions
    end

    def to_h
      {
        "id" => @id,
        "outputs" => @outputs,
        "request" => @request.to_h,
        "actions" => @actions.map(&:to_h)
      }.compact
    end
  end
end
