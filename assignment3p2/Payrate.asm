.386
.model flat, stdcall
.stack 4096

includelib libcmt.lib
includelib legacy_stdio_definitions.lib

extern printf:proc
extern scanf:proc
ExitProcess PROTO, dwExitCode:DWORD

.data
    promptHours db "Enter hours worked: ", 0
    promptRate  db "Enter pay rate: ", 0
    promptBonus db "Enter bonus: ", 0
    fmtInt      db "%d", 0
    fmtResult   db "The total pay is: %d", 10, 0

.code

CalculatePay PROC c
;Prologue
    push ebp
    mov ebp, esp
    sub esp, 4              ;Local variable to place total [ebp-4]

    mov eax, [ebp+8]        ;places hours argument in eax
    imul eax, [ebp+12]      ;eax = hours * rate
    add eax, [ebp+16]       ; Parameter 3: bonus

    mov [ebp-4], eax        ; Store in local variable("total")
    mov eax, [ebp-4]        ; Return local variable "total" back in EAX.

;Epilogue
    mov esp, ebp
    pop ebp
    ret 12                
CalculatePay ENDP

main PROC c
; Prologue
    push ebp
    mov ebp, esp
    sub esp, 12  
    
    ;Hours
    push offset promptHours ;puts the address of the prompt on the stack(4bytes)
    call printf             ;goes to the address of promptHours and reads it into a string.
    add esp, 4              ;cleans the stack of the variable promptHours
    lea eax, [ebp-4]        ;puts address of ebp-4 into eax
    push eax                ;pushes the address in eax onto stack  
    push offset fmtInt      ;pushes format(integer) onto the stack

    call scanf              ;reads fmtInt first since it's on top of the stack to know
                            ;the format and then reads the address to know where to save the 
                            ;input at(ebp-4), then it reads the user input and sees if it matches
                            ;the format and then saves it at the address
                 
    add esp, 8              ;cleans the stack from scanf variables

    ;Rate
    push offset promptRate
    call printf
    add esp, 4
    lea eax, [ebp-8]
    push eax
    push offset fmtInt
    call scanf
    add esp, 8

    ; Bonus
    push offset promptBonus
    call printf
    add esp, 4
    lea eax, [ebp-12]
    push eax
    push offset fmtInt
    call scanf
    add esp, 8

    ; Calculation
    push [ebp-12]       ;pushes bonus on the stack as third
    push [ebp-8]        ;pushes payrate on the stack as second
    push [ebp-4]        ;pushes hours on the stack as first
    call CalculatePay   ;pushes return address on the stack and then jumps to calculatepay
    
    ;Output
    push eax                ;pushes the result value from CalculatePay onto the stack as second variable
    push offset fmtResult   ;pushes the address of the prompt as the first variable
    call printf             ;looks at address of first variable and translate it onto console while
                            ;integrating the second variable
    add esp, 8              ;cleans the 2 variables in printf

;Epilogue
    mov esp, ebp            ;moves ebp into esp making esp jump to it and now point at ebp cleaning the stack making the variables on it garbage and overwritables
    pop ebp
    
    push 0
    call ExitProcess
main ENDP

END