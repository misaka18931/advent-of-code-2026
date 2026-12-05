default rel

section .text
    global _start

;; actions([rax], arg1 @ rdi, arg2 @ rsi)
_append:
    mul rax, 10
    add rax, rdi
    ret

_mul:
    mul rax, rdi
    ret

_div:
    xor rdx, rdx
    div rdi
    ret

_swap:
    push rbp
    mov rbp, rsp
    mov rcx, 10
loc_swap:
    xor rdx, rdx
    div rcx
    cmp rdx, rdi
    cmove rdx, rsi
    push rdx
    test rax, rax
    jnz loc_swap
loc_collect:
    mul rax, 10
    pop rcx
    add rax, rcx
    cmp rbp, rsp
    jne loc_collect
    pop rbp
    ret

_oct:
    push rbp
    mov rbp, rsp
loc_oct:
    mov rdx, rax
    and rdx, 7
    push rdx
    shr rax, 3
    test rax, rax
    jnz loc_oct
    jmp loc_collect

; parse(dst, str)
parse:
    mov r8, 1
    mov r9, 2
    mov r10, 3
    mov r11, 4
    lea rdx, [rdi+1]
    xor rax, rax
_parse:
    movzx rcx, byte [rsi]
    inc rsi
    test rcx, rcx
    jz parse_fini
    cmp rcx, '*'
    cmove rax, r8
    cmp rcx, '/'
    cmove rax, r9
    cmp rcx, '-'
    cmove rax, r10
    cmp rcx, 'o'
    cmove rax, r11
    cmp rcx, ']'
    je next_op
    cmp rcx, 'b'
    je bksp
    sub rcx, '0'
    cmp rcx, 9
    jbe digit
    jmp _parse
bksp:
    mov rax, 2
    mov byte [rdx], 10
    jmp _parse
next_op:
    mov byte [rdi], al
    add rdi, 4
    lea rdx, [rdi+1]
    xor rax, rax
    jmp _parse
digit:
    mov byte [rdx], cl
    inc rdx
    jmp _parse
parse_fini:
    mov rax, rdi
    ret

memcpy:
    xor rax, rax
_loop:
    mov rcx, [rax+rsi]
    mov [rax+rdi], rcx
    add rax, 8
    cmp rax, rdx
    jne _loop
    ret

search:
    mov r8, rdi
    mov r9, rsi
    push rbp
    mov rbp, rsp
    sub rsp, 0x1000
    lea rdi, [rsp]
    lea rsi, [vis]
    mov rdx, 0x1000
    call memcpy
    mov rcx, 0x1000
_search:
    cmp byte [rsp+rcx-1], 0
    je _search_end
    mov rbx, r8
_begin_op:
    lea rax, [rcx - 1]
    movzx rdi, byte [rbx+1]
    movzx rsi, byte [rbx+2]
    movzx rdx, byte [rbx]
    push r8
    push rcx
    call [j_loc + rdx*8]
    mov byte [vis+rax], 1
    pop rcx
    pop r8
    add rbx, 4
    cmp rbx, r9
    jne _begin_op
_search_end:
    loop _search
    leave
    ret

put_num:
    push rbp
    mov rbp, rsp
    dec rsp
    mov byte [rsp], 10
    mov rax, rdi
loop_putnum:
    xor rdx, rdx
    mov rcx, 10
    div rcx
    add rdx, '0'
    dec rsp
    mov byte [rsp], dl
    test rax, rax
    jne loop_putnum
    mov rdx, rbp
    sub rdx, rsp
    mov rdi, 0
    mov rsi, rsp
    mov rax, 1
    syscall
    leave
    ret

part_1:
    mov byte [vis], 1
    push rax
    mov rdi, ops
    mov rsi, [rsp]
    call search
    mov rdi, ops
    mov rsi, [rsp]
    call search
    mov rdi, ops
    mov rsi, [rsp]
    call search
    add rsp, 8
    ret

part_2:
    push rbp
    mov rbp, rsp
    push rdi
    push rsi
    mov byte [vis+rsi], 1
    mov rdx, ops
loop_ops:
    movzx rdi, byte [rdx+1]
    movzx rsi, byte [rdx+2]
    movzx rcx, byte [rdx]
    mov rax, [rsp]
    push rdx
    call [j_loc+8*rcx]
    pop rdx
    cmp rax, 10000
    jae next_ops
    cmp byte [vis+rax], 0
    jne next_ops
    mov rsi, rax
    mov rdi, [rsp+8]
    push rdx
    call part_2
    pop rdx
next_ops:
    add rdx, 4
    cmp rdx, [rsp+8]
    jne loop_ops

    leave
    ret


_start:
    mov rdi, ops
    mov rsi, input
    call parse
    mov rdi, rax
    xor rsi, rsi
    ; call part_1
    call part_2
    xor rdi, rdi
    mov rcx, 0xffff
_count:
    lea r8, [rdi+rcx]
    cmp byte [vis+rcx], 0
    cmovne rdi, r8
    loop _count
    call put_num
    mov rax, 60
    syscall

section .rodata
    j_loc:
        dq _append
        dq _mul
        dq _div
        dq _swap
        dq _oct
    input: db "[oct] [1->9] [9] [/3] [0->5] [*9] [bksp] [*7] [4]", 0

section .bss
    ops: resb 100h
    vis: resb 10000h
