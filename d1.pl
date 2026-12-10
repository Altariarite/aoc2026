:- use_module(library(dcg/basics)).

:- table input/1.
input(L) :-
    phrase_from_file(numbers(L), 'd1.txt').

example([57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57, 45, 57, 76, 43, 43, 76]).

numbers([N|Ns]) --> integer(N), blanks, numbers(Ns).
numbers([]) --> [].

solve(Order, List, Answer) :-
    msort(List, Sorted),
    clumped(Sorted, Clumps),
    sort(2, Order, Clumps, Ordered),
    Ordered = [A-_, B-_, C-_  |_],
    Answer is A * B * C.

p1(Ans) :-
    input(L), solve(@>=, L, Ans).

p2(Ans) :-
    input(L), solve(@=<, L, Ans).
