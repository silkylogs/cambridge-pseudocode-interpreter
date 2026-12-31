#+feature dynamic-literals
package main

import "core:fmt"
import "core:strconv"
import "core:testing"
import "core:slice"
import "core:log"
import "core:math"

isalpha :: proc(c: u8) -> bool {
    return c >= 'a' && c <= 'z' \
        || c >= 'A' && c <= 'Z'
}

isnum :: proc(c: u8) -> bool {
    return c >= '0' && c <= '9'
}

isalnum :: proc(c: u8) -> bool {
    return isalpha(c) || isnum(c)
}

// ---

TokenKind :: enum {
    nil,
    ADT_BOOLEAN,
    ADT_CHAR,
    ADT_DATE,
    ADT_REAL,
    ADT_STRING,
    COMMENT,
    IDENTIFIER,
    KEYWORD_APPEND,
    KEYWORD_ARRAY,
    KEYWORD_BYREF,
    KEYWORD_BYVALUE,
    KEYWORD_CALL,
    KEYWORD_CASE,
    KEYWORD_CLOSEFILE,
    KEYWORD_CONSTANT,
    KEYWORD_DECLARE,
    KEYWORD_ELSE,
    KEYWORD_ENDCASE,
    KEYWORD_ENDFOR,
    KEYWORD_ENDFUNCTION,
    KEYWORD_ENDIF,
    KEYWORD_ENDPROCEDURE,
    KEYWORD_ENDTYPE,
    KEYWORD_EOF,
    KEYWORD_FOR,
    KEYWORD_FUNCTION,
    KEYWORD_GETRECORD,
    KEYWORD_IF,
    KEYWORD_INPUT,
    KEYWORD_INTEGER,
    KEYWORD_MOD,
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
    KEYWORD_REPEAT,
    KEYWORD_RETURN,
    KEYWORD_RETURNS,
    KEYWORD_RND,
    KEYWORD_SEEK,
    KEYWORD_STEP,
    KEYWORD_THEN,
    KEYWORD_TYPE,
    KEYWORD_UNTIL,
    KEYWORD_WHILE,
    KEYWORD_WRITE,
    KEYWORD_WRITEFILE,
    LITERAL_BOOLEAN_FALSE,
    LITERAL_BOOLEAN_TRUE,
    LITERAL_CHAR,
    LITERAL_DATE,
    LITERAL_INTEGER,
    LITERAL_REAL,
    LITERAL_STRING,
    NEWLINE,
    OP_AND,
    OP_ASSIGN,
    OP_DIV,
    OP_DOT,
    OP_EQUALS,
    OP_GREATER_THAN_OR_EQUALS,
    OP_GREATER_THAN,
    OP_LESS_THAN_OR_EQUALS,
    OP_LESS_THAN,
    OP_MINUS,
    OP_MUL,
    OP_NOT_EQUALS,
    OP_NOT,
    OP_PLUS,
    OP_REAL_DIV,
    PUNC_COLON,
    PUNC_DOUBLE_QUOTE,
    PUNC_LBRACE,
    PUNC_LBRACKET,
    PUNC_LPAREN,
    PUNC_RBRACE,
    PUNC_RBRACKET,
    PUNC_RPAREN,
    PUNC_SINGLE_QUOTE,
    WHITESPACE,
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

    "'" = .PUNC_SINGLE_QUOTE,
    "\"" = .PUNC_DOUBLE_QUOTE,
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
            if isalnum(u8(c)) || c == '_' {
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

match_literal_integer :: proc(str: string) -> (TokenKind, int, bool) {
    if len(str) < 1 { return TokenKind{}, 0, false }

    length := 0

    if isnum(u8(str[0])) {
        for c in str {
            if isnum(u8(c)) {
                length += 1
            } else {
                break
            }
        }
        return .LITERAL_INTEGER, length, true
    }
    else { return TokenKind{}, 0, false }
}

match_literal_real :: proc(str: string) -> (TokenKind, int, bool) {
    if len(str) < 2 { return TokenKind{}, 0, false }

    length := 0
    dot_count := 0

    if isnum(u8(str[0])) || str[0] == '.' {
        for c in str {
            if c == '.' { dot_count += 1 }
            if isnum(u8(c)) || c == '.' {
                length += 1
            } else {
                break
            }
        }

        if dot_count > 0 {
            return .LITERAL_REAL, length, true
        } else {
            return TokenKind{}, 0, false
        }
    }
    else { return TokenKind{}, 0, false }
}

match_literal_string :: proc(str: string) -> (TokenKind, int, bool) {
    if len(str) < 2 { return TokenKind{}, 0, false }

    length := 1

    if str[0] == '"' {
        for c in str[1:] {
            length += 1
            if c == '"' {
                break
            }
        }
        return .LITERAL_STRING, length, true
    }
    else { return TokenKind{}, 0, false }
}

match_comment :: proc(str: string) -> (TokenKind, int, bool) {
    if len(str) < len(`//`) { return TokenKind{}, 0, false }

    length := 2

    if str[0] == '/' && str[1] == '/' {
        for c in str[2:] {
            length += 1
            if c == '\n' {
                break
            }
        }
        return .COMMENT, length, true
    }
    else { return TokenKind{}, 0, false }
}

match_literal_char :: proc(str: string) -> (TokenKind, int, bool) {
    if len(str) < 2 { return TokenKind{}, 0, false }

    length := 0

    if str[0] == '\'' {
        for c in str[1:] {
            length += 1
            if c == '\'' {
                break
            }
        }
        return .LITERAL_CHAR, length+1, true
    }
    else { return TokenKind{}, 0, false }
}

match_literal_boolean :: proc(str: string) -> (TokenKind, int, bool) {
    if len(str) < math.min(len("TRUE"), len("FALSE")) {
        return TokenKind{}, 0, false
    }

    if str[0] == 'T' \
    && str[1] == 'R' \
    && str[2] == 'U' \
    && str[3] == 'E' {
        return .LITERAL_BOOLEAN_TRUE, len("TRUE"), true
    }
    else if str[0] == 'F' \
    && str[1] == 'A' \
    && str[2] == 'L' \
    && str[3] == 'S' \
    && str[4] == 'E' {
        return .LITERAL_BOOLEAN_FALSE, len("FALSE"), true
    }
    else {
        return TokenKind{}, 0, false
    }
}

// i'm going to allow d.../m.../y... for now
match_literal_date :: proc(str: string) -> (TokenKind, int, bool) {
    if len(str) < len(`d/m/y`) { return TokenKind{}, 0, false }

    str_slice := str[:]
    length := 0

    // parse d...
    str_slice = str[length:]
    if len(str_slice) < 1 { return TokenKind{}, 0, false }
    for c in str_slice {
        if isnum(u8(c)) {
            length += 1
        } else {
            break
        }
    }

    // parse /
    str_slice = str[length:]
    if len(str_slice) < 1 { return TokenKind{}, 0, false }
    if str_slice[0] == '/' {
        length += 1
    } else {
        return TokenKind {}, 0, false
    }

    // parse m...
    str_slice = str[length:]
    if len(str_slice) < 1 { return TokenKind{}, 0, false }
    for c in str_slice {
        if isnum(u8(c)) {
            length += 1
        } else {
            break
        }
    }

    // parse /
    str_slice = str[length:]
    if len(str_slice) < 1 { return TokenKind{}, 0, false }
    if str_slice[0] == '/' {
        length += 1
    } else {
        return TokenKind {}, 0, false
    }

    // parse y...
    str_slice = str[length:]
    if len(str_slice) < 1 { return TokenKind{}, 0, false }
    for c in str_slice {
        if isnum(u8(c)) {
            length += 1
        } else {
            break
        }
    }

    return .LITERAL_DATE, length, true
}

tokenise_single :: proc(str: string) -> (TokenKind, int, bool) {
    // Note: the order of the match statements are subject to maximal munch

    kind, length, found := TokenKind{}, int(0), false

    kind, length, found = match_comment(str)
    if found {
        return kind, length, found
    }

    kind, length, found = match_literal_boolean(str)
    if found {
        return kind, length, found
    }

    kind, length, found = match_literal_date(str)
        if found {
        return kind, length, found
    }

    kind, length, found = match_literal_real(str)
        if found {
        return kind, length, found
    }

    kind, length, found = match_literal_integer(str)
        if found {
        return kind, length, found
    }

    kind, length, found = match_literal_string(str)
        if found {
        return kind, length, found
    }

    kind, length, found = match_literal_char(str)
        if found {
        return kind, length, found
    }

    kind, length, found = match_words(str)
        if found {
        return kind, length, found
    }

    kind, length, found = match_identifier(str)
        if found {
        return kind, length, found
    }

    return TokenKind{}, int(0), false
}

tokenise :: proc(str: string, toks: ^[dynamic]Token) {
    current_idx := 0

    token, found := Token {}, true
    for found {
        remainder_of_string := str[current_idx:]
        kind, length, found := tokenise_single(remainder_of_string)
        if found {
            current_idx += token.length
            token := Token {
                kind = kind,
                length = length,
                idx = current_idx,
            }
            append(toks, token)
        }
    }

    // Remove unnessecary tokens
    remaining := slice.filter_inplace(toks^[:], proc(t: Token) -> bool {
        return t.kind != .COMMENT && t.kind != .WHITESPACE
    })
    resize(toks, len(remaining))
}
