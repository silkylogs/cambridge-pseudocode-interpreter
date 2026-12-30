#+feature dynamic-literals
package main

import "core:fmt"
import "core:strconv"
import "core:testing"
import "core:slice"
import "core:log"

isalpha :: proc(c: u8) -> bool {
    return c >= 'a' && c <= 'z' \
        || c >= 'A' && c <= 'Z'
}

isalnum :: proc(c: u8) -> bool {
    return isalpha(c) \
        || c >= '0' && c <= '9'
}

// ---

TokenKind :: enum {
    nil,
    LITERAL_INTEGER,
    LITERAL_REAL,
    LITERAL_STRING,
    LITERAL_CHAR,
    LITERAL_DATE,
    LITERAL_BOOLEAN_TRUE,
    LITERAL_BOOLEAN_FALSE,
    PUNC_DOUBLE_QUOTE,
    PUNC_SINGLE_QUOTE,
    PUNC_COLON,
    PUNC_LBRACKET,
    PUNC_RBRACKET,
    PUNC_LPAREN,
    PUNC_RPAREN,
    PUNC_LBRACE,
    PUNC_RBRACE,
    IDENTIFIER,
    WHITESPACE,
    NEWLINE,
    OP_DOT,
    OP_MINUS,
    OP_PLUS,
    OP_MUL,
    OP_EQUALS,
    COMMENT,
    OP_REAL_DIV,
    OP_NOT_EQUALS,
    OP_ASSIGN,
    OP_LESS_THAN_OR_EQUALS,
    OP_LESS_THAN,
    OP_GREATER_THAN_OR_EQUALS,
    OP_GREATER_THAN,
    OP_AND,
    KEYWORD_APPEND,
    KEYWORD_ARRAY,
    ADT_BOOLEAN,
    KEYWORD_BYREF,
    KEYWORD_BYVALUE,
    KEYWORD_CALL,
    KEYWORD_CASE,
    ADT_CHAR,
    KEYWORD_CLOSEFILE,
    KEYWORD_CONSTANT,
    ADT_DATE,
    KEYWORD_DECLARE,
    OP_DIV,
    KEYWORD_ELSE,
    KEYWORD_ENDCASE,
    KEYWORD_ENDFUNCTION,
    KEYWORD_ENDIF,
    KEYWORD_ENDPROCEDURE,
    KEYWORD_ENDTYPE,
    KEYWORD_ENDFOR,
    KEYWORD_EOF,
    KEYWORD_FOR,
    KEYWORD_FUNCTION,
    KEYWORD_GETRECORD,
    KEYWORD_IF,
    KEYWORD_INPUT,
    KEYWORD_INTEGER,
    KEYWORD_MOD,
    OP_NOT,
    KEYWORD_OPENFILE,
    KEYWORD_OR,
    KEYWORD_OTHERWISE,
    KEYWORD_OUTPUT,
    KEYWORD_PROCEDURE,
    KEYWORD_PUTRECORD,
    KEYWORD_RANDOM,
    KEYWORD_RANDOMBETWEEN,
    KEYWORD_READ,
    KEYWORD_READFILE,
    ADT_REAL,
    KEYWORD_REPEAT,
    KEYWORD_RETURN,
    KEYWORD_RETURNS,
    KEYWORD_RND,
    KEYWORD_SEEK,
    KEYWORD_STEP,
    ADT_STRING,
    KEYWORD_THEN,
    KEYWORD_TYPE,
    KEYWORD_UNTIL,
    KEYWORD_WHILE,
    KEYWORD_WRITE,
    KEYWORD_WRITEFILE,
}

// Note: in order to support maximal munch, the words[] must be ordered such that the longer string must be ordered first
// e.g. "//" must be before "/"
// as is evident by the SCREAMING_SNAKE_CASE, do not modify this at runtime
TOKEN_MAP := map[string]TokenKind {
    "<>" = .OP_NOT_EQUALS,
    "<-" = .OP_ASSIGN,
    "-" = .OP_MINUS,
    "<=" = .OP_LESS_THAN_OR_EQUALS,
    "<"  = .OP_LESS_THAN,

    `'` = .PUNC_DOUBLE_QUOTE,
    `"` = .PUNC_SINGLE_QUOTE,
    " " = .WHITESPACE,
    "\t" = .WHITESPACE,
    "\n" = .NEWLINE,
    "+" = .OP_PLUS,
    "*" = .OP_MUL,
    "=" = .OP_EQUALS,
    "." = .OP_DOT,

    `//` = .COMMENT,
    "/"  = .OP_REAL_DIV,
    

    ">=" = .OP_GREATER_THAN_OR_EQUALS,
    ">"  = .OP_GREATER_THAN,

    ":" = .PUNC_COLON,
    "[" = .PUNC_LBRACKET,
    "]" = .PUNC_RBRACKET,
    "(" = .PUNC_LPAREN,
    ")" = .PUNC_RPAREN,
    "{" = .PUNC_LBRACE,
    "}" = .PUNC_RBRACE,

    "AND" = .OP_AND,
    "APPEND" = .KEYWORD_APPEND,
    "ARRAY" = .KEYWORD_ARRAY,

    "BOOLEAN" = .ADT_BOOLEAN,
    "BYREF" = .KEYWORD_BYREF,
    "BYVALUE" = .KEYWORD_BYVALUE,

    "CALL" = .KEYWORD_CALL,
    "CASE" = .KEYWORD_CASE,
    "CHAR" = .ADT_CHAR,
    "CLOSEFILE" = .KEYWORD_CLOSEFILE,
    "CONSTANT" = .KEYWORD_CONSTANT,

    "DATE" = .ADT_DATE,
    "DECLARE" = .KEYWORD_DECLARE,
    "DIV" = .OP_DIV,
    
    "ELSE" = .KEYWORD_ELSE,
    "ENDCASE" = .KEYWORD_ENDCASE,
    "ENDFUNCTION" = .KEYWORD_ENDFUNCTION,
    "ENDIF" = .KEYWORD_ENDIF,
    "ENDPROCEDURE" = .KEYWORD_ENDPROCEDURE,
    "ENDTYPE" = .KEYWORD_ENDTYPE,
    "ENDFOR" = .KEYWORD_ENDFOR,
    "EOF" = .KEYWORD_EOF,
    
    "FALSE" = .LITERAL_BOOLEAN_FALSE,
    "FOR" = .KEYWORD_FOR,
    "FUNCTION" = .KEYWORD_FUNCTION,
    
    "GETRECORD" = .KEYWORD_GETRECORD,
    
    "IF" = .KEYWORD_IF,
    "INPUT" = .KEYWORD_INPUT,
    "INTEGER" = .KEYWORD_INTEGER,
    
    "MOD" = .KEYWORD_MOD,
    
    "NOT" = .OP_NOT,
    
    "OPENFILE" = .KEYWORD_OPENFILE,
    "OR" = .KEYWORD_OR,
    "OTHERWISE" = .KEYWORD_OTHERWISE,
    "OUTPUT" = .KEYWORD_OUTPUT,
    
    "PROCEDURE" = .KEYWORD_PROCEDURE,
    "PUTRECORD" = .KEYWORD_PUTRECORD,
    
    "RANDOM" = .KEYWORD_RANDOM,
    "RANDOMBETWEEN" = .KEYWORD_RANDOMBETWEEN,
    "READ" = .KEYWORD_READ,
    "READFILE" = .KEYWORD_READFILE,
    "REAL" = .ADT_REAL,
    "REPEAT" = .KEYWORD_REPEAT,
    "RETURN" = .KEYWORD_RETURN,
    "RETURNS" = .KEYWORD_RETURNS,
    "RND" = .KEYWORD_RND,
    
    "SEEK" = .KEYWORD_SEEK,
    "STEP" = .KEYWORD_STEP,
    "STRING" = .ADT_STRING,
    
    "THEN" = .KEYWORD_THEN,
    "TRUE" = .LITERAL_BOOLEAN_TRUE,
    "TYPE" = .KEYWORD_TYPE,
    
    "UNTIL" = .KEYWORD_UNTIL,
    
    "WHILE" = .KEYWORD_WHILE,
    "WRITE" = .KEYWORD_WRITE,
    "WRITEFILE" = .KEYWORD_WRITEFILE,
};

Token :: struct {
    kind: TokenKind,
    idx, length: int,
}

match_words :: proc(str: string) -> (TokenKind, int, bool) {
    for sub_str, kind in TOKEN_MAP {
        if len(sub_str) > len(str) {
            continue
        }

        found := true
        for _,i in sub_str {
            found &= sub_str[i] == str[i]
        }

        if found {
            return kind, len(sub_str), true
        }
    }

    return nil, 0, false
}

// including illegal ones with underscores in them. 
// they will be reported in a later stage.
match_identifier :: proc(str: string) -> (TokenKind, int, bool) {
    if len(str) <= 0 {
        return TokenKind {}, 0, false
    }

    if isalpha(u8(str[0])) || str[0] == '_' {
        length := 0
        for c in str {
            if isalnum(u8(c)) || str[0] == '_' {
                length += 1
            } else {
                break
            }
        }
        return .IDENTIFIER, length, true
    } else {
        return TokenKind {}, 0, false
    }
}

match_date_literal :: proc(str: string) -> (TokenKind, int, bool) {
    if len(str) < 10 {
        return TokenKind {}, 0, false
    }

    return .LITERAL_DATE, 10, true
}



tokenise_single :: proc(str: string, current_idx: int) -> (Token, bool) {
    // skip comments

    remainder_of_string := str[current_idx:]

    kind, length, found := match_words(remainder_of_string)
    if found {
        rv := Token {
            idx = current_idx,
            length = length,
            kind = kind,
        }
        return rv, true
    }

    kind, length, found = match_identifier(remainder_of_string)
    if found {
        rv := Token {
            kind = kind,
            idx = current_idx,
            length = length,
        }
        return rv, true
    }

    kind, length, found = match_date_literal(remainder_of_string)
    if found {
        rv := Token {
            kind = kind,
            idx = current_idx,
            length = length,
        }
        return rv, true
    }

    return Token {}, false
}

tokenise :: proc(str: string, toks: ^[dynamic]Token) {
    current_idx := 0

    token, found := Token {}, true
    for found {
        token, found = tokenise_single(str[:], current_idx)
        if found {
            current_idx += token.length
            append(toks, token)
        }
    }
}

// ---

@test
test_match_words_basic :: proc(t: ^testing.T) {
    kind, length, ok := match_words("DECLARE")
    testing.expect(t, ok)

    got := length
    expected := len("DECLARE")

    testing.expect(t, got == expected && kind == .KEYWORD_DECLARE)
}

@test
test_match_words_wrong :: proc(t: ^testing.T) {
    _, length, ok := match_words("DECLAR")
    testing.expect(t, ok == false)
}

@test
test_tokenise_single :: proc(t: ^testing.T) {
    str := "DECLARE Foo : Bar"
    
    token, found := tokenise_single(str, 0)
    testing.expect(t, found)

    expected_str := "DECLARE"
    expected := Token {
        kind = .KEYWORD_DECLARE,
        idx = 0,
        length = len(expected_str),
    }
    log.infof("%v, %v", token, expected)
    testing.expect(t, token == expected)
}

@test
test_tokenise_simple_variable_declaration :: proc(t: ^testing.T) {
    expected := [dynamic]Token {
        Token{
                kind = .KEYWORD_DECLARE,
                idx = 0,
                length = 7,
        },
        Token{
                kind = .WHITESPACE,
                idx = 7,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 8,
                length = 3,
        },
        Token{
                kind = .WHITESPACE,
                idx = 11,
                length = 1,
        },
        Token{
                kind = .PUNC_COLON,
                idx = 12,
                length = 1,
        },
        Token{
                kind = .WHITESPACE,
                idx = 13,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 14,
                length = 3,
        },
    }
    defer delete(expected)

    str := "DECLARE Foo : Bar"
    got := make([dynamic]Token)
    defer delete(got)
    
    tokenise(str, &got)

    testing.expect(t, true)
}

@test
test_tokenise_handling_random_files :: proc(t: ^testing.T) {
        str := 
`DECLARE Pupil : Student
DECLARE NewPupil : Student
DECLARE Position : INTEGER
NewPupil.Surname <- "Johnson"
NewPupil.Firstname <- "Leroy"
NewPupil.DateOfBirth <- 02/01/2005
NewPupil.YearGroup <- 6
NewPupil.FormGroup <- ꞌAꞌ
OPENFILE StudentFile.Dat FOR RANDOM
FOR Position = 20 TO 10 STEP -1
SEEK StudentFile.Dat, Position
GETRECORD StudentFile.Dat, Pupil
SEEK StudentFile.Dat, Position + 1
PUTRECORD StudentFile.Dat, Pupil
ENDFOR
SEEK StudentFile.Dat, 10
PUTRECORD StudentFile.Dat, NewPupil
CLOSEFILE StudentFile.dat
`

    got := make([dynamic]Token)
    defer delete(got)
    tokenise(str, &got)

    expected := [dynamic]Token {
        Token{
                kind = .KEYWORD_DECLARE,
                idx = 0,
                length = 7,
        },
        Token{
                kind = .WHITESPACE,
                idx = 7,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 8,
                length = 5,
        },
        Token{
                kind = .WHITESPACE,
                idx = 13,
                length = 1,
        },
        Token{
                kind = .PUNC_COLON,
                idx = 14,
                length = 1,
        },
        Token{
                kind = .WHITESPACE,
                idx = 15,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 16,
                length = 7,
        },
        Token{
                kind = .NEWLINE,
                idx = 23,
                length = 1,
        },
        Token{
                kind = .KEYWORD_DECLARE,
                idx = 24,
                length = 7,
        },
        Token{
                kind = .WHITESPACE,
                idx = 31,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 32,
                length = 8,
        },
        Token{
                kind = .WHITESPACE,
                idx = 40,
                length = 1,
        },
        Token{
                kind = .PUNC_COLON,
                idx = 41,
                length = 1,
        },
        Token{
                kind = .WHITESPACE,
                idx = 42,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 43,
                length = 7,
        },
        Token{
                kind = .NEWLINE,
                idx = 50,
                length = 1,
        },
        Token{
                kind = .KEYWORD_DECLARE,
                idx = 51,
                length = 7,
        },
        Token{
                kind = .WHITESPACE,
                idx = 58,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 59,
                length = 8,
        },
        Token{
                kind = .WHITESPACE,
                idx = 67,
                length = 1,
        },
        Token{
                kind = .PUNC_COLON,
                idx = 68,
                length = 1,
        },
        Token{
                kind = .WHITESPACE,
                idx = 69,
                length = 1,
        },
        Token{
                kind = .KEYWORD_INTEGER,
                idx = 70,
                length = 7,
        },
        Token{
                kind = .NEWLINE,
                idx = 77,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 78,
                length = 8,
        },
        Token{
                kind = .OP_DOT,
                idx = 86,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 87,
                length = 7,
        },
        Token{
                kind = .WHITESPACE,
                idx = 94,
                length = 1,
        },
        Token{
                kind = .OP_ASSIGN,
                idx = 95,
                length = 2,
        },
        Token{
                kind = .WHITESPACE,
                idx = 97,
                length = 1,
        },
        Token{
                kind = .PUNC_SINGLE_QUOTE,
                idx = 98,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 99,
                length = 7,
        },
        Token{
                kind = .PUNC_SINGLE_QUOTE,
                idx = 106,
                length = 1,
        },
        Token{
                kind = .NEWLINE,
                idx = 107,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 108,
                length = 8,
        },
        Token{
                kind = .OP_DOT,
                idx = 116,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 117,
                length = 9,
        },
        Token{
                kind = .WHITESPACE,
                idx = 126,
                length = 1,
        },
        Token{
                kind = .OP_ASSIGN,
                idx = 127,
                length = 2,
        },
        Token{
                kind = .WHITESPACE,
                idx = 129,
                length = 1,
        },
        Token{
                kind = .PUNC_SINGLE_QUOTE,
                idx = 130,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 131,
                length = 5,
        },
        Token{
                kind = .PUNC_SINGLE_QUOTE,
                idx = 136,
                length = 1,
        },
        Token{
                kind = .NEWLINE,
                idx = 137,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 138,
                length = 8,
        },
        Token{
                kind = .OP_DOT,
                idx = 146,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 147,
                length = 11,
        },
        Token{
                kind = .WHITESPACE,
                idx = 158,
                length = 1,
        },
        Token{
                kind = .OP_ASSIGN,
                idx = 159,
                length = 2,
        },
        Token{
                kind = .WHITESPACE,
                idx = 161,
                length = 1,
        },
        Token{
                kind = .LITERAL_DATE,
                idx = 162,
                length = 10,
        },
        Token{
                kind = .NEWLINE,
                idx = 172,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 173,
                length = 8,
        },
        Token{
                kind = .OP_DOT,
                idx = 181,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 182,
                length = 9,
        },
        Token{
                kind = .WHITESPACE,
                idx = 191,
                length = 1,
        },
        Token{
                kind = .OP_ASSIGN,
                idx = 192,
                length = 2,
        },
        Token{
                kind = .WHITESPACE,
                idx = 194,
                length = 1,
        },
        Token{
                kind = .LITERAL_DATE,
                idx = 195,
                length = 10,
        },
        Token{
                kind = .OP_DOT,
                idx = 205,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 206,
                length = 9,
        },
        Token{
                kind = .WHITESPACE,
                idx = 215,
                length = 1,
        },
        Token{
                kind = .OP_ASSIGN,
                idx = 216,
                length = 2,
        },
        Token{
                kind = .WHITESPACE,
                idx = 218,
                length = 1,
        },
        Token{
                kind = .LITERAL_DATE,
                idx = 219,
                length = 10,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 229,
                length = 6,
        },
        Token{
                kind = .WHITESPACE,
                idx = 235,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 236,
                length = 11,
        },
        Token{
                kind = .OP_DOT,
                idx = 247,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 248,
                length = 3,
        },
        Token{
                kind = .WHITESPACE,
                idx = 251,
                length = 1,
        },
        Token{
                kind = .KEYWORD_FOR,
                idx = 252,
                length = 3,
        },
        Token{
                kind = .WHITESPACE,
                idx = 255,
                length = 1,
        },
        Token{
                kind = .KEYWORD_RANDOM,
                idx = 256,
                length = 6,
        },
        Token{
                kind = .NEWLINE,
                idx = 262,
                length = 1,
        },
        Token{
                kind = .KEYWORD_FOR,
                idx = 263,
                length = 3,
        },
        Token{
                kind = .WHITESPACE,
                idx = 266,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 267,
                length = 8,
        },
        Token{
                kind = .WHITESPACE,
                idx = 275,
                length = 1,
        },
        Token{
                kind = .OP_EQUALS,
                idx = 276,
                length = 1,
        },
        Token{
                kind = .WHITESPACE,
                idx = 277,
                length = 1,
        },
        Token{
                kind = .LITERAL_DATE,
                idx = 278,
                length = 10,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 288,
                length = 3,
        },
        Token{
                kind = .WHITESPACE,
                idx = 291,
                length = 1,
        },
        Token{
                kind = .OP_MINUS,
                idx = 292,
                length = 1,
        },
        Token{
                kind = .LITERAL_DATE,
                idx = 293,
                length = 10,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 303,
                length = 8,
        },
        Token{
                kind = .OP_DOT,
                idx = 311,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 312,
                length = 3,
        },
        Token{
                kind = .LITERAL_DATE,
                idx = 315,
                length = 10,
        },
        Token{
                kind = .NEWLINE,
                idx = 325,
                length = 1,
        },
        Token{
                kind = .KEYWORD_GETRECORD,
                idx = 326,
                length = 9,
        },
        Token{
                kind = .WHITESPACE,
                idx = 335,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 336,
                length = 11,
        },
        Token{
                kind = .OP_DOT,
                idx = 347,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 348,
                length = 3,
        },
        Token{
                kind = .LITERAL_DATE,
                idx = 351,
                length = 10,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 361,
                length = 2,
        },
        Token{
                kind = .WHITESPACE,
                idx = 363,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 364,
                length = 11,
        },
        Token{
                kind = .OP_DOT,
                idx = 375,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 376,
                length = 3,
        },
        Token{
                kind = .LITERAL_DATE,
                idx = 379,
                length = 10,
        },
        Token{
                kind = .WHITESPACE,
                idx = 389,
                length = 1,
        },
        Token{
                kind = .OP_PLUS,
                idx = 390,
                length = 1,
        },
        Token{
                kind = .WHITESPACE,
                idx = 391,
                length = 1,
        },
        Token{
                kind = .LITERAL_DATE,
                idx = 392,
                length = 10,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 402,
                length = 1,
        },
        Token{
                kind = .WHITESPACE,
                idx = 403,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 404,
                length = 11,
        },
        Token{
                kind = .OP_DOT,
                idx = 415,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 416,
                length = 3,
        },
        Token{
                kind = .LITERAL_DATE,
                idx = 419,
                length = 10,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 429,
                length = 4,
        },
        Token{
                kind = .NEWLINE,
                idx = 433,
                length = 1,
        },
        Token{
                kind = .KEYWORD_SEEK,
                idx = 434,
                length = 4,
        },
        Token{
                kind = .WHITESPACE,
                idx = 438,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 439,
                length = 11,
        },
        Token{
                kind = .OP_DOT,
                idx = 450,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 451,
                length = 3,
        },
        Token{
                kind = .LITERAL_DATE,
                idx = 454,
                length = 10,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 464,
                length = 4,
        },
        Token{
                kind = .WHITESPACE,
                idx = 468,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 469,
                length = 11,
        },
        Token{
                kind = .OP_DOT,
                idx = 480,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 481,
                length = 3,
        },
        Token{
                kind = .LITERAL_DATE,
                idx = 484,
                length = 10,
        },
        Token{
                kind = .NEWLINE,
                idx = 494,
                length = 1,
        },
        Token{
                kind = .KEYWORD_CLOSEFILE,
                idx = 495,
                length = 9,
        },
        Token{
                kind = .WHITESPACE,
                idx = 504,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 505,
                length = 11,
        },
        Token{
                kind = .OP_DOT,
                idx = 516,
                length = 1,
        },
        Token{
                kind = .IDENTIFIER,
                idx = 517,
                length = 3,
        },
        Token{
                kind = .NEWLINE,
                idx = 520,
                length = 1,
        },
    }
    defer delete(expected)

    testing.expect(t, slice.equal(got[:], expected[:]))
}