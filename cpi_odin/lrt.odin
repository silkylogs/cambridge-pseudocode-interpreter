package main

// Lexer runtime

Lrt_State :: struct #all_or_none {
	str: string,
	pos: int,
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

lrt_pos :: proc(rs: Lrt_State) -> int {
	return rs.pos
}
