require 'spec_helper_acceptance'

describe 'munin::master' do
  context 'with the default configuration' do
    let(:pp) do
      <<-MANIFEST
      include munin::master
      munin::master::node_definition { 'localhost':
        address => 'munin://localhost',
        config  => [ 'load.graph_future 30',
                     'load.load.trend yes',
                     'load.load.predict 86400,12' ],
      }
      MANIFEST
    end

    it 'applies the manifest twice with no stderr' do
      idempotent_apply(pp)
    end

    describe package('munin') do
      it { is_expected.to be_installed }
    end

    describe file('/etc/munin/munin-conf.d') do
      it { is_expected.to be_directory }
      it { is_expected.to be_mode 755 }
    end

    describe file('/etc/munin/munin-conf.d/node.localhost.conf') do
      it { is_expected.to exist }
      its(:content) { is_expected.to match %r{munin://localhost} }
    end
  end

  context 'with a custom config_root' do
    let(:pp) do
      <<-MANIFEST
      class { 'munin::master':
        config_root      => '/opt/munin',
        node_definitions => {
          'static.example.com' => {
            'address' => '192.0.2.1',
          },
        },
      }
      MANIFEST
    end

    it 'applies the manifest twice with no stderr' do
      idempotent_apply(pp)
    end

    describe file('/opt/munin/munin-conf.d') do
      it { is_expected.to be_directory }
      it { is_expected.to be_mode 755 }
    end

    describe file('/opt/munin/munin-conf.d/node.static.example.com.conf') do
      it { is_expected.to exist }
      its(:content) { is_expected.to match %r{192\.0\.2\.1} }
    end
  end
end
