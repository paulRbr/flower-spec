require "spec_helper"

RSpec.describe Flower::Arazzo do
  def minimal_doc(workflows: [])
    {"arazzo" => "1.0.0", "info" => {"title" => "T", "version" => "1"},
     "sourceDescriptions" => [], "workflows" => workflows}
  end

  it "uses 'workflow-set' as id when info has no title" do
    doc = {"arazzo" => "1.0.0", "info" => {"version" => "1"},
           "sourceDescriptions" => [], "workflows" => []}
    result = described_class.to_flower(doc)
    expect(result["id"]).to eq("workflow-set")
    expect(result["title"]).to be_nil
  end

  it "sets the request body from arazzo request body payload" do
    step = {"stepId" => "s1", "operationId" => "op",
            "requestBody" => {"payload" => "not-a-hash"}}
    result = described_class.to_flower(minimal_doc(workflows: [
      {"workflowId" => "w1", "steps" => [step]}
    ]))
    expect(result["flows"][0]["steps"][0]["request"]["body"]).to eq("not-a-hash")
  end

  it "sets the request body when the payload is an empty Hash" do
    step = {"stepId" => "s1", "operationId" => "op",
            "requestBody" => {"payload" => {}}}
    result = described_class.to_flower(minimal_doc(workflows: [
      {"workflowId" => "w1", "steps" => [step]}
    ]))
    expect(result["flows"][0]["steps"][0]["request"]["body"]).to eq({})
  end

  it "silently drops an onSuccess action with an unrecognised type" do
    step = {"stepId" => "s1", "operationId" => "op",
            "onSuccess" => [{"name" => "n", "type" => "unknown"}]}
    result = described_class.to_flower(minimal_doc(workflows: [
      {"workflowId" => "w1", "steps" => [step]}
    ]))
    # Only the default next action should be present
    expect(result["flows"][0]["steps"][0]["actions"]).to eq([{"do" => "next"}])
  end

  it "silently drops an onFailure action with an unrecognised type" do
    step = {"stepId" => "s1", "operationId" => "op",
            "onFailure" => [{"name" => "n", "type" => "unknown"}]}
    result = described_class.to_flower(minimal_doc(workflows: [
      {"workflowId" => "w1", "steps" => [step]}
    ]))
    # No failure actions; default next action appended
    expect(result["flows"][0]["steps"][0]["actions"]).to eq([{"do" => "next"}])
  end

  it "ignores request body replacements" do
    step = {"stepId" => "s1", "operationId" => "op",
            "requestBody" => {
              "payload" => {nested: {field: "old"}},
              "replacements" => [{"target" => "/nested/field", "value" => "new"}]
            }}
    result = described_class.to_flower(minimal_doc(workflows: [
      {"workflowId" => "w1", "steps" => [step]}
    ]))
    expect(result["flows"][0]["steps"][0]["request"]["body"]).to eq({nested: {field: "old"}})
  end

  it "replaces path parameter placeholders in the URL" do
    step = {"stepId" => "s1", "operationId" => "get-pet",
            "parameters" => [
              {"name" => "petId", "in" => "path", "value" => "$inputs.id"}
            ]}
    openapi = {
      "paths" => {
        "/pets/{petId}" => {
          "get" => {"operationId" => "get-pet"}
        }
      }
    }
    result = described_class.to_flower(
      minimal_doc(workflows: [{"workflowId" => "w1", "steps" => [step]}]),
      source_descriptions: {"api" => openapi}
    )
    expect(result["flows"][0]["steps"][0]["request"]["url"]).to eq("/pets/$inputs.id")
  end

  it "defines headers from arazzo parameters and merges request body content type" do
    step = {"stepId" => "s1", "operationId" => "op",
            "parameters" => [
              "name" => "X-VENDOR",
              "in" => "header",
              "value" => "$inputs.vendorId"
            ],
            "requestBody" => {
              "contentType" => "application/xml",
              "payload" => "<Body>hi there buddy</Body>"
            }}
    result = described_class.to_flower(minimal_doc(workflows: [
      {"workflowId" => "w1", "steps" => [step]}
    ]))
    flower_request = result["flows"][0]["steps"][0]["request"]
    expect(flower_request["body"]).to eq("<Body>hi there buddy</Body>")
    expect(flower_request["headers"]["X-VENDOR"]).to eq("$inputs.vendorId")
    expect(flower_request["headers"]["Content-Type"]).to eq("application/xml")
  end

  it "delegates to Transformer and returns a Flower document hash" do
    doc = {"arazzo" => "1.0.0", "info" => {"title" => "T", "version" => "1"},
           "sourceDescriptions" => [], "workflows" => []}

    expect(described_class.to_flower(doc)["flower"]).to eq("0.1")
  end
end
