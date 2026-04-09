require "spec_helper"

RSpec.describe Flower::Action do
  it "raises NotImplementedError when to_h is called on the base class" do
    expect { described_class.new.to_h }.to raise_error(NotImplementedError)
  end
end
