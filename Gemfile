source ENV['GEM_SOURCE'] || 'https://rubygems.org'

def location_for(place_or_version, fake_version = nil)
  git_url_regex = %r{\A(?<url>(https?|git)[:@][^#]*)(#(?<branch>.*))?}
  file_url_regex = %r{\Afile:\/\/(?<path>.*)}

  if place_or_version && (git_url = place_or_version.match(git_url_regex))
    [fake_version, { git: git_url[:url], branch: git_url[:branch], require: false }].compact
  elsif place_or_version && (file_url = place_or_version.match(file_url_regex))
    ['>= 0', { path: File.expand_path(file_url[:path]), require: false }]
  else
    [place_or_version, { require: false }]
  end
end

if ENV['PUPPET_GEM_VERSION']
  gem 'puppet', *location_for(ENV['PUPPET_GEM_VERSION'])
else
  gem 'puppet', '>= 8.0', '< 10.0', require: false
end

group :development, :test do
  gem 'deep_merge', '~> 1.2',        require: false
  gem 'facterdb', '~> 4.5',          require: false
  gem 'metadata-json-lint', '~> 4.0', require: false
  gem 'puppet-strings', '~> 4.0',    require: false
  gem 'puppetlabs_spec_helper', '~> 9.0', require: false
  gem 'rspec-puppet', '~> 6.0',      require: false
  gem 'rspec-puppet-facts', '~> 6.3', require: false
  gem 'rubocop', '~> 1.75',          require: false
end

group :system_tests do
  gem 'puppet_litmus', '~> 1.0', require: false
  gem 'serverspec', '~> 2.41',   require: false
end

# Evaluate Gemfile.local and ~/.gemfile if they exist
[
  "#{__FILE__}.local",
  File.join(Dir.home, '.gemfile'),
].each do |gemfile|
  eval(File.read(gemfile), binding) if File.file?(gemfile) && File.readable?(gemfile)
end
# vim: syntax=ruby
