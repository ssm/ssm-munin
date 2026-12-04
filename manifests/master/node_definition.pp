# @summary Configure information about a munin node on the munin
#   master
#
# This will add configuration for the munin master to connect to a
# munin node, and ask for data from its munin plugins.
#
# The resource title is used as the munin FQN, or "fully qualified
# name". This defines the node name and group. It is common to use the
# host's fully qualified domain name, where the domain name will be
# implicitly used as the node group.
#
# Note: By default, using **munin::node** on a node will create a
# export a **munin::master::node_definition** to PuppetDB. The node
# classified with **munin::master** will collect all these exported
# instances.
#
# @param address
#
#   The address of the munin node. A hostname, an IP address, or a
#   ssh:// uri for munin-async node.
#
# @param mastername
#
#   The name of the munin master server which will collect the node
#   definition. This parameter is retained for compatibility with
#   exported resources; it does not affect the generated configuration
#   file. Tagging is handled by **munin::node::export**.
#
# @param config
#
#   An array of configuration lines to be added to the node
#   definition.
#
# @param config_root
#
#   The root directory of the munin master configuration. Defaults to
#   the value in the module data; **munin::master** passes its own
#   value when creating static node definitions. Exported definitions
#   are evaluated on the master and use the module data, so set
#   `munin::master::config_root` in Hiera if you override it.
#
# @param file_group
#
#   The group name for the generated configuration file. Defaults to
#   the value in the module data.
#
# @param require_file
#
#   Path of a managed directory the generated file should depend on.
#   **munin::master** uses this to order node definitions after
#   `munin-conf.d`.
#
# @param fqn
#
#   The Munin FQN (Fully Qualified Name) of the node. This should be
#   'hostname', 'group;hostname', 'group;subgroup;hostname').
#
#   If a group is not set, munin will by default use the domain of the
#   node as a group, if the node name is a fully qualified host name.
#
#   The title of the defined resource should be a munin FQN. See the
#   "fqn" parameter
#
# @example A minimal, static node definition
#     munin::master::node_definition { 'foo.example.com':
#       address => '192.0.2.1',
#     }
#
# @example A node definition with configuration
#    munin::master::node_definition { 'bar.example.com':
#      address => '192.0.2.2',
#      config  => [ 'load.graph_future 30',
#                   'load.load.trend yes',
#                   'load.load.predict 86400,12' ],
#    }
#
# @example Using a group in the FQN
#    munin::master::node_definition { 'webservers;web01.example.com':
#        address => '192.0.2.3',
#    }
#
define munin::master::node_definition (
  String $address,
  Optional[String] $mastername = '',
  Array[String] $config = [],
  String $fqn = $title,
  Stdlib::Absolutepath $config_root = lookup('munin::master::config_root', Stdlib::Absolutepath),
  String $file_group = lookup('munin::master::file_group', String),
  Optional[Stdlib::Absolutepath] $require_file = undef,
) {
  $filename = sprintf('%s/munin-conf.d/node.%s.conf',
    $config_root,
  regsubst($name, '[^[:alnum:]\.]', '_', 'IG'))

  $template_vars = {
    'fqn'     => $fqn,
    'address' => $address,
    'config'  => $config,
  }

  $file_params = {
    'owner'   => 'root',
    'group'   => $file_group,
    'mode'    => '0644',
    'content' => epp('munin/master/node.definition.conf.epp', $template_vars),
  }

  $file_params_with_require = if $require_file {
    $file_params + { 'require' => File[$require_file] }
  } else {
    $file_params
  }

  file { $filename:
    * => $file_params_with_require,
  }
}
