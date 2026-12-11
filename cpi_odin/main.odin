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

	state := Lrt_State {
		str = s,
		pos = 0,
	}

	for {
		c := lrt_peek(state)

		if is_digit(c) {
			this_pos := lrt_pos(state)
			lrt_pop(&state)

			this_c := lrt_peek(state)
			for is_digit(this_c) {
				this_c = lrt_pop(&state)
			}

			digits := s[this_pos: lrt_pos(state)]
			
			length := lrt_pos(state) - this_pos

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