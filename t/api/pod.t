use strict;
use warnings;
use Test::More;

use lib 't/lib';
use MCTest;

my $mc = mcpan();
can_ok( $mc, 'pod' );

my $pod = $mc->pod('MetaCPAN::API');
isa_ok( $pod, 'MetaCPAN::Client::Pod' );
can_ok( $pod, qw<html x_pod x_markdown plain name> );
like( $pod->x_pod, qr/=head1/, 'got pod' );

done_testing;
