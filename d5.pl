:- use_module(library(dcg/basics)).

press(mul(A), Cur, Next) :-
    Next is Cur * A.

press(div(A), Cur, Next) :-
    Next is Cur // A.

press(bksp, Cur, Next) :-
    Next is Cur // 10.

press(app(A), 0, Next) :- Next is A.
press(app(A), Cur, Next) :-
    Next is Cur * 10 + A.

press(oct, Cur, Next) :-
    format(string(OctStr), '~8r', [Cur]),
    number_string(Next, OctStr).

press(rep(A, B), Cur, Next) :-
    number_chars(Cur, Chars),
    maplist(swap(A, B), Chars, NewChars),
    number_chars(Next, NewChars).

swap(A, B, A, B) :- !.
swap(_, _, In, In).

step(N, N).
step(Buttons, Cur, Next) :-
    member(Btn, Buttons),
    press(Btn, Cur, Next).

solve_p1(Buttons, Total) :-
    aggregate_all(
        set(N3),
        (
            step(Buttons, 0, N1),
            step(Buttons, N1, N2),
            step(Buttons, N2, N3)
        ), Unique),
    sum_list(Unique, Total).

buttons([B  |Bs]) --> blanks, button(B), !, buttons(Bs).
buttons([]) --> blanks.

button(oct) --> "[oct]".
button(bksp) --> "[bksp]".
button(app(A)) --> "[", integer(A), "]".
button(mul(A)) --> "[*", integer(A), "]".
button(div(A)) --> "[/", integer(A), "]".
button(rep(A, B)) --> "[", digit(CA), "->", digit(CB), "]",
    {char_code(A, CA), char_code(B, CB)}.


parse(File, Buttons) :-
    phrase_from_file(buttons(Buttons), File).

p1(Total) :-
    parse('d5.txt', Buttons),
    solve_p1(Buttons, Total).


step_p2(Buttons, Cur, Next) :-
    member(Btn, Buttons),
    press(Btn, Cur, RawNext),
    ( RawNext > 9999 -> Next = Cur ; Next = RawNext ).

:- table reachable/2.
reachable(_, 0).
reachable(Buttons, N) :-
    reachable(Buttons, N1),
    step_p2(Buttons, N1, N).

p2(Total) :-
    parse('d5.txt', Buttons),
    aggregate_all(set(N), reachable(Buttons, N), Unique),
    sum_list(Unique, Total).
