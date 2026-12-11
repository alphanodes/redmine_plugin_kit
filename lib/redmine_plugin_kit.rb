# frozen_string_literal: true

require 'deface'

require 'redmine_plugin_kit/version'
require 'redmine_plugin_kit/debug'
require 'redmine_plugin_kit/extensions'
require 'redmine_plugin_kit/engine'
require 'redmine_plugin_kit/plugin_base'
require 'redmine_plugin_kit/loader'

require 'redmine_plugin_kit/helpers/global_helper'

ActiveSupport.on_load(:action_view) { include RedminePluginKit::Helpers::GlobalHelper } if defined?(ActionView::Base)

module RedminePluginKit
  class << self
    def true?(value)
      return false if value.is_a? FalseClass
      return true if value.is_a?(TrueClass) || value.to_i == 1 || value.to_s.casecmp('true').zero?

      false
    end

    # false if false or nil
    def false?(value)
      !true?(value)
    end

    # Returns plugin settings with indifferent access and the given setting applied.
    # Redmine stores plugin settings from the settings form this way, too. Without it,
    # a string key from the command line would be added next to an existing symbol key,
    # and plugins reading the symbol key would never see the new value.
    def plugin_settings_with(settings, setting, value)
      settings = {} unless settings.is_a? Hash
      settings = settings.with_indifferent_access
      settings[setting] = value
      settings
    end

    # Writes a setting of a plugin. A plugin that stores its settings itself
    # (its module answers write_setting, e.g. extended settings of additionals)
    # is asked to; any other keeps them in its plugin settings of Redmine.
    def write_plugin_setting(plugin, setting, value)
      plugin_module = plugin_module_for plugin
      return plugin_module.write_setting setting, value if plugin_module.respond_to? :write_setting

      plugin_name = :"plugin_#{plugin}"
      Setting[plugin_name] = plugin_settings_with Setting[plugin_name], setting, value
    end

    # Reads a setting of a plugin, the way write_plugin_setting writes it
    def read_plugin_setting(plugin, setting)
      plugin_module = plugin_module_for plugin
      return plugin_module.read_setting setting if plugin_module.respond_to? :read_setting

      plugin_settings = Setting[:"plugin_#{plugin}"]
      plugin_settings.with_indifferent_access[setting] if plugin_settings.is_a? Hash
    end

    # The module named after the plugin (redmine_db: RedmineDb), nil if there is none
    def plugin_module_for(plugin)
      plugin_module = plugin.to_s.camelize.safe_constantize
      plugin_module if plugin_module.is_a? Module
    end

    def textarea_cols(text, min: 8, max: 20)
      [[min, text.to_s.length / 50].max, max].min # rubocop: disable Style/ComparableClamp
    end
  end
end
