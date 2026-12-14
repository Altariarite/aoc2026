barcode([o, _, _, v, _, _, _, y]).


valid(Pattern, Barcode) :-
    Pattern = [_ |_],
    append(Pattern, Rest, Barcode),
    valid(Pattern, Rest).
% Base Case: Barcode is a prefix of Pattern
valid(Pattern, Barcode) :-
    append(Barcode, _, Pattern).

min_len(Barcode, Len) :-
    length(Barcode, MaxLen),
    once((
             between(1, MaxLen, Len),
             length(Pattern, Len),
             valid(Pattern, Barcode)
         )).

char_color('?', _) :- !.
char_color(C, C).

parse(Line, Barcode) :-
    string_chars(Line, Chars),
    maplist(char_color, Chars, Barcode).

read_file(File, Lines) :-
    read_file_to_string(File, Content, []),
    split_string(Content, "\n", "\n\r\t ", Lines).

p1(File, Total) :-
    read_file(File, Lines),
    maplist(parse, Lines, Barcodes),
    maplist(min_len, Barcodes, Lens),
    sum_list(Lens, Total).


p2(File, Total) :-
    read_file(File, Lines),
    atomics_to_string(Lines,Joined),
    parse(Joined, Barcode),
    min_len(Barcode, Total).
