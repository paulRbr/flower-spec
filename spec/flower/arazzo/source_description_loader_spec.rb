require "spec_helper"

RSpec.describe Flower::Arazzo::SourceDescriptionLoader do
  def make_document(source_descriptions)
    Flower::Arazzo::Document.new({
      "info" => {"title" => "T", "version" => "1"},
      "sourceDescriptions" => source_descriptions,
      "workflows" => []
    })
  end

  it "returns an empty hash when base_path is nil" do
    document = make_document([{"name" => "api", "url" => "./api.yaml", "type" => "openapi"}])
    expect(described_class.new(document, base_path: nil).load).to eq({})
  end

  it "skips source descriptions with an absolute URL" do
    document = make_document([{"name" => "api", "url" => "https://example.com/api.yaml", "type" => "openapi"}])
    expect(described_class.new(document, base_path: FIXTURES_DIR).load).to eq({})
  end

  it "skips source descriptions whose file does not exist" do
    document = make_document([{"name" => "api", "url" => "./nonexistent.yaml", "type" => "openapi"}])
    expect(described_class.new(document, base_path: FIXTURES_DIR).load).to eq({})
  end
end
