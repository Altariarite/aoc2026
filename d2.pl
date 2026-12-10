:- use_module(library(dcg/basics)).

:- table input/1.
input(Chars) :-
    read_file_to_string('d2.txt', Raw, []),
    normalize_space(chars(Chars), Raw).

example([r, o, y, g, b, v]).

pos(r, 0).
pos(o, 1).
pos(y, 2).
pos(g, 3).
pos(b, 4).
pos(v, 5).

distance(C, C, 6) :- !.
distance(C1, C2, D) :-
    pos(C1, P1),
    pos(C2, P2),
    D is (P2 - P1) mod 6.

step(Next, Dist-Curr, NewDist-Next) :-
    distance(Curr, Next, D),
    NewDist is Dist + D.

solve(L, D) :-
    foldl(step, L, 0-r, D-_).

p1(Ans) :-
    input(L), solve(L, Ans).

tag_dist(Color, Dist-Color) :-
    distance(r, Color, Dist).

p2(Ans) :-
    input(L),
    maplist(tag_dist, L, Pairs),
    sort(1, @>=, Pairs, SortedPairs),
    pairs_values(SortedPairs, SortedColors),
    solve(SortedColors, Ans).
