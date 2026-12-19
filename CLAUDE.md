# CPAN::Audit

The `cpan-audit` program and its modules. They check CPAN distributions
against known security advisories. Viacheslav Tykhanovskyi wrote it, and
brian d foy maintains it. This file is not distributed.

## Layout

* `lib/CPAN/Audit.pm` has one `command_*` method for each command. Its
  `$VERSION` is the distribution version, in the form `YYYYMMDD.NNN`.
* `lib/CPAN/Audit/Query.pm` finds advisories, `Version.pm` compares
  versions and ranges, and `Filter.pm` handles excludes.
* `lib/CPAN/Audit/Installed.pm` finds installed modules. `Discover.pm`
  reads `cpanfile` and `cpanfile.snapshot`.
* `lib/CPAN/Audit/FreshnessCheck.pm` warns about an old database.
* `script/cpan-audit` is a modulino: options, output, and exit values.
* The script and the support modules have their own version numbers.
  Bump the one in each file that changes.
* `Makefile.PL` is a modulino too. `require` it and call `arguments`.

## The database

The advisories are not in this repo. They come from CPANSA::DB, which is
released from https://github.com/briandfoy/cpan-security-advisory. Fix
wrong data there.

## Perl

The minimum is v5.20 (`MIN_PERL_VERSION` in `Makefile.PL`).

## Tests

* `prove -l -r t` runs everything. `make test` runs only the files listed
  in `t/test_manifest` (Test::Manifest), so add new tests there and to
  `MANIFEST`.
* Run the tests from the root of the repo. They start `script/cpan-audit`.
* Most of the tests in `t/cli` use the CPANSA::DB that is installed, so a
  new advisory can change a result. `TestCommand` in `t/lib` runs the
  program with `--no-corelist`.

## Behavior to keep

* Exit values: 0 for no advisories, 64 plus the count (up to 62), 255
  for errors, and always 0 for a report with `--exit-zero`.
* A version with no comparator means `>=`. `installed` uses `==` (#62).
* `format_json` returns characters, not octets, because STDOUT already
  has a UTF-8 layer (#80).
* There are no colors when the output is not interactive (#81).
* `in_range` returns false for a range it can't parse.
