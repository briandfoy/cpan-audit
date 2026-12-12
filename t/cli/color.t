use strict;
use warnings;
use lib 't/lib';
use Test::More;
use Capture::Tiny qw(capture);
use TestCommand;

# GitHub #81 - colors could not be turned off

my $escape = qr/\e\[/;

subtest 'non-interactive output has no colors' => sub {
	subtest 'dist with advisories' => sub {
		my ( $stdout, $stderr, $exit ) = TestCommand->command( 'dist', 'Crypt-CBC', '2.33' );

		like   $stdout, qr/Crypt-CBC/, 'there is a report';
		unlike $stdout, $escape, 'no escape sequences on STDOUT';
		unlike $stderr, $escape, 'no escape sequences on STDERR';
	};

	subtest 'deps messages from the library' => sub {
		my ( $stdout, $stderr, $exit ) =
			TestCommand->command( 'deps', '.', '--exclude', 'CVE-2011-4116' );

		like   $stderr, qr/Discovered \d+ dependencies/, 'there is a message';
		unlike $stderr, $escape, 'no escape sequences on STDERR';
	};

	subtest 'error messages' => sub {
		my ( $stdout, $stderr, $exit ) = TestCommand->command( 'show', 'CPANSA-UNKNOWN' );

		like   $stderr, qr/Error:/, 'there is an error';
		unlike $stderr, $escape, 'no escape sequences on STDERR';
	};
};

subtest 'format_text respects no_color' => sub {
	require './script/cpan-audit';

	my $result = {
		meta  => { command => 'dist' },
		dists => {
			'Foo-Bar' => {
				version    => '1.0',
				advisories => [ { id => 'CPANSA-Foo-Bar-0001', description => 'bad' } ],
			},
		},
	};

	like   main::format_text( $result, {} ),                $escape, 'colored by default';
	unlike main::format_text( $result, { no_color => 1 } ), $escape, 'no colors with no_color';
	unlike main::format_text( $result, { ascii    => 1 } ), $escape, 'no colors with ascii';
};

subtest 'CPAN::Audit accepts no_color' => sub {
	require CPAN::Audit;

	my $audit = CPAN::Audit->new( no_color => 1 );
	ok $audit->{no_color}, 'no_color is kept';

	my ( $stdout, $stderr ) = capture { $audit->verbose('__RED__message__RESET__') };
	is $stderr, "message\n", 'verbose message has no colors';
};

done_testing;
