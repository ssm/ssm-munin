# Contributing

This module has grown over time based on contributions from people using it.
If you follow these guidelines your patch will likely make it into a release a
little quicker.

## Contributing

1. Fork the repo.

2. Install the development dependencies:

   ```sh
   bundle install
   ```

3. Run the tests. We only take pull requests with passing tests.

4. Add a test for your change. Only refactoring and documentation changes
   require no new tests. If you are adding functionality or fixing a bug,
   please add a test.

5. Run the validation suite:

   ```sh
   bundle exec rake spec validate lint
   ```

6. Push to your fork and submit a pull request.

## Supported versions

The module supports Puppet 8 and 9. The unit tests run against every OS
listed in `metadata.json`; the test matrix is driven by the
`operatingsystem_support` section and by `spec/fixtures/facts`.

## Running the unit tests

The unit test suite covers all classes and defined types, with a 100%
resource coverage gate. Run it with:

```sh
bundle exec rake spec
```

To test against a specific Puppet version:

```sh
PUPPET_GEM_VERSION='~> 8.0' bundle exec rake spec
```

## Testing against Puppet 9

Puppet 9 is not published on RubyGems yet. It is distributed as the
`puppet-agent` package in Puppet's protected package repository, which is the
same repository used by the p9 control repo's dev container. In that
environment the agent is installed under `/opt/puppetlabs`, for example:

```sh
/opt/puppetlabs/puppet/bin/puppet --version
# 9.1.4
```

To run the unit suite against the agent's Puppet 9, install the test gems into
a scratch gem directory with the agent's Ruby, then run rspec:

```sh
gem_home=/tmp/puppet9-test-gems

/opt/puppetlabs/puppet/bin/gem install --install-dir "$gem_home" \
  --no-document --no-wrappers \
  rspec rspec-puppet rspec-puppet-facts facterdb deep_merge \
  'mocha:<3' pathspec puppet-lint rspec-github

# RubyGems can mis-resolve these two against the agent's Puppet 9. All of
# their dependencies are already installed above.
/opt/puppetlabs/puppet/bin/gem install --install-dir "$gem_home" \
  --no-document --no-wrappers --ignore-dependencies \
  'puppetlabs-syntax:7.2.1' 'puppetlabs_spec_helper:9.0.1'

# The fixtures are normally created by `rake spec`.
bundle exec rake spec_prep

rspec_exe=$(ls -d "$gem_home"/gems/rspec-core-*/exe/rspec | tail -1)

GEM_HOME="$gem_home" \
GEM_PATH="$gem_home:$(/opt/puppetlabs/puppet/bin/gem env gempath)" \
  /opt/puppetlabs/puppet/bin/ruby "$rspec_exe" spec/classes spec/defines
```

This runs the full unit suite against the Puppet 9 agent's bundled Ruby and
Puppet, independently of the Puppet 8 gem used by `bundle exec rake spec`.

CI runs the same procedure in the `puppet9` job. That job uses the
`FORGE_API_KEY` secret from the `development` GitHub environment to
authenticate to the protected package repository. Because the pipeline has
access to that secret, it only runs when:

* the PR author is a repository contributor (`OWNER`, `MEMBER`, or
  `COLLABORATOR`), or
* a repository contributor approves the PR (`pull_request_review`), or
* a user with write access starts a manual `workflow_dispatch` run.

The `authorize` job performs this check without secrets. Pull requests from
untrusted authors show the authorization check and skipped jobs until a
contributor approves them, after which the full pipeline runs against the PR
head.

## Syntax, style and metadata

```sh
bundle exec rake validate
bundle exec rake lint
bundle exec rake metadata_lint
```

## Integration tests

The acceptance tests use [Litmus](https://github.com/puppetlabs/puppet_litmus).
Provision one of the images listed in `provision.yaml`, install the module and
run the tests:

```sh
bundle exec rake 'litmus:provision[docker,litmusimage/debian:12]'
bundle exec rake litmus:install_agent
bundle exec rake litmus:install_module
bundle exec rake litmus:acceptance:parallel
```

Remember to tear the container down afterwards:

```sh
bundle exec rake litmus:tear_down
```

## Documentation

`REFERENCE.md` is generated from the Puppet Strings comments in the
manifests. Regenerate it after changing parameters or documentation:

```sh
bundle exec rake strings:generate:reference
```

Keep `README.md` and `CHANGELOG.md` in sync with behaviour changes.
