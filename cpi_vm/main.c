#include <string.h>
#include <stdio.h>
#include <stdbool.h>
#include <stdint.h>

// ----

typedef double Number;
Number number_add(Number n0, Number n1) {
	return n1 + n0;
}
Number number_sub_swapped(Number n0, Number n1) {
	return n0 - n1;
}
Number number_mul(Number n0, Number n1) {
	return n1 * n0;
}
Number number_div(Number n0, Number n1) {
	return n1 / n0;
}

// ----

typedef enum ProgramStatus ProgramStatus;
enum ProgramStatus {
	STATUS_OK,
	STATUS_UNKNOWN_OPCODE,
	STATUS_IP_OVERFLOW,
	STATUS_SP_OVERFLOW,
	STATUS_SP_UNDERFLOW,
};

typedef struct Vm Vm;
struct Vm {
	uint64_t *instr_units;
	int64_t instr_ptr, instr_cnt;
	Number *stack;
	int64_t stack_top, stack_len;
};

const uint64_t INSTR_HALT = 0x00;
const uint64_t INSTR_PUSH_LITERAL = 0x01;
const uint64_t INSTR_ADD = 0x02;
const uint64_t INSTR_SUB_SWAPPED = 0x03;
const uint64_t INSTR_MUL = 0x04;
const uint64_t INSTR_DIV = 0x05;

void vm_consume_instr_unit(
	Vm *vm, uint64_t *out, ProgramStatus *status
) {
	if (vm->instr_ptr < vm->instr_cnt) {
		*out = vm->instr_units[vm->instr_ptr];
		vm->instr_ptr += 1;
	} else {
		*status = STATUS_IP_OVERFLOW;
	}
}

void vm_push(
	Vm *vm, Number what, ProgramStatus *status
) {
	if (vm->stack_top < vm->stack_len) {
		vm->stack_top += 1;
		vm->stack[vm->stack_top] = what;
	} else {
		*status = STATUS_SP_OVERFLOW;
	}
}

void vm_pop(
	Vm *vm, Number *out, ProgramStatus *status
) {
	if (vm->stack_top >= 0) {
		*out = vm->stack[vm->stack_top];
		vm->stack_top -= 1;
	} else {
		*status = STATUS_SP_UNDERFLOW;
	}
}

// ----

int main(void) {
	ProgramStatus status = STATUS_OK;

	// chars -> tokens
	{
	}

	// tokens -> predecence labelled tokens
	{
	}

	// strip parens
	{
	}

	// predecence labelled tokens -> tokens arranged as 3way instructions
	{
	}

	// tokens arranged as 3way instructions -> instructions
	Token tokens_arranged_as_3way_instructions[] = { 
		{
			.type = TOKEN_
		},
	};
	{
		
	}

	// exec instructions
	uint64_t instrs[] = {
		INSTR_PUSH_LITERAL, 8,
		INSTR_PUSH_LITERAL, 2,
		INSTR_MUL,
		INSTR_PUSH_LITERAL, 4,
		INSTR_DIV,
		INSTR_PUSH_LITERAL, 5,
		INSTR_PUSH_LITERAL, 5,
		INSTR_ADD,
		INSTR_SUB_SWAPPED,
		INSTR_HALT,
	};
	int64_t instr_cnt =
		(int64_t)(sizeof instrs) / (int64_t)(sizeof instrs[0]);
	Number backing_buffer[512] = {0};
	int64_t backing_buffer_unit_cnt =
		(int64_t)(sizeof backing_buffer) / (int64_t)(sizeof backing_buffer[0]);
	Vm vm = {
		.instr_units = instrs, 
		.instr_ptr = 0, 
		.instr_cnt = instr_cnt,
		.stack = backing_buffer,
		.stack_top = -1, 
		.stack_len = backing_buffer_unit_cnt,
	};
	do {
		while (1) {
			uint64_t opcode;
			vm_consume_instr_unit(&vm, &opcode, &status);
			if (status != STATUS_OK) {
				break;
			}

			if (opcode == INSTR_HALT)
			{
				status = STATUS_OK;
				break;
			}
			else if (opcode == INSTR_PUSH_LITERAL)
			{
				uint64_t param;
				vm_consume_instr_unit(&vm, &param, &status);
				if (status != STATUS_OK) {
					break;
				}

				Number as_num = (Number)param;
				vm_push(&vm, as_num, &status);
				if (status != STATUS_OK) {
					break;
				}
			}
			else if (opcode == INSTR_ADD)
			{
				Number n0, n1, n2;

				vm_pop(&vm, &n0, &status);
				if (status != STATUS_OK) {
					break;
				}
				vm_pop(&vm, &n1, &status);
				if (status != STATUS_OK) {
					break;
				}
				
				n2 = number_add(n0, n1);
				vm_push(&vm, n2, &status);
				if (status != STATUS_OK) {
					break;
				}
			}
			else if (opcode == INSTR_SUB_SWAPPED)
			{
				Number n0, n1, n2;

				vm_pop(&vm, &n0, &status);
				if (status != STATUS_OK) {
					break;
				}
				vm_pop(&vm, &n1, &status);
				if (status != STATUS_OK) {
					break;
				}
				
				n2 = number_sub_swapped(n0, n1);
				vm_push(&vm, n2, &status);
				if (status != STATUS_OK) {
					break;
				}
			}
			else if (opcode == INSTR_MUL)
			{
				Number n0, n1, n2;

				vm_pop(&vm, &n0, &status);
				if (status != STATUS_OK) {
					break;
				}
				vm_pop(&vm, &n1, &status);
				if (status != STATUS_OK) {
					break;
				}
				
				n2 = number_mul(n0, n1);
				vm_push(&vm, n2, &status);
				if (status != STATUS_OK) {
					break;
				}
			}
			else if (opcode == INSTR_DIV)
			{
				Number n0, n1, n2;

				vm_pop(&vm, &n0, &status);
				if (status != STATUS_OK) {
					break;
				}
				vm_pop(&vm, &n1, &status);
				if (status != STATUS_OK) {
					break;
				}
				
				n2 = number_div(n0, n1);
				vm_push(&vm, n2, &status);
				if (status != STATUS_OK) {
					break;
				}
			}
			else // error
			{
				status = STATUS_UNKNOWN_OPCODE;
				break;
			}
		}
	} while (0);

	// Print results
	do {
		printf(
			"Program exit status code: 0x%x (%d)\n", 
			status, status
		);
		printf("Expression result: ");
		for (int64_t i = 0; i <= vm.stack_top; ++i) {
			printf("%f ", vm.stack[i]);
		}
		printf("\n");
	} while (0);
}
