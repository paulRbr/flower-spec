module Flower
  class Request
    attr_reader :method, :url, :headers, :query, :body

    def initialize(method:, url:, headers: nil, query: nil, body: nil)
      @method = method
      @url = url
      @headers = headers
      @query = query
      @body = body
    end

    def to_h
      {
        "method" => @method,
        "url" => @url,
        "headers" => @headers,
        "query" => @query,
        "body" => @body
      }.compact
    end
  end
end
