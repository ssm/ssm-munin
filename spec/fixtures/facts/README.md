# Local FacterDB fixtures

These fact files cover OS releases that the current `facterdb` release does not
ship yet:

- Ubuntu 26.04 LTS (derived from the 24.04 facts)
- FreeBSD 15 (derived from the 14 facts)
- DragonFly BSD 6.2 and 6.4 (based on the FreeBSD facts)
- Arch Linux (based on the newest available Arch facts; Arch is rolling)

They are loaded through `FACTERDB_SEARCH_PATHS` in `spec/spec_helper.rb` and
are only used by the unit tests. Replace a fixture with a real `facterdb`
release as soon as one becomes available.
