require 'spec_helper'

describe 'munin::master' do
  on_supported_os(hardwaremodels: ['x86_64', 'amd64']).each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }

      it { is_expected.to compile.with_all_deps }

      it { is_expected.to contain_package(os_data[:master_package]) }

      context 'with default params' do
        it { is_expected.to contain_class('munin::master::collect') }

        it do
          is_expected.to contain_file("#{os_data[:config_root]}/munin.conf")
            .with_mode('0644')
            .with_content(%r{graph_strategy\s+cgi})
            .with_content(%r{html_strategy\s+cgi})
            .with_content(%r{includedir #{Regexp.escape(os_data[:config_root])}/munin-conf\.d})
        end

        it do
          is_expected.to contain_file("#{os_data[:config_root]}/munin-conf.d")
            .with_ensure('directory')
            .with_mode('0755')
        end

        it do
          is_expected.to contain_file(os_data[:config_root])
            .with_ensure('directory')
            .with_mode('0755')
        end
      end

      context 'with collect_nodes => disabled' do
        let(:params) { { collect_nodes: 'disabled' } }

        it { is_expected.not_to contain_class('munin::master::collect') }
      end

      context 'with collect_nodes => mine' do
        let(:params) { { collect_nodes: 'mine', host_name: 'master.example.com' } }

        it do
          is_expected.to contain_class('munin::master::collect')
            .with_collect_nodes('mine')
            .with_host_name('master.example.com')
        end
      end

      context 'with collect_nodes => unclaimed' do
        let(:params) { { collect_nodes: 'unclaimed' } }

        it do
          is_expected.to contain_class('munin::master::collect')
            .with_collect_nodes('unclaimed')
        end
      end

      context 'with html_strategy => cron' do
        let(:params) { { html_strategy: 'cron' } }

        it { is_expected.to compile.with_all_deps }
        it do
          is_expected.to contain_file("#{os_data[:config_root]}/munin.conf")
            .with_content(%r{html_strategy\s+cron})
        end
      end

      context 'with graph_strategy => cron' do
        let(:params) { { graph_strategy: 'cron' } }

        it { is_expected.to compile.with_all_deps }
        it do
          is_expected.to contain_file("#{os_data[:config_root]}/munin.conf")
            .with_content(%r{graph_strategy\s+cron})
        end
      end

      context 'with dbdir => /var/lib/munin' do
        let(:params) { { dbdir: '/var/lib/munin' } }

        it { is_expected.to compile.with_all_deps }
        it do
          is_expected.to contain_file("#{os_data[:config_root]}/munin.conf")
            .with_content(%r{dbdir\s+/var/lib/munin})
        end
      end

      context 'with htmldir => /var/www/munin' do
        let(:params) { { htmldir: '/var/www/munin' } }

        it { is_expected.to compile.with_all_deps }
        it do
          is_expected.to contain_file("#{os_data[:config_root]}/munin.conf")
            .with_content(%r{htmldir\s+/var/www/munin})
        end
      end

      context 'with logdir => /var/log/munin' do
        let(:params) { { logdir: '/var/log/munin' } }

        it { is_expected.to compile.with_all_deps }
        it do
          is_expected.to contain_file("#{os_data[:config_root]}/munin.conf")
            .with_content(%r{logdir\s+/var/log/munin})
        end
      end

      context 'with rundir => /var/run/munin' do
        let(:params) { { rundir: '/var/run/munin' } }

        it { is_expected.to compile.with_all_deps }
        it do
          is_expected.to contain_file("#{os_data[:config_root]}/munin.conf")
            .with_content(%r{rundir\s+/var/run/munin})
        end
      end

      context 'with tls => enabled' do
        let(:params) do
          {
            tls: 'enabled',
            tls_certificate: '/path/to/certificate.pem',
            tls_private_key: '/path/to/key.pem',
            tls_verify_certificate: 'yes',
          }
        end

        it { is_expected.to compile.with_all_deps }
        it do
          is_expected.to contain_file("#{os_data[:config_root]}/munin.conf")
            .with_content(%r{tls enabled})
            .with_content(%r{tls_certificate /path/to/certificate\.pem})
            .with_content(%r{tls_private_key /path/to/key\.pem})
            .with_content(%r{tls_verify_certificate yes})
        end
      end

      context 'with node_definitions' do
        let(:params) do
          {
            node_definitions: {
              'node-a' => {
                'address' => 'munin://node-a.example.com',
              },
              'node-b' => {
                'address' => 'munin://node-b.example.com',
              },
            },
          }
        end

        it { is_expected.to compile.with_all_deps }
        it { is_expected.to contain_munin__master__node_definition('node-a') }
        it { is_expected.to contain_munin__master__node_definition('node-b') }

        it do
          is_expected.to contain_file("#{os_data[:config_root]}/munin-conf.d/node.node_a.conf")
            .with_group(os_data[:file_group])
            .with_mode('0644')
            .with_content(%r{munin://node-a\.example\.com})
        end

        it { is_expected.to contain_file("#{os_data[:config_root]}/munin-conf.d/node.node_b.conf") }

        it do
          is_expected.to contain_file("#{os_data[:config_root]}/munin-conf.d/node.node_a.conf")
            .with_require("File[#{os_data[:config_root]}/munin-conf.d]")
        end
      end

      context 'with a config_root override' do
        let(:params) do
          {
            config_root: '/opt/munin',
            node_definitions: {
              'node-a' => { 'address' => '192.0.2.1' },
            },
          }
        end

        it { is_expected.to compile.with_all_deps }
        it { is_expected.to contain_file('/opt/munin').with_ensure('directory') }
        it { is_expected.to contain_file('/opt/munin/munin.conf') }
        it { is_expected.to contain_file('/opt/munin/munin-conf.d/node.node_a.conf') }
        it { is_expected.not_to contain_file("#{os_data[:config_root]}/munin-conf.d/node.node_a.conf") }
        it { is_expected.to contain_file('/opt/munin/munin-conf.d').with_mode('0755') }
      end

      context 'with extra_config' do
        token = '1b7febce-bb2d-4c18-b889-84c73538a900'
        let(:params) do
          { extra_config: [token] }
        end

        it { is_expected.to compile.with_all_deps }
        it do
          is_expected.to contain_file("#{os_data[:config_root]}/munin.conf")
            .with_content(%r{#{token}})
        end
      end
    end
  end
end
