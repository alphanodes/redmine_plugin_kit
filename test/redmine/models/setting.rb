# frozen_string_literal: true

# The settings of Redmine as far as the kit uses them: values by name
class Setting
  class << self
    def store
      @store ||= {}
    end

    def [](name)
      store[name.to_sym]
    end

    def []=(name, value)
      store[name.to_sym] = value
    end
  end
end
