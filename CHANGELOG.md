# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-12-04

### Changed
- Renamed the module from `ssm-munin` to `ghstwhl-munin`; the publisher is now
  `ghstwhl` and the project page is
  <https://github.com/ghstwhl/ghstwhl-munin>.
- Raised the supported Puppet range to `8.0.0` through `9.x`
  (`>= 8.0.0 < 10.0.0`).
- Updated the supported platform matrix:
  - Ubuntu 24.04 and 26.04.
  - Debian 12 and 13.
  - FreeBSD 14 and 15.
  - Arch Linux (rolling) and DragonFly BSD 6.2 and 6.4.
  - Ubuntu releases before 24.04, Debian releases before 12 and FreeBSD
    releases before 14 are no longer supported.
- Replaced `create_resources` with native resource iteration.
- `munin::plugin` now rejects `ensure => present` without `source` or
  `content`, rejects combining `ensure => link` with `source` or `content`,
  and rejects combining `ensure => present` with `target`.
- `munin::plugin` now accepts `config => undef`.
- `munin::master` now manages `config_root` and passes it to static node
  definitions, so a custom `config_root` works consistently.
- `munin::master::node_definition` accepts `config_root` and `file_group`
  parameters.
- Parameter types were tightened (for example `Array[String]` for `allow`,
  `masterconfig` and `nodeconfig`, and `Hash[String, Hash]` for plugin and
  node definition hashes).

### Removed
- CentOS support. CentOS went evil.
- Red Hat Enterprise Linux and Oracle Linux support. They went evil as well.

### Fixed
- `munin::node` now only allows connections from the local host (127.0.0.1
  and ::1) by default, matching the documentation. Previously the generated
  configuration had no access control at all and accepted connections from
  any host.
- `munin-conf.d` is now created with mode 0755 instead of inheriting 0644,
  which made it unreadable for the `munin` user and CGI processes.
- Removed a reference to the deleted `munin::params::node` class from the
  `timeout` default.
- Node definition files are no longer written to a different directory when
  `munin::master`'s `config_root` is overridden.

### Added
- Unit tests covering every class and defined type on the supported OS
  matrix, local fact fixtures for releases not yet covered by facterdb, and a
  100% resource coverage gate.
- GitHub Actions CI, including a Puppet 9 agent job authenticated to Puppet's
  protected package repository with the `FORGE_API_KEY` secret from the
  `development` environment. The pipeline only runs for pull requests
  authored by a repository contributor, approved by one, or started manually
  by a user with write access.
- The full unit suite was verified against Puppet 9.1.4 from the Puppet 9
  agent package, and the module was compiled with the p9 control repo's
  stdlib 10.2.0 under Puppet 9. See CONTRIBUTING.md for the procedure.

## [0.5.0] - 2024-09-16

### Added
- Support Munin master on OpenBSD using 'munin-server'
  (Pull request [#76](https://github.com/ssm/ssm-munin/issues/76))

### Fixed
- Fix collect_nodes=mine and collect_nodes=unclaimed
  (Bug [#70](https://github.com/ssm/ssm-munin/issues/70))
  (Pull request [#78](https://github.com/ssm/ssm-munin/issues/78))
- Fix variable lookup method
  (Pull request [#77](https://github.com/ssm/ssm-munin/issues/77))

## [0.4.0] - 2022-04-21

### Fixed

- Fix hiera lookup invocation syntax ([#75](https://github.com/ssm/ssm-munin/issues/75))
- Fix TLS configuration ([#74](https://github.com/ssm/ssm-munin/issues/74))
- Fix Archlinux hiera data file name ([#72](https://github.com/ssm/ssm-munin/issues/72))

### Added

- Add parameters `content`, `checksum` and `checksum_value` to the
  `munin::plugin` define. ([#73](https://github.com/ssm/ssm-munin/issues/73))

## [0.3.0] - 2020-06-29

### Changed

- Replaced params classes with module hieradata.
- Replaced function based parameter validation with Puppet Types.
- Require `puppetlabs/stdlib` version `4.25.0` to support the types used.
- Allow `puppetlabs/stdlib` `< 7.0.0`.
- Allow Puppet version `< 7.0.0`.
- Changed parameter `munin::plugin::config` default value from `undef`
  to `[]`.
- Converted some templates from `erb` to `epp`.

### Added

- New parameter `munin::master::node_definition::fqn`. This is the
  namevar for the defined type, and will default to the value of the
  title.
- Added support for osfamily RedHat version 8
- Added Puppet Strings documentation

### Deprecated

- Module is no longer supported on Puppet versions before 4.10.0
- Module is no longer supported on osfamily RedHat version 5
- Module is no longer supported on osfamily RedHat version 6
- Module is no longer supported on Ubuntu 14.04

## [0.2.0] - 2019-03-03

### Added

- Support for DragonFly BSD ([#46](https://github.com/ssm/ssm-munin/issues/46))
- Support for FreeBSD as master ([#46](https://github.com/ssm/ssm-munin/issues/46))
- Export additional nodes with `munin::node::export::node_definitions`
  if `munin::node::export_node` is enabled.
  ([#44](https://github.com/ssm/ssm-munin/issues/44))
- New parameter `munin::master::package_name`
- New parameter `munin::master::file_group`
- New parameter `munin::master::config_root`

### Changed

- Support puppet 4 and newer. ([#49](https://github.com/ssm/ssm-munin/issues/49))
- Scaffolding updated with PDK 1.9.0

### Fixed

- Support for Arch Linux ([#53](https://github.com/ssm/ssm-munin/issues/53))
- Fixed bug with parameter `munin::master::node_definitions`

### Deprecated

- Module is no longer tested with Puppet 3.x and 2.x
- Module is no longer tested on Ruby < 2.1.9

## [0.1.0] - 2015-12-12

- Added support for Archlinux
  ([#40](https://github.com/ssm/ssm-munin/issues/40))
- Added acceptance tests
- Added CONTRIBUTING.md for how to contribute to the module
  ([#41](https://github.com/ssm/ssm-munin/issues/41))
- Document all parameters in README.md

### munin::node

- Two new parameters: **bind\_address** and **bind\_port**
  ([#37](https://github.com/ssm/ssm-munin/pull/37))
- Bugfix: Rescue InvalidAddressError only if ruby is capable
  ([#38](https://github.com/ssm/ssm-munin/pull/38))

### contributors

Contributors to this release: David Hayes, Julien Pivotto, Stig
Sandbeck Mathisen, Victor Engmark

## [0.0.10] - 2015-08-01

- Bugfix: Add missing dependency for the "munin-node" package when
  $munin::node::purge_configs is true.
  ([#34](https://github.com/ssm/ssm-munin/pull/34))

Contributors to this release: Martin Meinhold

## [0.0.9] - 2015-07-29

- Bugfix: The mastergroup, if used in the node's FQN (Fully Qualified
  Name), should no longer be empty on Puppet 4.0.
  ([#27](https://github.com/ssm/ssm-munin/pull/27))

- Bugfix: Using munin::master and munin::node with export and collect
  disabled should no longer trigger warnings about missing
  storeconfigs.  ([#30](https://github.com/ssm/ssm-munin/issues/30),
  [#33](https://github.com/ssm/ssm-munin/pull/33))

### munin::master

- Add FreeBSD support.

### munin::node

- New feature: Log to syslog with the "log\_destination" and
  "syslog\_facility" parameters.
  ([#23](https://github.com/ssm/ssm-munin/issues/23),
  [#24](https://github.com/ssm/ssm-munin/pull/24),
  [#25](https://github.com/ssm/ssm-munin/pull/25))

- New feature: Set the plugin runtime timeout with the "timeout"
  parameter.  ([#29](https://github.com/ssm/ssm-munin/issues/29),
  [#32](https://github.com/ssm/ssm-munin/pull/32))

- New feature: Purge unmanaged plugins and plugin configuration with
  the "purge_configs" parameter.
  ([#28](https://github.com/ssm/ssm-munin/issues/28),
  [#31](https://github.com/ssm/ssm-munin/pull/31))

## [0.0.8] - 2015-02-06

Support the future parser.

Contributors to this release: Rike-Benjamin Schuppner, Stig Sandbeck
Mathisen

## [0.0.7] - 2014-12-05

This release adds support for DragonFly BSD, FreeBSD, OpenBSD.

Other changes listed below, per component.

Contributors to this release: Alex Hornung, Chris Roddy, Frank
Groeneveld, Fredrik Thulin, Julien Pivotto, Martin Jackson, Sebastian
Wiesinger, Stig Sandbeck Mathisen

### munin::node

- Add "host_name" parameter to override the host name of the munin
  node.

- Add "file_group" parameter, used for configuration and log files.

- Add "log_dir" parameter.

- Improved handling of "allow" ACL parameter.

### munin::master

- Improved collection logic. Set "collect_nodes" to "mine" to collect
  nodes which are targeted for this master, or "unclaimed" to pick up
  nodes not aimed a specific master.

- Add global tls_* parameters for connecting to nodes.

- Add "dbdir", "htmldir", "rundir" parameters.

- Add "extra_config" parameter, which takes an array of extra
  configuration lines for munin.conf.

### munin::plugin

- Support absolute paths as target for a plugin.

## [0.0.6] - 2014-12-05

- Retracted, had a breaking bug on older (3.4.x) puppet versions.

## [0.0.5] - 2014-03-19

- Support multiple masters with different nodes
  (Thanks: Cristian Gae)

- Support older (1.4.6) munin versions
  (Thanks: Sergio Oliveira)

- Update for compatibility with puppet 3.4
  (Thanks: Harald Skoglund)

- Easier configuration with more parameters. All parameters have
  trivial validation.

### munin::master

- new parameter "config_root". Defaults should match supported
  operating systems.

### munin::plugin

- new parameter "config_root". Defaults should match supported
  operating systems.

### munin::node

- new parameter "address". Default is $::fqdn. This will be used as
  the "address" when registering with the munin master.

- new parameter "config_root". Defaults should match supported
  operating systems.

- new parameter "package_name".  Default should match supported
  operating systems.

- new parameter "service_name".  Default should match supported
  operating systems.

- new parameter "service_ensure". Default is "". Possible values: "",
  "running" or "stopped".

### munin::params

- new class

## [0.0.4] - 2013-08-13

Bugfix for the munin::plugin define.

- Bugfix: Ensure that we can run tests on ruby 1.8.

- Bugfix: No longer requires the class `Munin::Plugins`, which does
  not exist in this module.
  ([#3](https://github.com/ssm/ssm-munin/issues/3))

- The `ensure` attribute no longer defaults to "link". If not set, a
  potentially existing plugin with the same name is not touched.

- Plugin and configuration directories are now configurable.

- Improved rspec tests, which now actually match the documentation.

## [0.0.2] - 2013-06-31

A few pull requests

- Bugfix: Install munin package before creating munin-conf.d directory
  ([#1](https://github.com/ssm/ssm-munin/pull/1))

- Make graph strategy configurable
  ([#2](https://github.com/ssm/ssm-munin/pull/2))

- Improve documentation

## [0.0.1] - 2013-06-02

Initial release

[unreleased]: https://github.com/ghstwhl/ghstwhl-munin/compare/1.0.0...main
[1.0.0]: https://github.com/ghstwhl/ghstwhl-munin/compare/0.5.0...1.0.0
[0.4.0]: https://github.com/ssm/ssm-munin/compare/0.3.0...0.4.0
[0.3.0]: https://github.com/ssm/ssm-munin/compare/0.2.0...0.3.0
[0.2.0]: https://github.com/ssm/ssm-munin/compare/0.1.0...0.2.0
[0.1.0]: https://github.com/ssm/ssm-munin/compare/0.0.10...0.1.0
[0.0.10]: https://github.com/ssm/ssm-munin/compare/0.0.9...0.0.10
[0.0.9]: https://github.com/ssm/ssm-munin/compare/0.0.8...0.0.9
[0.0.8]: https://github.com/ssm/ssm-munin/compare/0.0.7...0.0.8
[0.0.7]: https://github.com/ssm/ssm-munin/compare/0.0.6...0.0.7
[0.0.6]: https://github.com/ssm/ssm-munin/compare/0.0.5...0.0.6
[0.0.5]: https://github.com/ssm/ssm-munin/compare/0.0.4...0.0.5
[0.0.4]: https://github.com/ssm/ssm-munin/compare/0.0.3...0.0.4
[0.0.3]: https://github.com/ssm/ssm-munin/compare/0.0.2...0.0.3
[0.0.2]: https://github.com/ssm/ssm-munin/compare/0.0.1...0.0.2
[0.0.1]: https://github.com/ssm/ssm-munin/commits/0.0.1
