require 'spec_helper'

# rspec-puppet cannot emulate PuppetDB, so the exported node definitions are
# not collected during the unit tests. These examples cover catalogue
# compilation for every collection mode; the tag-based collection itself
# requires a real PuppetDB.
describe 'munin::master::collect' do
  on_supported_os(hardwaremodels: ['x86_64', 'amd64']).each do |os, os_facts|
    context "on #{os}" do
      let(:facts) { os_facts }

      context 'with collect_nodes => enabled' do
        let(:params) { { collect_nodes: 'enabled', host_name: 'master.example.com' } }

        it { is_expected.to compile.with_all_deps }
      end

      context 'with collect_nodes => mine' do
        let(:params) { { collect_nodes: 'mine', host_name: 'master.example.com' } }

        it { is_expected.to compile.with_all_deps }
      end

      context 'with collect_nodes => unclaimed' do
        let(:params) { { collect_nodes: 'unclaimed', host_name: 'master.example.com' } }

        it { is_expected.to compile.with_all_deps }
      end

      context 'with collect_nodes => disabled' do
        let(:params) { { collect_nodes: 'disabled', host_name: 'master.example.com' } }

        it { is_expected.to compile.with_all_deps }
      end
    end
  end
end
