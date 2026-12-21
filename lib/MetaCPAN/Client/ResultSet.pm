use strict;
use warnings;
package MetaCPAN::Client::ResultSet;
# ABSTRACT: A Result Set

our $VERSION = '2.045001';

use Moo;
use Carp;

use MetaCPAN::Client::Types qw< ArrayRef InstanceOf >;

has index => (
    is       => 'ro',
    isa      => sub {
        croak 'Invalid index' unless
            grep { $_ eq $_[0] } qw<author cover cve distribution favorite
                                   file module permission release mirror package>;
    },
    lazy => 1,
);

# in case we're returning from a scrolled search
has scroller => (
    is        => 'ro',
    isa       => InstanceOf['MetaCPAN::Client::Scroll'],
    predicate => 'has_scroller',
);

# in case we're returning from a fetch
has items => (
    is      => 'ro',
    isa     => ArrayRef,
    lazy    => 1,
    default => sub {
        my $self = shift;
        return [] unless $self->has_scroller;

        my @items;
        while ( defined( my $result = $self->scroller->next ) ) {
            push @items, $result;
        }
        return \@items;
    },
);

has total => (
    is      => 'ro',
    default => sub {
        my $self = shift;

        return $self->has_scroller ? $self->scroller->total
                                   : scalar @{ $self->items };
    },
);

has 'class' => (
    is      => 'ro',
    lazy    => 1,
    builder => '_build_class',
);

has client => (
    is      => 'ro',
    lazy    => 1,
    builder => '_build_client',
);

sub _build_client {
    # this should never happen
    require MetaCPAN::Client;
    return MetaCPAN::Client->new;
}

around BUILDARGS => sub {
    my ( $orig, $class, @args ) = @_;
    my $args = $class->$orig(@args);

    exists $args->{scroller} or exists $args->{items}
        or croak 'ResultSet must get either scroller or items';

    exists $args->{scroller} and exists $args->{items}
        and croak 'ResultSet must get either scroller or items, not both';

    exists $args->{index} or exists $args->{class}
        or croak 'Must pass either index or target class to ResultSet';

    exists $args->{index} and exists $args->{class}
        and croak 'Must pass either index or target class to ResultSet, not both';

    return $args;
};

sub BUILD {
    my ( $self ) = @_;
    $self->class; # vivify and validate
}

sub next {
    my $self   = shift;
    my $result = $self->has_scroller ? $self->scroller->next
                                     : shift @{ $self->items };

    defined $result or return;

    return $self->class->new_from_request( $result->{'_source'} || $result->{'fields'} || $result, $self->client );
}

sub aggregations {
    my $self = shift;

    return $self->has_scroller ? $self->scroller->aggregations : {};
}

sub _build_class {
    my $self = shift;
    $self->client->_result_class_for($self->index);
}

1;

__END__

=for stopwords scroller

=head1 DESCRIPTION

Object representing a result from Elastic Search. This is used for the complex
(as in L<non-simple|MetaCPAN::Client/"SEARCH SPEC">) queries to MetaCPAN. It
provides easy access to the scroller and aggregations.

=head1 ATTRIBUTES

=head2 scroller

An L<MetaCPAN::Client::Scroll> object.

=head2 items

An arrayref of items to manually scroll over, instead of a scroller object.

=head2 index

The entity of the result set. Available indices:

=over 4

=item * author

=item * distribution

=item * module

=item * release

=item * favorite

=item * file

=back

=head2 aggregations

The aggregations available in the Elastic Search response.

=head1 METHODS

=for Pod::Coverage BUILDARGS BUILD

=head2 next

Iterator call to fetch the next result set object.

=head2 total

Iterator call to fetch the total amount of objects available in result set.

=head2 has_scroller

Predicate for ES scroller presence.
