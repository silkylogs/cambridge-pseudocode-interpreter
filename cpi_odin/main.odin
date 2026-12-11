#+feature dynamic-literals
package main

import "core:fmt"
import "core:strconv"
import "core:testing"
import "core:slice"

main :: proc() {
}

@(test)
test_empty :: proc(t: ^testing.T) {
	expected := make([dynamic]Lexeme)
	defer delete(expected)

	got := lex("")
	defer delete(got)

	testing.expect(t, slice.equal(expected[:], got[:]))
}

@(test)
test_integer :: proc(t: ^testing.T) {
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
test_comment :: proc(t: ^testing.T) {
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
test_space_comment :: proc(t: ^testing.T) {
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
test_spaced :: proc(t: ^testing.T) {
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
test_newline :: proc(t: ^testing.T) {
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