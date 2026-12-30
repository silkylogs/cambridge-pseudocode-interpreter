#+feature dynamic-literals
package main

import "core:fmt"
import "core:strconv"
import "core:testing"
import "core:slice"

@test
test :: proc(t: ^testing.T) {
    program0 :=
`// This procedure swaps
// values of X and Y
PROCEDURE SWAP(BYREF X : INTEGER, Y INTEGER)
Temp ← X // temporarily store X
X ← Y
Y ← Temp
ENDPROCEDURE`

    
}

main :: proc() {
    str := 
`DECLARE Pupil : Student
DECLARE NewPupil : Student
DECLARE Position : INTEGER
NewPupil.Surname <- "Johnson"
NewPupil.Firstname <- "Leroy"
NewPupil.DateOfBirth <- 02/01/2005
NewPupil.YearGroup <- 6
NewPupil.FormGroup <- ꞌAꞌ
OPENFILE StudentFile.Dat FOR RANDOM
FOR Position = 20 TO 10 STEP -1
SEEK StudentFile.Dat, Position
GETRECORD StudentFile.Dat, Pupil
SEEK StudentFile.Dat, Position + 1
PUTRECORD StudentFile.Dat, Pupil
ENDFOR
SEEK StudentFile.Dat, 10
PUTRECORD StudentFile.Dat, NewPupil
CLOSEFILE StudentFile.dat
`

    tokens := make([dynamic]Token)
    defer delete(tokens)
    
    tokenise(str, &tokens)

    //fmt.printfln("%#v", tokens)
    /*
    for token in tokens {
        s := str[token.idx:token.idx + token.length]
        fmt.printfln("%v: \"%v\"", token, s)
    }
    */
}
