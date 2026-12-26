:- use_module(library(dcg/basics)).
:- use_module(library(chr)).
:- use_module(library(clpq)).
%% parse
pair(X, Y) --> integer(X), ",", integer(Y).
label(Name) --> nonblanks(Codes), {atom_codes(Name, Codes)}.

desc(at(X, Y)) --> "at ", pair(X, Y).

desc(offset(DX, DY, Base)) --> pair(DX, DY), " from ", label(Base).

desc(between(A, B)) --> "between ", label(A), " and ", label(B).

inst(location(Name, Desc)) --> label(Name), " is ", desc(Desc).

insts([]) --> blanks.
insts([I|Is]) -->
    inst(I),
    eol,
    insts(Is).


%% meaning - TIL CLP(Q) and CHR
:- chr_constraint location/2.
% a location has exactly one position
location(N, at(X, Y)) \ location(N, at(U, V)) <=>
    X = U,
    Y = V.

location(N, offset(DX, DY, Base)) <=>
    location(N, at(X, Y)),
    location(Base, at(X0, Y0)),
    {X = X0 + DX,
     Y = Y0 + DY}.

location(Z, between(A, B)) <=>
    location(Z, at(XZ, YZ)),
    location(A, at(XA, YA)),
    location(B, at(XB, YB)),
    { 2 * XZ = XA + XB,
      2 * YZ = YA + YB }.

locations(Instructions, Name, X, Y) :-
    location(Name, at(X, Y)),
    maplist(call, Instructions),
    number(X),
    number(Y).

solve(Instructions, Name, X, Y) :-
    findall(A-B, locations(Instructions, Name, A, B), [X-Y]).

p1(X, Y) :-
    phrase_from_file(insts(Is), 'd7/1.txt'),
    solve(Is, 'SHOVEL', X, Y).

p2(X, Y) :-
    phrase_from_file(insts(Is), 'd7/1.txt'),
    solve(Is, 'X', X, Y).
