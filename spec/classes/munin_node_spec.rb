require 'spec_helper'

describe 'munin::node' do
  on_supported_os(hardwaremodels: ['x86_64', 'amd64']).each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }
      let(:node) { 'testhost.example.com' }

      let(:node_conf) { "#{os_data[:config_root]}/munin-node.conf" }
      let(:plugin_dir) { "#{os_data[:config_root]}/plugins" }
      let(:plugin_conf_dir) { "#{os_data[:config_root]}/plugin-conf.d" }

      it { is_expected.to compile.with_all_deps }

      it { is_expected.to contain_package(os_data[:node_package]) }
      it { is_expected.to contain_service(os_data[:service_name]).with_enable(true) }
      it { is_expected.to contain_file(node_conf).with_mode('0444') }

      context 'with default params' do
        it do
          is_expected.to contain_file(node_conf)
            .with_content(%r{host_name\s+\S+$})
            .with_content(%r{log_file\s+#{os_data[:log_dir]}/munin-node\.log})
            .with_content(%r{^host\s+\*$})
        end

        it do
          is_expected.to contain_file(node_conf)
            .with_content(%r{^allow \^127\\\.0\\\.0\\\.1\$$})
            .with_content(%r{^allow \^::1\$$})
        end

        it { is_expected.to contain_class('munin::node::export') }
      end

      context 'with export_node => disabled' do
        let(:params) { { export_node: 'disabled' } }

        it { is_expected.not_to contain_class('munin::node::export') }
        it { expect(exported_resources).to have_munin__master__node_definition_resource_count(0) }
      end

      context 'with mastergroup' do
        let(:params) { { mastergroup: 'webservers' } }

        it { is_expected.to compile.with_all_deps }
        it do
          expect(exported_resources).to contain_munin__master__node_definition('webservers;testhost.example.com')
        end
      end

      context 'with parameter allow' do
        let(:params) do
          { allow: ['2001:db8:1::',
                    '2001:db8:2::/64',
                    '192.0.2.129',
                    '192.0.2.0/25',
                    '192\.0\.2'] }
        end

        it { is_expected.to compile.with_all_deps }
        it do
          is_expected.to contain_file(node_conf)
            .with_content(%r{^cidr_allow 192\.0\.2\.0/25$})
            .with_content(%r{^cidr_allow 2001:db8:2::/64$})
            .with_content(%r{^allow \^192\\\.0\\\.2\\\.129\$$})
            .with_content(%r{^allow 192\\.0\\.2$})
            .with_content(%r{^allow \^2001:db8:1::\$$})
            .without_content(%r{^allow \^127\\\.0\\\.0\\\.1\$$})
        end
      end

      context 'with parameter host_name' do
        let(:params) do
          { host_name: 'something.example.com' }
        end

        it { is_expected.to compile.with_all_deps }
        it do
          is_expected.to contain_file(node_conf)
            .with_content(%r{host_name\s+something.example.com})
        end
      end

      context 'with parameter service_ensure' do
        let(:params) do
          { service_ensure: 'running' }
        end

        it { is_expected.to compile.with_all_deps }
        it do
          is_expected.to contain_service(os_data[:service_name])
            .with_ensure('running')
        end
      end

      context 'logging to syslog' do
        context 'defaults' do
          let(:params) do
            { log_destination: 'syslog' }
          end

          it { is_expected.to compile.with_all_deps }
          it do
            is_expected.to contain_file(node_conf)
              .with_content(%r{log_file\s+Sys::Syslog})
          end
        end

        context 'with syslog options' do
          let(:params) do
            { log_destination: 'syslog',
              syslog_facility: 'local1' }
          end

          it { is_expected.to compile.with_all_deps }
          it do
            is_expected.to contain_file(node_conf)
              .with_content(%r{log_file\s+Sys::Syslog})
              .with_content(%r{syslog_facility\s+local1})
          end
        end
      end

      context 'purge_configs' do
        context 'set' do
          let(:params) { { purge_configs: true } }

          it { is_expected.to compile.with_all_deps }
          it do
            is_expected.to contain_file(plugin_dir)
              .with_ensure('directory')
              .with_recurse(true)
              .with_purge(true)
          end
          it do
            is_expected.to contain_file(plugin_conf_dir)
              .with_ensure('directory')
              .with_recurse(true)
              .with_purge(true)
          end
        end

        context 'unset' do
          it { is_expected.to compile.with_all_deps }
          it { is_expected.not_to contain_file(plugin_dir) }
          it { is_expected.not_to contain_file(plugin_conf_dir) }
        end
      end

      context 'timeout' do
        context 'set' do
          let(:params) { { timeout: 123 } }

          it { is_expected.to compile.with_all_deps }
          it do
            is_expected.to contain_file(node_conf)
              .with_content(%r{^timeout 123})
          end
        end

        context 'unset' do
          it { is_expected.to compile.with_all_deps }
          it do
            is_expected.to contain_file(node_conf)
              .without_content(%r{^timeout})
          end
        end
      end

      context 'with plugins' do
        let(:params) do
          {
            plugins: {
              'cpu' => { 'ensure' => 'link' },
              'diskstats' => {
                'ensure'  => 'present',
                'content' => "#! /bin/sh\necho disk.value 1\n",
                'config'  => ['env.disk_warning 90'],
              },
            },
          }
        end

        it { is_expected.to compile.with_all_deps }

        it { is_expected.to contain_munin__plugin('cpu') }
        it { is_expected.to contain_munin__plugin('diskstats') }

        it do
          is_expected.to contain_file("#{os_data[:config_root]}/plugins/cpu")
            .with_ensure('link')
            .with_target("#{os_data[:plugin_share_dir]}/cpu")
        end

        it do
          is_expected.to contain_file("#{os_data[:config_root]}/plugin-conf.d/cpu.conf")
            .with_ensure('absent')
        end

        it do
          is_expected.to contain_file("#{os_data[:config_root]}/plugins/diskstats")
            .with_ensure('present')
            .with_content("#! /bin/sh\necho disk.value 1\n")
        end

        it do
          is_expected.to contain_file("#{os_data[:config_root]}/plugin-conf.d/diskstats.conf")
            .with_ensure('present')
            .with_content(%r{env\.disk_warning 90})
        end
      end
    end
  end
end
