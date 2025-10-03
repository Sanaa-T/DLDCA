section .data

complex1:
    complex1_name db 'a'
    complex1_pad  db 7 dup(0)  
    complex1_real dq 1.0
    complex1_img  dq 2.5

complex2:
    complex2_name db 'b'
    complex2_pad  db 7 dup(0)  
    complex2_real dq 3.5
    complex2_img  dq 4.0

polar_complx:
    polar_complx_name db 'c'
    polar_complx_pad db 7 dup(0)
    polar_complx_mag dq 10.0
    polar_complx_ang dq 0.0001

fmt db "%s => %f %f", 10, 0     ;
label_polar2rect db "Testing polars to rectangular",0
label_exp db "Testing exp",0
label_sin db "Testing sin",0
label_cos db "Testing cos",0

;;;;;;;;;;;;;
align 16
six: dq 6.0,0
align 16
two: dq 2.0,0
align 16
one: dq 1.0,0
align 16
temp: dq 0.0,0
align 16

zero: dq 0.0,0
align 16
temp1: dq 5040.0,0
align 16
temp2: dq 120.0,0
align 16
twfr: dq 24.0,0
align 16
sevty: dq 720.0,0



;;;; Fill other constants needed 
;;;;;;;;;;;;;

temp_cmplx:
    temp_name db 'r'
    temp_pad  db 7 dup(0)
    temp_real dq 0.0
    temp_img  dq 0.0

section .text
    default rel
    extern print_cmplx,print_float
    global main

main:
    push rbp
    
    ; --- Test: Polar to Rectangular ---
    lea rdi, [polar_complx]         ; pointer to input polar struct
    lea rsi, [temp_cmplx]     ; pointer to output rect struct
    
    call polars_to_rect

    lea rdi, [label_polar2rect]
    lea rsi, [temp_cmplx]
    call print_cmplx          ; should show converted rectangular form

    ; --- Test: exp ---
    movups xmm0, [two]
    mov rdi, 0x6

    call exp

    movups [temp],xmm0 
    lea rdi, [label_exp]
    lea rsi , [temp]
    call print_float

    ; --- Test: sin ---
    movups xmm0, [two]

    call sin

    movups [temp],xmm0 
    lea rdi, [label_sin]
    lea rsi , [temp]
    call print_float

    ; --- Test: cos ---
    movups xmm0, [two]
    call cos

    movups [temp],xmm0 
    lea rdi, [label_cos]
    lea rsi , [temp]
    call print_float

    mov     rax, 60         ; syscall: exit
    xor     rdi, rdi        ; status 0
    syscall


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; FILL FUNCTIONS BELOW ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
; -----------------------------------
polars_to_rect:
sub rsp,48

movsd [rsp], xmm1
movsd [rsp+8], xmm2
movsd [rsp+16], xmm3
movsd [rsp+24], xmm4
movsd [rsp+32], xmm0

movsd xmm1, qword [rdi+8]
movsd xmm2, qword [rdi+16]

movsd xmm0, xmm2
call cos
mulsd xmm0,xmm1
movsd xmm3, xmm0

movsd xmm0,xmm2
call sin
mulsd xmm0,xmm1

movsd xmm4,xmm0

movsd [rsi+8], xmm3

movsd [rsi+16], xmm4

movsd xmm2, [rsp+8]
movsd xmm1, [rsp]
movsd xmm3, [rsp+16]
movsd xmm4, [rsp+24]
movsd xmm0, [rsp+32]

add rsp, 48
ret

;-------------------------------------------------
exp:

sub rsp,48
movsd [rsp], xmm1
movsd [rsp+8], xmm2
movsd [rsp+16], xmm3


xorpd xmm1, xmm1
xorpd xmm2,xmm2
xorpd xmm1, xmm1
xorpd xmm3,xmm3
movsd xmm1, [one] ;temp
movsd xmm2, [zero];i
cvtsi2sd xmm3, rdi


check:

    comisd xmm2,xmm3
    jae done


exp_loop:
    mulsd xmm1, xmm0
    addsd xmm2, qword[one]
    jmp check

done:
movsd xmm0, xmm1
movsd xmm2, [rsp+8]
movsd xmm1, [rsp]
movsd xmm3, [rsp+16]

add rsp,48
ret
;-------------------------------------------------

sin:
movsd xmm7, xmm0
sub rsp,32
movsd [rsp], xmm1
movsd [rsp+8], xmm2
xorpd xmm1, xmm1
xorpd xmm2,xmm2

movsd xmm1,xmm0
movsd xmm2,xmm0

movsd xmm0,xmm7
mov rdi, 3

call exp

divsd xmm0,[six]
subsd xmm2,xmm0

mov rdi,5
movsd xmm0, xmm7
call exp
divsd xmm0,[temp2]
addsd xmm2,xmm0

movsd xmm0,xmm7
mov rdi, 7
call exp
divsd xmm0,[temp1]
subsd xmm2,xmm0

movsd xmm0,xmm2

movsd xmm2, [rsp+8]
movsd xmm1, [rsp]


add rsp, 32
ret

cos:

sub rsp,32
movsd [rsp], xmm1
movsd [rsp+8], xmm2
xorpd xmm1, xmm1
xorpd xmm2,xmm2

movsd xmm1,xmm0
movsd xmm2,[one]

mov rdi, 2

call exp

divsd xmm0,[two]
subsd xmm2,xmm0

mov rdi,4
movsd xmm0, xmm1
call exp
divsd xmm0,[twfr]
addsd xmm2,xmm0

movsd xmm0,xmm1
mov rdi, 6
call exp
divsd xmm0,[sevty]
subsd xmm2,xmm0

movsd xmm0,xmm2

movsd xmm2, [rsp+8]
movsd xmm1, [rsp]


add rsp, 32
ret

;-------------------------------------------------
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; CODE ENDS HERE ;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
section .note.GNU-stack noalloc noexec nowrite progbits