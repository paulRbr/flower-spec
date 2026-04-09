module Flower
  class Action
    attr_reader :when_condition

    def initialize(when_condition: nil)
      @when_condition = when_condition
    end

    def to_h
      raise NotImplementedError, "#{self.class} must implement #to_h"
    end

    private

    def base_hash(do_value)
      hash = {"do" => do_value}
      hash["when"] = @when_condition if @when_condition
      hash
    end
  end

  class NextAction < Action
    def to_h
      base_hash("next")
    end
  end

  class EndAction < Action
    def to_h
      base_hash("end")
    end
  end

  class GotoAction < Action
    def initialize(target_step:, when_condition: nil)
      super(when_condition: when_condition)
      @target_step = target_step
    end

    def to_h
      base_hash("goto").merge("step" => @target_step)
    end
  end

  class RetryAction < Action
    def initialize(wait: nil, max_retry: nil, when_condition: nil)
      super(when_condition: when_condition)
      @wait = wait
      @max_retry = max_retry
    end

    def to_h
      hash = base_hash("retry")
      hash["wait"] = @wait if @wait
      hash["max_retry"] = @max_retry if @max_retry
      hash
    end
  end
end
