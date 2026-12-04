require 'spec_helper'

describe 'munin::master::node_definition', type: 'define' do
  on_supported_os(hardwaremodels: ['x86_64', 'amd64']).each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }
      let(:title) { 'webservers;web01.example.com' }
      let(:params) { { address: '192.0.2.1' } }

      let(:filename) { "#{os_data[:config_root]}/munin-conf.d/node.webservers_web01.example.com.conf" }

      it { is_expected.to compile.with_all_deps }

      it do
        is_expected.to contain_file(filename)
          .with_owner('root')
          .with_group(os_data[:file_group])
          .with_mode('0644')
          .with_content(%r{^\[webservers;web01\.example\.com\]$})
          .with_content(%r{^\s+address 192\.0\.2\.1$})
      end

      context 'with a fqn and configuration' do
        let(:params) do
          {
            address: '192.0.2.2',
            fqn: 'webservers;web02.example.com',
            config: [
              'load.graph_future 30',
              'load.load.trend yes',
            ],
          }
        end

        it do
          is_expected.to contain_file(filename)
            .with_content(%r{^\[webservers;web02\.example\.com\]$})
            .with_content(%r{^\s+load\.graph_future 30$})
            .with_content(%r{^\s+load\.load\.trend yes$})
        end
      end

      context 'with a config_root override' do
        let(:params) do
          {
            address: '192.0.2.3',
            config_root: '/opt/munin',
          }
        end

        it do
          is_expected.to contain_file('/opt/munin/munin-conf.d/node.webservers_web01.example.com.conf')
            .with_content(%r{^\[webservers;web01\.example\.com\]$})
        end
        it { is_expected.not_to contain_file(filename) }
      end

      context 'with a file_group override' do
        let(:params) do
          {
            address: '192.0.2.4',
            file_group: 'munin',
          }
        end

        it { is_expected.to contain_file(filename).with_group('munin') }
      end

      context 'with a require_file' do
        let(:pre_condition) do
          "file { '#{os_data[:config_root]}/munin-conf.d': ensure => directory }"
        end
        let(:params) do
          {
            address: '192.0.2.5',
            require_file: "#{os_data[:config_root]}/munin-conf.d",
          }
        end

        it do
          is_expected.to contain_file(filename)
            .with_require("File[#{os_data[:config_root]}/munin-conf.d]")
        end
      end

      context 'with an invalid address type' do
        let(:params) { { address: ['192.0.2.1'] } }

        it do
          expect { catalogue }.to raise_error(Puppet::Error, %r{expects a String value})
        end
      end
    end
  end
end
