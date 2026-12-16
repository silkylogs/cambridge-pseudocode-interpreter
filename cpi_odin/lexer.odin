#+feature dynamic-literals
package main

// TODO: Environment abstraction -> Better error handling

import "core:fmt"
import "core:strconv"
import "core:testing"
import "core:slice"
import "core:log"

// Should differentiate identifiers from literals
Lexeme_Type :: enum {
	Integer,
	Real,
	Assignment,
	Identifier,
	Declare,
	Colon,
}

Lexeme :: struct #all_or_none {
	type: Lexeme_Type,
	as_string: string,
	index: int,
	len: int,
}

lex :: proc(str: string) -> [dynamic]Lexeme {
	is_digit :: proc(c: rune) -> bool {
		return c >= '0' && c <= '9'
	}

	match_string :: proc(str: string, cmp: string) -> bool {
		if len(str) < len(cmp) { return false }
		
		for c, i in cmp {
			s := rune(str[i])
			if s != c { 
				return false 
			}
		}

		return true
	}

	lexemes := make([dynamic]Lexeme)

	// Empty string check
	if len(str) == 0 { return lexemes }

	state := lrt_make(str)
	defer lrt_delete(&state)

	for {
		c := lrt_peek(state)

		if is_digit(c) // Parse number
		{ 
			this_pos := lrt_pos(state)
			lrt_pop(&state)

			this_c := lrt_peek(state)
			for is_digit(this_c) {
				this_c = lrt_pop(&state)
			}

			digits := state.str[this_pos: lrt_pos(state)]
			
			length := lrt_pos(state) - this_pos

			append(&lexemes, Lexeme {
				type = .Integer,
				index = this_pos,
				len = length,
				as_string = digits,
			})
		}
		else if match_string(lrt_string(state), `//`) // Comment
		{
			// Skip comments
			this_c := lrt_peek(state)
			for this_c != '\n' && this_c != '\x00' {
				this_c = lrt_pop(&state)
			}
		}
		else if match_string(lrt_string(state), `<-`) // Assignment
		{
			this_pos := lrt_pos(state)
			length := len(`<-`)

			for _ in 0..<length {
				lrt_pop(&state)
			}

			append(&lexemes, Lexeme {
				type = .Assignment,
				index = this_pos,
				len = length,
				as_string = `<-`,
			})
		}
		else if match_string(lrt_string(state), `DECLARE`) // Declaration
		{
			this_pos := lrt_pos(state)
			length := len(`DECLARE`)

			for _ in 0..<length {
				lrt_pop(&state)
			}

			append(&lexemes, Lexeme {
				type = .Declare,
				index = this_pos,
				len = length,
				as_string = `DECLARE`,
			})
		}
		else if match_string(lrt_string(state), `:`)
		{
			this_pos := lrt_pos(state)
			length := len(`:`)

			for _ in 0..<length {
				lrt_pop(&state)
			}

			append(&lexemes, Lexeme {
				type = .Colon,
				index = this_pos,
				len = length,
				as_string = `:`,
			})
		}

		// Note: underscores are lexed even if the language forbids them in identifiers
		// the lexing is done for printing better error messages
		else if c >= 'A' && c <= 'Z' || c >= 'a' && c <= 'z' || c == '_' // Identifier
		{
			this_pos := lrt_pos(state)
			this_c := lrt_pop(&state)
			for (
				this_c >= 'A' && this_c <= 'Z' || 
				this_c >= 'a' && this_c <= 'z' ||
				this_c >= '0' && this_c <= '9' ||
				this_c == '_'
			) {
				this_c = lrt_pop(&state)
			}

			pos_end := lrt_pos(state)
			length := pos_end - this_pos
			identifer_string := str[this_pos:pos_end]

			append(&lexemes, Lexeme {
				type = .Identifier,
				index = this_pos,
				len = length,
				as_string = identifer_string,
			})
		}
		else if c == '\x00' // End of file
		{ 
			break
		}
		else if c == ' ' || c == '\t'
		{
			// Skip whitespace
			this_c := lrt_peek(state)
			for this_c == ' ' || this_c == '\t' {
				this_c = lrt_pop(&state)
			}
		}
		else if c == '\n'
		{
			// Skip newlines
			this_c := lrt_peek(state)
			for this_c == '\n' {
				this_c = lrt_pop(&state)
			}
		}
		else 
		{
			panic(fmt.aprintf(`Unrecognized character '%v'`, c))
		}
	}

	return lexemes
}


@(test)
test_lex_empty :: proc(t: ^testing.T) {
	expected := make([dynamic]Lexeme)
	defer delete(expected)

	got := lex("")
	defer delete(got)

	testing.expect(t, slice.equal(expected[:], got[:]))
}

@(test)
test_lex_integer :: proc(t: ^testing.T) {
	expected := [dynamic]Lexeme  {
		Lexeme {
				type = .Integer,
				as_string = "0123",
				index = 0,
				len = 4,
		},
	}
	defer delete(expected)

	got := lex("0123")
	defer delete(got)

	testing.expect(t, slice.equal(expected[:], got[:]))
}

@(test)
test_lex_comment :: proc(t: ^testing.T) {
	expected := [dynamic]Lexeme  {
		Lexeme{
				type = .Integer,
				as_string = "0",
				index = 0,
				len = 1,
		},
	}
	defer delete(expected)

	got := lex("0// Informative comment")
	defer delete(got)

	testing.expect(t, slice.equal(expected[:], got[:]))
}

@(test)
test_lex_space_comment :: proc(t: ^testing.T) {
	expected := [dynamic]Lexeme  {
		Lexeme{
				type = .Integer,
				as_string = "0",
				index = 0,
				len = 1,
		},
	}
	defer delete(expected)

	got := lex("0 // Nicely formatted comment")
	defer delete(got)

	testing.expect(t, slice.equal(expected[:], got[:]))
}

@(test)
test_lex_spaced :: proc(t: ^testing.T) {
	expected := [dynamic]Lexeme  {
		 Lexeme{
			type = .Integer,
			as_string = "0",
			index = 0,
			len = 1,
		},
		Lexeme{
			type = .Integer,
			as_string = "1",
			index = 2,
			len = 1,
		},
		Lexeme{
			type = .Integer,
			as_string = "2",
			index = 4,
			len = 1,
		},
		Lexeme{
			type = .Integer,
			as_string = "3",
			index = 6,
			len = 1,
		},
	}
	defer delete(expected)

	got := lex("0 1 2 3")
	defer delete(got)

	testing.expect(t, slice.equal(expected[:], got[:]))
}

@(test)
test_lex_newline :: proc(t: ^testing.T) {
	expected := [dynamic]Lexeme  {
		 Lexeme{
			type = .Integer,
			as_string = "0",
			index = 0,
			len = 1,
		},
		Lexeme{
			type = .Integer,
			as_string = "1",
			index = 2,
			len = 1,
		},
		Lexeme{
			type = .Integer,
			as_string = "2",
			index = 4,
			len = 1,
		},
		Lexeme{
			type = .Integer,
			as_string = "3",
			index = 6,
			len = 1,
		},
	}
	defer delete(expected)

	got := lex("0 1\n2 3")
	defer delete(got)

	testing.expect(t, slice.equal(expected[:], got[:]))
}

@(test)
test_lex_double_newline :: proc(t: ^testing.T) {
	expected := [dynamic]Lexeme  {
		 Lexeme{
			type = .Integer,
			as_string = "0",
			index = 0,
			len = 1,
		},
		Lexeme{
			type = .Integer,
			as_string = "1",
			index = 2,
			len = 1,
		},
		Lexeme{
			type = .Integer,
			as_string = "2",
			index = 5,
			len = 1,
		},
		Lexeme{
			type = .Integer,
			as_string = "3",
			index = 7,
			len = 1,
		},
	}
	defer delete(expected)

	got := lex("0 1\n\n2 3")
	defer delete(got)

	testing.expect(t, slice.equal(expected[:], got[:]))
}

@(test)
test_lex_assignment :: proc(t: ^testing.T) {
	expected := [dynamic]Lexeme  {
		Lexeme{
			type = .Assignment,
			as_string = "<-",
			index = 0,
			len = 2,
		},
		Lexeme{
			type = .Assignment,
			as_string = "<-",
			index = 2,
			len = 2,
		},
		Lexeme{
			type = .Assignment,
			as_string = "<-",
			index = 5,
			len = 2,
		},
	}
	defer delete(expected)

	got := lex("<-<- <-")
	defer delete(got)

	testing.expect(t, slice.equal(expected[:], got[:]))
}

@(test)
test_lex_identifier :: proc(t: ^testing.T) {
	expected := [dynamic]Lexeme  {
        Lexeme{
                type = .Integer,
                as_string = "9",
                index = 0,
                len = 1,
        },
        Lexeme{
                type = .Identifier,
                as_string = "Foo",
                index = 1,
                len = 3,
        },
        Lexeme{
                type = .Identifier,
                as_string = "Bar",
                index = 5,
                len = 3,
        },
        Lexeme{
                type = .Identifier,
                as_string = "foo",
                index = 9,
                len = 3,
        },
        Lexeme{
                type = .Identifier,
                as_string = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789",
                index = 13,
                len = 62,
        },
	}
	defer delete(expected)

	got := lex("9Foo Bar foo abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789")
	defer delete(got)

	testing.expect(t, slice.equal(expected[:], got[:]))
}