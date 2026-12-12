:- dynamic tree/2.
/* example facts
tree(0,0).
tree(0,2).
tree(0,4).
tree(2,0).
tree(2,2).
tree(2,4).
*/

% there is a square. Top left corner at (R,C).
square(R, C, Side) :-
    tree(R, C),
    tree(R, C1),
    C1 > C,
    Side is C1 - C,
    tree(R1, C),
    R1 is R + Side,
    tree(R1, C1).

grid(R, C) --> [0'#], !, {assertz(tree(R, C)), C1 is C + 1}, grid(R, C1).
grid(R, C) --> [0'.], !, {C1 is C+1}, grid(R, C1).
grid(R, _) --> [0'\n], !, {R1 is R+1}, grid(R1, 0).
grid(_, _) --> [].

load_grid() :-
    retractall(tree(_, _)),
    phrase_from_file(grid(0, 0), 'd3.txt').

load_grid().

p1(Ans) :-
    aggregate_all(count, square(_, _, _), Ans).

/*
tree(0,1).
tree(1,4).
tree(3,0).
tree(4,3).
*/

rsquare(R, C, DR, DC) :-
    tree(R, C),
    tree(R1, C1),
    DR is R1 - R,
    DC is C1 - C,
    DR >= 0,
    DC > 0,
    R2 is R1 + DC,
    C2 is C1 - DR,
    tree(R2, C2),
    R3 is R + DC,
    C3 is C - DR,
    tree(R3, C3).

p2(Ans) :-
    aggregate_all(count, rsquare(_, _, _, _), Ans).
