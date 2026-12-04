require 'spec_helper'

describe 'munin::plugin' do
  let(:title) { 'testplugin' }

  on_supported_os(hardwaremodels: ['x86_64', 'amd64']).each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }

      context 'with config_label unset, label should be set to title' do
        let(:params) do
          { config: ['env.foo bar'] }
        end

        it do
          is_expected.to contain_file("#{os_data[:config_root]}/plugin-conf.d/testplugin.conf")
            .with_content(%r{^\[testplugin\]$})
        end
      end

      context 'with config_label set, label should be set to config_label' do
        let(:params) do
          { config: ['env.foo bar'], config_label: 'foo_' }
        end

        it do
          is_expected.to contain_file("#{os_data[:config_root]}/plugin-conf.d/testplugin.conf")
            .with_content(%r{^\[foo_\]$})
        end
      end
    end
  end
end
