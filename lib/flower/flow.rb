module Flower
  class Flow
    attr_reader :id, :description, :inputs, :outputs, :steps

    def initialize(id:, description:, inputs:, outputs:, steps:)
      @id = id
      @description = description
      @inputs = inputs
      @outputs = outputs
      @steps = steps
    end

    def to_h
      {
        "id" => @id,
        "description" => @description,
        "inputs" => @inputs,
        "outputs" => @outputs,
        "steps" => @steps.map(&:to_h)
      }.compact
    end
  end
end
