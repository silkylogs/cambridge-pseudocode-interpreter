#+feature dynamic-literals
package main

import "core:fmt"
import "core:strconv"
import "core:testing"
import "core:slice"

main :: proc() {
	lexemes := lex("Foo <- 2")
	defer delete(lexemes)

	expr := parse_expression(lexemes[:])
	defer delete_statement(expr)
}
