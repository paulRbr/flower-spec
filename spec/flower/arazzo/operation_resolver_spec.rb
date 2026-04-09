require "spec_helper"

RSpec.describe Flower::Arazzo::OperationResolver do
  def make_step(data)
    Flower::Arazzo::Step.new(data.merge("stepId" => "s"))
  end

  it "returns a placeholder when no operation identifiers are present" do
    expect(described_class.new({}).resolve(make_step({}))).to eq(["GET", "{unknown}"])
  end

  it "returns a placeholder when operationPath has no JSON Pointer fragment" do
    step = make_step({"operationPath" => "source-only"})
    expect(described_class.new({}).resolve(step)).to eq(["GET", "{source-only}"])
  end

  it "returns a placeholder when the operationPath pointer does not start with /paths" do
    step = make_step({"operationPath" => "src#/operations/myOp"})
    expect(described_class.new({}).resolve(step)).to eq(["GET", "{src#/operations/myOp}"])
  end

  it "resolves operationPath to a relative path when the source has no servers" do
    step = make_step({"operationPath" => "src#/paths/items/get"})
    expect(described_class.new({}).resolve(step)).to eq(["GET", "/items"])
  end

  it "resolves operationPath to an absolute URL using the source servers base URL" do
    step = make_step({"operationPath" => "api#/paths/~1items/get"})
    definition = {"servers" => [{"url" => "https://api.example.com"}]}
    expect(described_class.new({"api" => definition}).resolve(step)).to eq(["GET", "https://api.example.com/items"])
  end

  it "resolves operationPath to an absolute URL using the target source (with its name) servers base URL" do
    step = make_step({"operationPath" => "{$sourceDescriptions.bump.url}#/paths/~1items/get"})
    definition_example_com = {
      "servers" => [{"url" => "https://api.example.com"}],
      "paths" => {"/items" => {"get" => {"operationId" => "list-items"}}}
    }
    definition_bump_sh = {
      "servers" => [{"url" => "https://api.bump.sh"}],
      "paths" => {"/items" => {"get" => {"operationId" => "list-items"}}}
    }
    expect(described_class.new({"api" => definition_example_com, "bump" => definition_bump_sh}).resolve(step)).to eq(["GET", "https://api.bump.sh/items"])
  end

  it "resolves operationId to an absolute URL using the source servers base URL" do
    step = make_step({"operationId" => "list-items"})
    definition = {
      "servers" => [{"url" => "https://api.example.com"}],
      "paths" => {"/items" => {"get" => {"operationId" => "list-items"}}}
    }
    expect(described_class.new({"api" => definition}).resolve(step)).to eq(["GET", "https://api.example.com/items"])
  end

  it "resolves operationId to an absolute URL using the target source (with its name) servers base URL" do
    step = make_step({"operationId" => "$sourceDescriptions.bump.list-items"})
    definition_example_com = {
      "servers" => [{"url" => "https://api.example.com"}],
      "paths" => {"/items" => {"get" => {"operationId" => "list-items"}}}
    }
    definition_bump_sh = {
      "servers" => [{"url" => "https://api.bump.sh"}],
      "paths" => {"/items" => {"get" => {"operationId" => "list-items"}}}
    }
    expect(described_class.new({"api" => definition_example_com, "bump" => definition_bump_sh}).resolve(step)).to eq(["GET", "https://api.bump.sh/items"])
  end

  it "resolves operationId to a relative path when the source has no servers" do
    step = make_step({"operationId" => "list-items"})
    definition = {"paths" => {"/items" => {"get" => {"operationId" => "list-items"}}}}
    expect(described_class.new({"api" => definition}).resolve(step)).to eq(["GET", "/items"])
  end

  it "strips trailing slash from the base URL to avoid double slashes" do
    step = make_step({"operationId" => "list-items"})
    definition = {
      "servers" => [{"url" => "https://api.example.com/"}],
      "paths" => {"/items" => {"get" => {"operationId" => "list-items"}}}
    }
    expect(described_class.new({"api" => definition}).resolve(step)).to eq(["GET", "https://api.example.com/items"])
  end

  it "returns a placeholder when the source description has no paths key" do
    step = make_step({"operationId" => "myOp"})
    expect(described_class.new({"api" => {}}).resolve(step)).to eq(["GET", "{myOp}"])
  end

  it "returns a placeholder when a path item in the spec is not a Hash" do
    step = make_step({"operationId" => "myOp"})
    definition = {"paths" => {"/items" => nil}}
    expect(described_class.new({"api" => definition}).resolve(step)).to eq(["GET", "{myOp}"])
  end
end
