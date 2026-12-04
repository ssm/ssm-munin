# frozen_string_literal: true

# Expected values from the module data for each supported OS family.
module MuninSpecHelpers
  OS_DATA = {
    'Debian' => {
      config_root: '/etc/munin',
      master_package: 'munin',
      node_package: 'munin-node',
      plugin_share_dir: '/usr/share/munin/plugins',
      log_dir: '/var/log/munin',
      file_group: 'root',
      service_name: 'munin-node',
    },
    'FreeBSD' => {
      config_root: '/usr/local/etc/munin',
      master_package: 'munin-master',
      node_package: 'munin-node',
      plugin_share_dir: '/usr/local/share/munin/plugins',
      log_dir: '/var/log/munin',
      file_group: 'wheel',
      service_name: 'munin-node',
    },
    'Archlinux' => {
      config_root: '/etc/munin',
      master_package: 'munin',
      node_package: 'munin-node',
      plugin_share_dir: '/usr/lib/munin/plugins',
      log_dir: '/var/log/munin',
      file_group: 'root',
      service_name: 'munin-node',
    },
    'DragonFly' => {
      config_root: '/usr/local/etc/munin',
      master_package: 'munin-master',
      node_package: 'munin-node',
      plugin_share_dir: '/usr/local/lib/munin/plugins',
      log_dir: '/var/log/munin',
      file_group: 'wheel',
      service_name: 'munin-node',
    },
  }.freeze

  # Returns the expected module data for the current example's facts.
  def os_data
    OS_DATA.fetch(facts[:os]['family'])
  end
end

RSpec.configure do |c|
  c.include MuninSpecHelpers
end
