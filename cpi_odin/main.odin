package main

import "core:fmt"
import "core:strconv"

Lexeme_Type :: enum {
	Integer,
	Real,
	Division,
}

Lexeme :: struct #all_or_none {
	type: Lexeme_Type,
	as_string: string,
	index: int,
	len: int,
}

// -- Lexer runtime --

Lexer_Runtime_State :: struct #all_or_none {
	str: string,
	pos: int,
}

peek :: proc(rs: Lexer_Runtime_State) -> rune {
	return rune(rs.str[rs.pos])
}

pop :: proc(rs: ^Lexer_Runtime_State) -> rune {
	if rs.pos < len(rs.str) - 1 {
		rs.pos += 1
		return rune(rs.str[rs.pos])
	} else {
		panic("")
	}
}

// -- Lexer runtime --

lex :: proc(str: string) -> [dynamic]Lexeme {
	is_digit :: proc(c: rune) -> bool {
		return c >= '0' && c <= '9'
	}

	lexemes := make([dynamic]Lexeme)

	// Empty string check
	if len(str) == 0 { return lexemes }

	// Append a null terminator
	cs := make([]u8, len(str) + 1)
	copy(cs, str)
	cs[len(str)] = '\x00'
	s := string(cs)

	state := Lexer_Runtime_State {
		str = s,
		pos = 0,
	}

	for {
		c := peek(state)

		if is_digit(c) {
			this_pos := state.pos
			pop(&state)

			this_c := peek(state)
			for is_digit(this_c) {
				this_c = pop(&state)
			}

			digits := s[this_pos: state.pos]
			
			length := state.pos - this_pos

			append(&lexemes, Lexeme {
				type = .Integer,
				index = this_pos,
				len = length,
				as_string = digits,
			})
		} else if c == '\x00' {
			break
		} else {
			panic("Unrecognized character")
		}
	}

	return lexemes
}

main :: proc() {
	fmt.printf("%#v\n", lex("0123"))
}