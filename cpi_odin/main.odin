#+feature dynamic-literals
package main

import "core:fmt"
import "core:strconv"
import "core:testing"
import "core:slice"

main :: proc() {
	lexemes := lex("1 <- 2")
	defer delete(lexemes)

	instrs := parse_expression(lexemes)
	defer delete(instrs)

	fmt.printfln("%#v", lexemes)
	fmt.printfln("%#v", instrs)
}
