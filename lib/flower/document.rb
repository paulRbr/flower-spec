module Flower
  class Document
    FLOWER_VERSION = "0.1"

    attr_reader :id, :title, :description, :flows

    def initialize(id:, title:, description:, flows:)
      @id = id
      @title = title
      @description = description
      @flows = flows
    end

    def to_h
      {
        "flower" => FLOWER_VERSION,
        "id" => @id,
        "title" => @title,
        "description" => @description,
        "flows" => @flows.map(&:to_h)
      }.compact
    end
  end
end
