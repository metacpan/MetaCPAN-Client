use strict;
use warnings;

use Test::More;
use Ref::Util qw< is_hashref >;
use HTTP::Tiny;
use MetaCPAN::Client;
use MetaCPAN::Client::Scroll;
use MetaCPAN::Client::Release;

use lib 't/lib';
use MCTest;

my $client = mcpan();

my $scroller = MetaCPAN::Client::Scroll->new(
   ua       => $client->ua,
   base_url => $client->request->base_url,
   index    => 'release',
   body     => { query => { term => { distribution => 'MetaCPAN-Client' } } },
   size     => 50,
);
isa_ok( $scroller, 'MetaCPAN::Client::Scroll' );

can_ok(
    $scroller,
    qw< aggregations base_url body _buffer
        BUILDARGS DEMOLISH _fetch_next _id
        next size time total index ua >
);

my $next = $scroller->next;
ok( is_hashref($next), 'next doc returns a hashref' );

my $rel = MetaCPAN::Client::Release->new_from_request( $next->{'_source'}, $client );
isa_ok( $rel, 'MetaCPAN::Client::Release' );
is( $rel->distribution, 'MetaCPAN-Client', 'release object can be created from next doc' );

my $got = 1;  # we call ->next once above
while ( my $n = $scroller->next ) { $got++ }
is( $got, $scroller->total, 'can read all matching docs' );

done_testing;
