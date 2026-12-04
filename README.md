# Puppet module ghstwhl-munin

[![Puppet Forge](https://img.shields.io/puppetforge/v/ghstwhl/munin.svg)](https://forge.puppet.com/modules/ghstwhl/munin)

## Overview

Configure munin master, node and plugins.

## Module Description

This module installs the munin master using the `munin::master` class, munin
node using the `munin::node` class, and can install, configure and manage munin
plugins using the `munin::plugin` defined type.

Munin nodes are automatically exported by the munin nodes, and collected on the
munin master. (Requires PuppetDB.)

## Supported platforms

* Puppet 8 and 9
* Ubuntu 24.04 and 26.04
* Debian 12 and 13
* FreeBSD 14 and 15
* Arch Linux (rolling)
* DragonFly BSD 6.2 and 6.4

CentOS, Red Hat Enterprise Linux and Oracle Linux are no longer supported.

## Setup

Classify all nodes with `munin::node`, and classify at least one node with
`munin::master`. Use the `munin::plugin` defined type to control plugin
installation and configuration.

### Setup requirements

Munin should be available in the supported distributions' package
repositories.

The `munin::master` class does not manage any web server configuration. The
munin package installed might add some.

The munin node only accepts connections from the local host by default. If
your munin master is on a different host, add its addresses to the `allow`
parameter of `munin::node`.

## Usage

On each node, include the `munin::node` class. This will install munin-node,
and export a node definition to PuppetDB that Puppet will collect on the munin
server.

Use the `allow` parameter to permit the munin server to connect. In this
example, `192.0.2.1` and `2001:db8::1` are the IP addresses of the munin
server.

```puppet
class { 'munin::node':
  allow => ['192.0.2.1', '2001:db8::1'],
}
```

On the munin server, include the `munin::master` class. This will collect the
node definitions from PuppetDB and configure munin to connect to nodes to
collect metrics.

To define additional nodes to collect metrics from, use the
`munin::master::node_definition` defined resource type, or pass a
`node_definitions` hash to `munin::master`.

```yaml
---
munin::master::node_definitions:
  foo.example.com:
    address: 192.0.2.12
  bar.example.com:
    address: 192.0.2.13
    config:
      - load.graph_future 30
      - load.load.trend yes
      - load.load.predict 86400,12
```

For advanced usage and additional examples, see the
[reference](REFERENCE.md).

## Development

Install the dependencies and run the test suite:

```sh
bundle install
bundle exec rake spec
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for more details.
