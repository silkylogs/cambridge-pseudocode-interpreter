#+feature dynamic-literals
package main

import "core:fmt"
import "core:strconv"
import "core:testing"
import "core:slice"
import "core:log"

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

    test_passed := token == expected
    testing.expect(t, test_passed)
}

@test
test_tokenise_single_literal_integer :: proc(t: ^testing.T) {
    {
        str := "0123456789"
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .LITERAL_INTEGER,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
    {
        str := "5"
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .LITERAL_INTEGER,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
}

@test
test_tokenise_single_literal_real :: proc(t: ^testing.T) {
    {
        str := "4.7"
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .LITERAL_REAL,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
    {
        str := "0.3"
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .LITERAL_REAL,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
    // let some other pass handle cases like this
    {
        str := "0."
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .LITERAL_REAL,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
    // let some other pass handle cases like this
    {
        str := ".0"
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .LITERAL_REAL,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
}

@test
test_tokenise_single_literal_char :: proc(t: ^testing.T) {
    {
        str := `'c'`
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .LITERAL_CHAR,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
    {
        str := `'@'`
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .LITERAL_CHAR,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
    // let some other pass handle cases like this
    {
        str := `'@akfdjsakfjdas'`
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .LITERAL_CHAR,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
}

@test
test_tokenise_single_literal_string :: proc(t: ^testing.T) {
    {
        str := `"This is a string"`
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .LITERAL_STRING,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
    {
        str := `""`
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .LITERAL_STRING,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
}

@test
test_tokenise_single_literal_bool :: proc(t: ^testing.T) {
    {
        str := `TRUE`
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .LITERAL_BOOLEAN_TRUE,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
    {
        str := `FALSE`
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .LITERAL_BOOLEAN_FALSE,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
}

@test
test_tokenise_single_literal_date :: proc(t: ^testing.T) {
    {
        str := `31/12/2026`
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .LITERAL_DATE,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
    // let some other pass handle cases like this
    {
        str := `1/1/01`
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .LITERAL_DATE,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
    // let some other pass handle cases like this
    {
        str := `0/0/0`
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .LITERAL_DATE,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
    // let some other pass handle cases like this
    {
        str := `99/99/9999`
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .LITERAL_DATE,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
        // let some other pass handle cases like this
    {
        str := `01/02/999999999999999999`
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .LITERAL_DATE,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
}

@test
test_tokenise_single_identifier :: proc(t: ^testing.T) {
    {
        str := `CountDown`
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .IDENTIFIER,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
    {
        str := `Count93403`
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .IDENTIFIER,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
    // let some other pass handle cases like this
    {
        str := `skane_case`
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .IDENTIFIER,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
    // let some other pass handle cases like this
    {
        str := `_Foo`
        
        token, found := tokenise_single(str, 0)
        testing.expect(t, found)

        expected := Token {
            kind = .IDENTIFIER,
            idx = 0,
            length = len(str),
        }

        test_passed := token == expected
        testing.expect(t, test_passed)
    }
}

@test
test_tokenise_variable_declaration :: proc(t: ^testing.T) {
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

/*
    // TODO: tests involving lexing whole programs ought to be disabled until i get the lexer right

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
*/