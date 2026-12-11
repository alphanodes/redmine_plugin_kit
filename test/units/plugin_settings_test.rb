# frozen_string_literal: true

require File.expand_path '../test_helper', __dir__

# A plugin storing its settings itself (write_setting, read_setting) is asked
# to; any other plugin, e.g. an older version of the same one, keeps its
# settings in its plugin settings of Redmine as before.
class PluginSettingsTest < ActiveSupport::TestCase
  module KitSelfStoring
    class << self
      def stored
        @stored ||= {}
      end

      def write_setting(setting, value)
        stored[setting] = value
      end

      def read_setting(setting)
        stored[setting]
      end
    end
  end

  module KitPluginSettings; end

  def setup
    Setting.store.clear
    KitSelfStoring.stored.clear
  end

  def test_writes_through_a_plugin_storing_its_settings_itself
    RedminePluginKit.write_plugin_setting 'plugin_settings_test/kit_self_storing', 'watermark', 'TESTING'

    assert_equal({ 'watermark' => 'TESTING' }, KitSelfStoring.stored)
    assert_nil Setting[:'plugin_plugin_settings_test/kit_self_storing']
  end

  def test_reads_through_a_plugin_storing_its_settings_itself
    KitSelfStoring.stored['watermark'] = 'TESTING'

    assert_equal 'TESTING', RedminePluginKit.read_plugin_setting('plugin_settings_test/kit_self_storing', 'watermark')
  end

  # As the kit always did: the other settings stay, the key is taken over
  # whether stored as symbol or string
  def test_writes_plugin_settings_of_redmine_for_a_plugin_without_own_storage
    Setting[:'plugin_plugin_settings_test/kit_plugin_settings'] = { watermark: '', color: 'indigo' }

    RedminePluginKit.write_plugin_setting 'plugin_settings_test/kit_plugin_settings', 'watermark', 'TESTING'
    settings = Setting[:'plugin_plugin_settings_test/kit_plugin_settings']

    assert_equal %w[TESTING indigo], settings.values_at(:watermark, :color)
    assert_equal 'TESTING', RedminePluginKit.read_plugin_setting('plugin_settings_test/kit_plugin_settings', 'watermark')
  end

  def test_writes_plugin_settings_of_redmine_for_a_plugin_without_module
    RedminePluginKit.write_plugin_setting 'redmine_unknown_kit_plugin', 'watermark', 'TESTING'

    assert_equal 'TESTING', Setting[:plugin_redmine_unknown_kit_plugin][:watermark]
    assert_equal 'TESTING', RedminePluginKit.read_plugin_setting('redmine_unknown_kit_plugin', 'watermark')
  end

  def test_reads_nothing_without_plugin_settings
    assert_nil RedminePluginKit.read_plugin_setting('redmine_unknown_kit_plugin', 'watermark')
  end
end
