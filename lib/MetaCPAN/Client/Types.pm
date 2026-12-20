use strict;
use warnings;
package MetaCPAN::Client::Types;
# ABSTRACT: type checking helper class

our $VERSION = '2.045000';

use Type::Library -base;
use Type::Utils -all;
use Types::Standard ();
use Ref::Util qw< is_ref >;

for my $type (
  Types::Standard::Str,
  Types::Standard::Int,
  Types::Standard::ArrayRef,
  Types::Standard::HashRef,
  Types::Standard::Bool,
  Types::Standard::InstanceOf,
  Types::Standard::HasMethods,
) {
  __PACKAGE__->meta->add_type($type);
}

declare 'Time',
  as "Str",
  where { /^[1-9][0-9]*(?:s|m|h)$/ },
  message { "$_ is not in time format (e.g. '5m')" };

__PACKAGE__->meta->make_immutable;

1;
__END__

=for stopwords Str InstanceOf

=head1 TYPES

=head2 ArrayRef

=head2 Bool

=head2 HashRef

=head2 Int

=head2 Str

=head2 Time

=head2 InstanceOf
