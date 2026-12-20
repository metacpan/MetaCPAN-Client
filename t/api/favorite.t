use strict;
use warnings;
use Test::More;
use Test::Fatal;

use lib 't/lib';
use MCTest;

my $mc = mcpan();
can_ok( $mc, 'favorite' );

foreach my $option ( { author => 'XSAWYERX' }, { dist => 'MetaCPAN-Client' } ) {
    my $rs = $mc->favorite($option);
    isa_ok( $rs, 'MetaCPAN::Client::ResultSet' );
    can_ok( $rs, qw<index scroller> );
    is( $rs->index, 'favorite', 'Correct resultset index' );
    isa_ok( $rs->scroller, 'MetaCPAN::Client::Scroll' );
}

done_testing;
