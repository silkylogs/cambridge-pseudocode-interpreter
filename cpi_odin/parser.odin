#+feature dynamic-literals
package main

import "core:fmt"
import "core:strconv"
import "core:testing"
import "core:slice"
import "core:sort"
import "base:runtime"
import "core:strings"
import "core:log"

// --

Value_Type :: enum {
	Integer,
}

Value :: struct {
	// Subject to the scope sensitive namespacing problem. Refer to the suspiciously long comment for details.
	name: string,
	type: Value_Type,
	using value: struct #raw_union {
		as_integer: int `raw_union_tag:"type=.Integer,"`,
	}
}

// -- Expression --

Expression_Instruction_Kind :: enum {
	Assignment,
}

Expression_Instr_Params_Assignment :: struct {
	dst: Value,
	src: Value,
}

Expression_Instruction :: struct {
	kind: Expression_Instruction_Kind,
	using params: struct #raw_union {
		as_assignment: Expression_Instr_Params_Assignment `raw_union_tag:"kind=.Assignment,"`,
	}
}

Stmt_Params_Expression :: struct {
	instructions: [dynamic]Expression_Instruction
}

delete_stmt_params_expression :: proc(e: Stmt_Params_Expression) {
	delete(e.instructions)
}

parse_expression :: proc(ls: []Lexeme) -> Stmt_Params_Expression {
	get_leftmost_highestpred_operator_location :: proc(lexemes: [dynamic]Lexeme) -> (int, bool) {
		lexeme_is_operator :: proc(l: Lexeme) -> bool {
			return l.type == .Assignment
		}

		Predecence :: struct #all_or_none {
			inherent: int,
			// paren: int,
		}

		get_predecence_of_lexeme :: proc(l: Lexeme) -> Predecence {
			inherent_predecence_map := map[Lexeme_Type]int {
				.Assignment = 1,
			}
			defer delete(inherent_predecence_map)
			
			return Predecence {
				inherent = inherent_predecence_map[l.type],
			}
		}

		precedence_lt :: proc (a, b: Predecence) -> bool {
			if a.inherent < b.inherent {
				return true
			} else {
				return false
			}
		}


		highest_pred := Predecence {
			inherent = 0,
		}
		operator_found := false
		location := 0

		for l, i in lexemes {
			if lexeme_is_operator(l) {
				operator_found = true
				pred := get_predecence_of_lexeme(l)

				if precedence_lt(highest_pred, pred) {
					highest_pred = pred
					location = i
				} else {
					break
				}
			}
		}

		if operator_found {
			return location, true
		} else {
			// Crash early in case of misuse! Or at least attempt to
			poisoned_idx := len(lexemes) + 0xFFFF
			return poisoned_idx, false
		} 
	}

	Optional_Arg_Location :: struct {
		loc: int,
		found: bool,
	}

	get_locations_of_args_from_operator :: proc(lexemes: [dynamic]Lexeme, location_of_op: int) -> [dynamic]Optional_Arg_Location {
		type := lexemes[location_of_op].type
		#partial switch type{
			case .Assignment: 
				lhs := location_of_op - 1
				if lhs < 0 {
					panic("Assignment parser: Expected destination, found out of bounds")
				}

				rhs := location_of_op + 1
				if lhs >= len(lexemes) {
					panic("Assignment parser: Expected source, found out of bounds")
				}

				return [dynamic]Optional_Arg_Location {
					Optional_Arg_Location { loc = lhs, found = true },
					Optional_Arg_Location { loc = rhs, found = true },
				}
			case:
				panic("")
				//return [dynamic]int {}, false
		}
	}

	dereference :: proc(lexemes: [dynamic]Lexeme, location_of_op: int, locations_of_args: [dynamic]int) -> (Lexeme, [dynamic]Lexeme) {
		op := lexemes[location_of_op]

		args := make([dynamic]Lexeme)
		for loc in locations_of_args {
			append(&args, lexemes[loc])
		}

		return op, args
	}

	// TODO: could this fail? find out
	make_instruction :: proc(op: Lexeme, args: [dynamic]Lexeme) -> (Expression_Instruction) {
		lexeme_to_value :: proc(l: Lexeme) -> Value {
			#partial switch l.type {
				case .Integer:
					value, ok := strconv.parse_int(l.as_string)
					if !ok { panic("") }

					return Value {
						name = l.as_string,
						type = .Integer,
						as_integer = value
					}
				case .Identifier:
					if strings.contains(l.as_string, "_") {
						panic("Identifier may not contain an underscore")
					}

					return Value {
						name = l.as_string,
						type = nil,
					}
				case: panic("")
			}
		}

		#partial switch op.type {
			case .Assignment:
				return Expression_Instruction {
					kind = .Assignment,
					as_assignment = Expression_Instr_Params_Assignment {
						dst = lexeme_to_value(args[0]),
						src = lexeme_to_value(args[1]),
					}
				}
			case: panic("")
		}
	}

	FOLD_MARKER_NAME :: "<fold marker>"
	make_fold_marker :: proc(instr: Expression_Instruction) -> (Lexeme, bool) {
		switch instr.kind {
			case .Assignment:
				return Lexeme {
					type = nil,
					as_string = FOLD_MARKER_NAME,

					// These params are irrelevant why did i even bother to
					index = 0,
					len = 0,
				}, true
			case: panic("")
		}
	}

	delete_loc_of_op_and_args_from_lexemes :: proc(lexemes: ^[dynamic]Lexeme, loc_op: int, loc_args: [dynamic]int) -> int {
		left_shift :: proc(lexemes: ^[dynamic]Lexeme, idx: int) {
			if idx == len(lexemes) - 1 {
				return
			}

			for i in idx..<len(lexemes) - 1 {
				lexemes[i] = lexemes[i+1]
			}
		}

		// Gather all args; makes for cleaner iteration
		all_locs := make([dynamic]int)
		defer delete(all_locs)
		append(&all_locs, loc_op)
		for l in loc_args {
			append(&all_locs, l)
		}

		// For cleanly deleting all the elements by shifting them
		sort.bubble_sort(all_locs[:])
		insert_after_idx := all_locs[0]

		// Deletion by shifting, correction of indices along the way
		for i in 0..<len(all_locs) {
			left_shift(lexemes, all_locs[i])

			for j in 0..<len(all_locs) {
				all_locs[j] -= 1
			}
		}
		
		// Banish the stragglers from memory
		for _ in 0..<len(all_locs) {
			pop(lexemes)
		}

		return insert_after_idx
	}

	operands_other_than_fold_result_present :: proc(lexemes: [dynamic]Lexeme) -> bool {
		count := 0
		for l in lexemes {
			if l.as_string != FOLD_MARKER_NAME { count += 1 }
		}
		return count != 0
	}

	// ----

	lexemes := make([dynamic]Lexeme)
	defer delete(lexemes)
	append(&lexemes, ..ls)
	instructions := make([dynamic]Expression_Instruction)

	for {
		location_of_op, found := get_leftmost_highestpred_operator_location(lexemes)
		if !found {
			if operands_other_than_fold_result_present(lexemes) {
				panic("After folding the entirety of the expression, extraneous operands have been found.")
			} else {
				return Stmt_Params_Expression {
					instructions = instructions
				}
			}
		}

		potential_locations_of_args := get_locations_of_args_from_operator(lexemes, location_of_op)
		defer delete(potential_locations_of_args)
		locations_of_args := make([dynamic]int)
		defer delete(locations_of_args)
		{
			for ploc, i in potential_locations_of_args {
				if !ploc.found {
					panic(fmt.aprintf("Did not find argument %v of operator %v", i, lexemes[location_of_op]))
				}
				append(&locations_of_args, ploc.loc)
			}
		}

		op, args := dereference(lexemes, location_of_op, locations_of_args)
		defer delete(args)

		// type_check_args := type_check(op, args)
		// {
		//		// TODO: Error checking
		// }

		instruction := make_instruction(op, args)
		{
			// TODO: if error making instruction, emit error message
		}

		append(&instructions, instruction)

		// -- fold expression --

		fold_marker, result := make_fold_marker(instruction)
		{
			// TODO: if error emit msg
			if !result { panic("") }
		}

		loc_deleted := delete_loc_of_op_and_args_from_lexemes(&lexemes, location_of_op, locations_of_args)

		// append_lexeme_at_location
		injection_idx := loc_deleted
		inject_at(&lexemes, injection_idx, fold_marker)
	}
}

@(test)
test_parser_assignment :: proc(t: ^testing.T) {
	expected := Stmt_Params_Expression {
		instructions = [dynamic]Expression_Instruction {
			Expression_Instruction {
				kind = .Assignment,
				as_assignment = Expression_Instr_Params_Assignment {
					dst = Value {
						name = "Foo",
						type = .Integer,
					},
					src = Value {
						name = "2",
						type = .Integer,
						as_integer = 2,
					},
				},
			},
		},
	}
	defer delete_stmt_params_expression(expected)

	lexemes := lex("Foo <- 2")
	defer delete(lexemes)
	got := parse_expression(lexemes[:])
	defer delete_stmt_params_expression(got)

	expected_string := fmt.aprint(expected)
	defer delete(expected_string)
	got_string := fmt.aprint(expected)
	defer delete(got_string)
	testing.expect(t, expected_string == got_string)
}

// -- Variable declaration --

Stmt_Params_Variable_Declaration :: struct {
	identifier: Lexeme,
	type: Lexeme,
}

parse_variable_declaration :: proc(ls: []Lexeme) -> Stmt_Params_Variable_Declaration {
	if ls[0].type == .Declare {
		if ls[2].type == .Colon {
			return Stmt_Params_Variable_Declaration {
				identifier = ls[1],
				type = ls[3],
			}
		}
	}

	panic("")
	//return Stmt_Params_Variable_Declaration {}
}

@(test)
test_parser_variable_declaration :: proc(t: ^testing.T) {
	expected := Stmt_Params_Variable_Declaration {
		identifier = Lexeme {
			type = .Identifier,
			as_string = "Counter",
			index = 8,
			len = 7,
		},
		type = Lexeme {
			type = .Identifier,
			as_string = "INTEGER",
			index = 18,
			len = 7,
		},
	}

	lexemes := lex("DECLARE Counter : INTEGER")
	defer delete(lexemes)
	got := parse_variable_declaration(lexemes[:])

	testing.expect(t, expected == got)
}


// ---

Statement_Kind :: enum {
	// It'd be inaccurate to consider a function call with side effects an assignment
	// This sort of acts as a miscellaneous category
	Expression,
	Variable_Declaration
}

Statement :: struct {
	kind: Statement_Kind,
	using _: struct #raw_union {
		as_expression: Stmt_Params_Expression `raw_union_tag:"kind=.Expression,"`,
	}
}

delete_statement :: proc(stmt: Statement) {
}






// ---
