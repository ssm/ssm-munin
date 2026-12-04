require 'spec_helper'

describe 'munin::plugin', type: 'define' do
  let(:title) { 'testplugin' }

  on_supported_os(hardwaremodels: ['x86_64', 'amd64']).each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }

      let(:conf_dir) { os_data[:config_root] }
      let(:plugin_share_dir) { os_data[:plugin_share_dir] }

      context 'with no parameters' do
        it { is_expected.to compile.with_all_deps }
        it { is_expected.not_to contain_file("#{conf_dir}/plugins/testplugin") }
        it do
          is_expected.to contain_file("#{conf_dir}/plugin-conf.d/testplugin.conf")
            .with_ensure('absent')
        end
      end

      context 'with ensure=link parameter' do
        let(:params) { { ensure: 'link' } }

        it do
          is_expected.to contain_file("#{conf_dir}/plugins/testplugin")
            .with_ensure('link')
            .with_target("#{plugin_share_dir}/testplugin")
        end
        it do
          is_expected.to contain_file("#{conf_dir}/plugin-conf.d/testplugin.conf")
            .with_ensure('absent')
        end
      end

      context 'with ensure=link and target parameters' do
        let(:title) { 'test_foo' }
        let(:params) do
          { ensure: 'link',
            target: 'test_' }
        end

        it do
          is_expected.to contain_file("#{conf_dir}/plugins/test_foo")
            .with_ensure('link')
            .with_target("#{plugin_share_dir}/test_")
        end
        it do
          is_expected.to contain_file("#{conf_dir}/plugin-conf.d/test_foo.conf")
            .with_ensure('absent')
        end
      end

      context 'with ensure=present and source parameters' do
        let(:params) do
          { ensure: 'present',
            source: 'puppet:///modules/munin/plugins/testplugin' }
        end

        it do
          is_expected.to contain_file("#{conf_dir}/plugins/testplugin")
            .with_ensure('present')
            .with_source('puppet:///modules/munin/plugins/testplugin')
        end
        it do
          is_expected.to contain_file("#{conf_dir}/plugin-conf.d/testplugin.conf")
            .with_ensure('absent')
        end
      end

      context 'with ensure=present and content parameters' do
        let(:params) do
          {
            ensure: 'present',
            content: 'test',
          }
        end

        it do
          is_expected.to contain_file("#{conf_dir}/plugins/testplugin")
            .with_ensure('present')
            .with_content('test')
        end
        it do
          is_expected.to contain_file("#{conf_dir}/plugin-conf.d/testplugin.conf")
            .with_ensure('absent')
        end
      end

      context 'with ensure=present, source, checksum, checksum_value, and config parameters' do
        let(:params) do
          {
            ensure: 'present',
            source: 'puppet:///modules/munin/plugins/testplugin',
            config: ['something wonderful'],
            checksum: 'sha256',
            checksum_value: 'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
          }
        end

        it do
          is_expected.to contain_file("#{conf_dir}/plugins/testplugin")
            .with_ensure('present')
            .with_source('puppet:///modules/munin/plugins/testplugin')
            .with_checksum('sha256')
            .with_checksum_value('e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855')
        end
        it do
          is_expected.to contain_file("#{conf_dir}/plugin-conf.d/testplugin.conf")
            .with_ensure('present')
            .with_content(%r{something wonderful})
        end
      end

      context 'only configuration' do
        let(:params) do
          { config: ['env.rootdn cn=admin,dc=example,dc=org'],
            config_label: 'slapd_*' }
        end

        it do
          is_expected.to contain_file("#{conf_dir}/plugin-conf.d/testplugin.conf")
            .with_ensure('present')
            .with_content(%r{^\[slapd_\*\]$})
            .with_content(%r{env\.rootdn})
        end
        it do
          expect { is_expected.to contain_file("#{conf_dir}/plugins/testplugin") }
            .to raise_error("expected that the catalogue would contain File[#{conf_dir}/plugins/testplugin]")
        end
      end

      context 'with config => undef' do
        let(:params) { { config: :undef } }

        it { is_expected.to compile.with_all_deps }
        it do
          is_expected.to contain_file("#{conf_dir}/plugin-conf.d/testplugin.conf")
            .with_ensure('absent')
        end
      end

      context 'with absolute target' do
        let(:params) do
          { ensure: 'link',
            target: '/full/path/to/testplugin' }
        end

        it do
          is_expected.to contain_file("#{conf_dir}/plugins/testplugin")
            .with_ensure('link')
            .with_target('/full/path/to/testplugin')
        end
      end

      context 'with ensure=present and no source or content' do
        let(:params) { { ensure: 'present' } }

        it do
          expect { catalogue }.to raise_error(Puppet::Error, %r{'source' or 'content' is required})
        end
      end

      context 'with ensure=link and source' do
        let(:params) do
          { ensure: 'link',
            source: 'puppet:///modules/munin/plugins/testplugin' }
        end

        it do
          expect { catalogue }.to raise_error(Puppet::Error, %r{'source' and 'content' cannot be combined with ensure => link})
        end
      end

      context 'with ensure=present and target' do
        let(:params) do
          { ensure: 'present',
            content: 'test',
            target: '/full/path/to/testplugin' }
        end

        it do
          expect { catalogue }.to raise_error(Puppet::Error, %r{'target' can only be used with ensure => link})
        end
      end
    end
  end
end
