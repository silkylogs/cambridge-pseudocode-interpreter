#+feature dynamic-literals
package main

import "core:fmt"
import "core:strconv"
import "core:testing"
import "core:slice"
import "core:sort"
import "base:runtime"
import "core:strings"

// The program is a collection of data and code
Program :: struct {
	// A simple map is just fine when every variable is global
	// Alternatively, this could be hacked around when the string has some sort of namespace character that differentiates variables with the same name in different scopes. I prefer a more type safe approach but again, this *will* do when i'm doing something as simple as "foo = 1 + 1"
	data: map[string]Value,

	code: [dynamic]Statement,
}

// ---

// Throwaway
execute_statement :: proc(stmt: Statement) {
	prog := Program {}


	for k, v in prog.data { fmt.printfln("Variables: %#v => %q", k, v) }
	//fmt.println(prog)

	s := stmt
	{
		#partial switch s.kind {
			case .Expression:
				for instr in s.as_expression.instructions {
					#partial switch instr.kind {
						case .Assignment:
							dst := instr.as_assignment.dst
							src := instr.as_assignment.src

							if !(dst.name in prog.data) {
								prog.data[dst.name] = dst
							} 
							switch prog.data[dst.name].type {
								case .Integer:
									// !!! DESTINATION AND SOURCE SHOULD BOTH BE TYPECHECKED !!!
									x := &prog.data[dst.name]
									x.as_integer = src.as_integer
							}
						case: 
							panic("")
					}
				}
			case: 
				panic("")
		}

	
		//for k, v in prog.data { fmt.printfln("Variables: {%#v => %#v}", k, v) }
		//fmt.println(prog)
		fmt.printfln("%#v", prog)

	}
}