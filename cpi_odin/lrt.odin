// Lexer runtime

package main

Lrt_State :: struct #all_or_none {
	str: string,
	pos: int,
}

lrt_make :: proc(str: string) -> Lrt_State {
	// Append a null terminator
	cs := make([]u8, len(str) + 1)
	copy(cs, str)
	cs[len(str)] = '\x00'
	s := string(cs)

	return Lrt_State { str = s, pos = 0, }
}

lrt_delete :: proc(rs: ^Lrt_State) {
	delete(rs.str)
}

lrt_peek :: proc(rs: Lrt_State) -> rune {
	return rune(rs.str[rs.pos])
}

lrt_pop :: proc(rs: ^Lrt_State) -> rune {
	if rs.pos < len(rs.str) - 1 {
		rs.pos += 1
		return rune(rs.str[rs.pos])
	} else {
		panic("")
	}
}

lrt_string :: proc(rs: Lrt_State) -> string {
	return rs.str[rs.pos:]
}

lrt_pos :: proc(rs: Lrt_State) -> int {
	return rs.pos
}
