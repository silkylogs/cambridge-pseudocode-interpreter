#+feature dynamic-literals
package main

import "core:fmt"
import "core:strconv"
import "core:testing"
import "core:slice"

main :: proc() {
	lexemes := lex("1 <- 2")
	defer delete(lexemes)

	instrs := parse_expression(lexemes[:])
	defer delete(instrs)

	fmt.printfln("Lexemes: %v", lexemes)
	fmt.printfln("Instructions: %#v", instrs)
	// fmt.printfln("Params: %#v", instrs[0].params.as_assignment)
	// fmt.printfln("Dst: %#v", instrs[0].params.as_assignment.dst.value)
	// fmt.printfln("Src: %#v", instrs[0].params.as_assignment.src.value)
}
