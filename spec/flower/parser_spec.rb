require "spec_helper"

RSpec.describe Flower::Parser do
  describe "#parse" do
    it "returns a Hash argument unchanged without parsing" do
      hash = {"arazzo" => "1.0.0"}
      expect(described_class.parse(hash)).to equal(hash)
    end

    it "returns a JSON string parsed into a Hash" do
      json = '{"arazzo": "1.0.0"}'
      expect(described_class.parse(json)).to eq({"arazzo" => "1.0.0"})
    end

    it "returns a YAML string parsed into a Hash" do
      yaml = "arazzo: 1.0.0"
      expect(described_class.parse(yaml)).to eq({"arazzo" => "1.0.0"})
    end

    it "raises ArgumentError for unsupported input types" do
      expect { described_class.parse(42) }.to raise_error(ArgumentError, /Hash/)
    end
  end

  describe ".multi_parse" do
    it "returns a Hash argument unchanged without parsing" do
      inputs = {"foo" => {"arazzo" => "1.0.0"}}

      expect(described_class.multi_parse(inputs)).to eq({"foo" => {"arazzo" => "1.0.0"}})
    end

    it "raises ArgumentError for unsupported input types" do
      inputs = {"foo" => 42}

      expect { described_class.multi_parse(inputs) }.to raise_error(ArgumentError, /Hash/)
    end
  end
end
