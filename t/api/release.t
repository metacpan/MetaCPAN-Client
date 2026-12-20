use strict;
use warnings;
use Test::More;
use Test::Fatal;

use lib '.';
use t::lib::Functions;

my $mc = mcpan();
can_ok( $mc, 'release' );

my $release = $mc->release('MetaCPAN-API');
isa_ok( $release, 'MetaCPAN::Client::Release' );
can_ok( $release, qw<distribution> );
is( $release->distribution, 'MetaCPAN-API', 'Correct distribution' );
like($release->checksum_sha256, qr/^[a-f0-9]{64}$/, 'Has a sha256 hexdigest');
like($release->checksum_md5, qr/^[a-f0-9]{32}$/, 'Has a md5 hexdigest');

my $mc_cl_release = $mc->release('MICKEY/MetaCPAN-Client-2.044000');
is( $mc_cl_release->distribution, 'MetaCPAN-Client', 'Correct distribution' );
my $changes = $mc_cl_release->changes;
like $changes, qr/^2\.044000    22\.06.26\n\s+\* ResultSet: items return an arrayref/m,
    'changes has correct content';

my $contributors = $mc_cl_release->contributors;
is @$contributors, 1, 'has 1 contributor';
is $contributors->[0]->{pauseid}, 'XSAWYERX', 'has correct contributor';

done_testing;
