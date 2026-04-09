require "json"
require "spec_helper"

RSpec.describe Flower::Arazzo::Transformer do
  context "when base_path is provided and relative source are resolved via the gem" do
    it "transforms the OAuth Arazzo example into the expected Flower definition" do
      input = File.read(File.join(FIXTURES_DIR, "oauth.arazzo.yaml"))
      expected = JSON.parse(File.read(File.join(FIXTURES_DIR, "oauth.flower.json")))

      result = described_class.new(input, base_path: FIXTURES_DIR).to_flower

      expect(result).to eq(expected)
    end

    it "transforms the actions Arazzo example into the expected Flower definition" do
      input = File.read(File.join(FIXTURES_DIR, "actions.arazzo.yaml"))
      expected = JSON.parse(File.read(File.join(FIXTURES_DIR, "actions.flower.json")))

      result = described_class.new(input, base_path: FIXTURES_DIR).to_flower

      expect(result).to eq(expected)
    end
  end

  context "when source_descriptions are provided" do
    it "transforms the OAuth Arazzo example into the expected Flower definition" do
      input = File.read(File.join(FIXTURES_DIR, "oauth.arazzo.yaml"))
      expected = JSON.parse(File.read(File.join(FIXTURES_DIR, "oauth.flower.json")))
      source_descriptions = {
        "apim-auth" => File.read(File.join(FIXTURES_DIR, "oauth.openapi.yaml"))
      }
      result = described_class.new(input, source_descriptions:).to_flower

      expect(result).to eq(expected)
    end

    it "transforms the actions Arazzo example into the expected Flower definition" do
      input = File.read(File.join(FIXTURES_DIR, "actions.arazzo.yaml"))
      expected = JSON.parse(File.read(File.join(FIXTURES_DIR, "actions.flower.json")))
      source_descriptions = {
        "test-api" => File.read(File.join(FIXTURES_DIR, "actions.openapi.yaml"))
      }
      result = described_class.new(input, source_descriptions:).to_flower

      expect(result).to eq(expected)
    end
  end
end
