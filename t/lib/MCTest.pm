package MCTest;
use strict;
use warnings;
use MetaCPAN::Client;
use Test::More;
use Exporter qw(import);

our @EXPORT = qw(mcpan);

my $version = $MetaCPAN::Client::VERSION || 'xx';

sub mcpan {
    my $mc = MetaCPAN::Client->new(
        ua_args => [ agent => "MetaCPAN::Client-testing/$version" ],
        @_,
    );

    isa_ok( $mc, 'MetaCPAN::Client' );

    return $mc;
}

1;
