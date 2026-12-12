use strict;
use warnings;
use Test::More;
use JSON ();
use Encode qw(encode_utf8);

# GitHub issue #80: --json output is double-encoded UTF-8
# https://github.com/briandfoy/cpan-audit/issues/80
#
# STDOUT has an :encoding(UTF-8) layer, so format_json must return
# a character string, not UTF-8 octets, or the output is encoded twice.

require './script/cpan-audit';

my $description = "unavailable.\x{a0}More";
my $result = { dists => { 'Crypt-CBC' => { advisories => [ { description => $description } ] } } };

my $json = main::format_json($result);

# simulate what the :encoding(UTF-8) STDOUT layer does
my $octets  = encode_utf8($json);
my $decoded = JSON::decode_json($octets);

is $decoded->{dists}{'Crypt-CBC'}{advisories}[0]{description}, $description,
	'U+00A0 survives one round of output encoding';

done_testing;
