%% Parse
:- dynamic edge/2.
:- table depth(_, min).
:- table dist(_, _, min).

load_graph(File) :-
    retractall(edge(_, _)),
    abolish_all_tables,
    read_file_to_string(File, Text, []),
    split_string(Text, "\n", "\r\n ", Lines),
    forall(member(Line, Lines), load_line(Line)).

load_line(Line) :-
    split_string(Line, "-,", " ", Tokens),
    maplist(number_string, [U  |Vs], Tokens),
    forall(member(V, Vs), (add_edge(U, V), add_edge(V, U))).

add_edge(U, V) :-
    ( edge(U, V) -> true ; assertz(edge(U, V)) ).

%% Part 1

border(U) :-
    setof(V, edge(U, V), Ns),
    length(Ns, L),
    L < 4.

depth(U, 0) :- border(U).
depth(U, D) :- depth(V, DV), edge(V, U), D is DV + 1.

middle(M) :-
    aggregate_all(max(D, U), depth(U, D), max(_, M)).

p1(File, Middle) :-
    load_graph(File),
    middle(Middle).

%% Part 2
dist(U, U, 0).
dist(Start, U, D) :- dist(Start, V, DV), edge(V, U), D is DV + 1.

corner(Light) :- setof(Neighbour, edge(Light, Neighbour), [_, _]).

% top left and right
adj_corners(Left, Right) :-
    corner(Left),
    corner(Right),
    corner(Other),
    dif(Right, Other),
    dist(Left, Right, D1),
    dist(Left, Other, D2),
    D1 = D2.

% If Left is the origin, +X move to right and +Y move down
relative(Left, Right, Light, X, Y) :-
    dist(Left, Right, Span),
    dist(Left, Light, FromLeft), % X + Y
    dist(Right, Light, FromRight), % Y + Span - X
    X is (FromLeft - FromRight + Span) // 2,
    Y is (FromLeft + FromRight - Span) // 2.

/*
known(1,11,20).
known(2,10,22).
known(3,12,20).
*/

known(1, 47, 30).
known(2, 29, 59).
known(3, 56, 35).

% we can generate different origins based on known coords
implied_origin(Left, Right, X0, Y0) :-
    adj_corners(Left, Right),
    known(Light, X, Y),
    relative(Left, Right, Light, XL, YL),
    X0 is X - XL,
    Y0 is Y - YL.

% but true origin should be consistent across 3 generations.
true_origin(Left, Right, X0, Y0) :-
    setof(X-Y,
          implied_origin(Left, Right, X, Y),
          Origins),
    Origins = [X0-Y0].

p2(File, Light, TX, TY) :-
    load_graph(File),
    true_origin(Left, Right, X0, Y0),
    relative(Left, Right, Light, X, Y),
    TX is X0 + X,
    TY is Y0 + Y.

