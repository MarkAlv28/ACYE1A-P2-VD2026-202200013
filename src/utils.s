.include "include/constantes.inc"
.section .text
.global imprimir, imprimir_cadena, imprimir_entero, leer_linea
// x0=texto, x1=longitud. Retorna 0 o error negativo.
imprimir:
    mov x2, x1
    mov x1, x0
    mov x0, #1
    b escribir_completo
imprimir_cadena:
    mov x1, #0
1:  ldrb w2, [x0, x1]
    cbz w2, 2f
    add x1, x1, #1
    b 1b
2:  b imprimir
// Conversion decimal con signo, sin bibliotecas.
imprimir_entero:
    stp x29, x30, [sp, #-48]!
    mov x29, sp
    add x1, sp, #48
    mov x2, #0
    cmp x0, #0
    cset w7, lt
    cneg x3, x0, lt
    mov x4, #10
1:  udiv x5, x3, x4
    msub x6, x5, x4, x3
    add w6, w6, #'0'
    strb w6, [x1, #-1]!
    add x2, x2, #1
    mov x3, x5
    cbnz x3, 1b
    cbz w7, 2f
    mov w6, #'-'
    strb w6, [x1, #-1]!
    add x2, x2, #1
2:  mov x0, x1
    mov x1, x2
    bl imprimir
    ldp x29, x30, [sp], #48
    ret
// x0=buffer, x1=capacidad >=1. Retorna longitud o codigo de error.
// Drena entradas invalidas; conserva espacios y admite EOF sin LF.
leer_linea:
    sub sp, sp, #16
    mov x9, x0
    sub x10, x1, #1
    mov x11, #0
    mov x12, #0
1:  mov x0, #0
    mov x1, sp
    mov x2, #1
    mov x8, #63
    svc #0
    cmp x0, #-4
    b.eq 1b
    cmp x0, #0
    b.lt fallo_entrada
    b.eq 3f
    ldrb w13, [sp]
    cmp w13, #10
    b.eq 4f
    cbz w13, caracter_invalido
    cmp x11, x10
    b.hs 2f
    strb w13, [x9, x11]
    add x11, x11, #1
    b 1b
2:  cbnz x12, 1b
    mov x12, #ERROR_RUTA_LARGA
    b 1b
caracter_invalido:
    mov x12, #ERROR_RUTA_CARACTERES
    b 1b
3:  cbnz x11, 4f
    cbnz x12, 4f
5:  mov x0, #FIN_ENTRADA
    b 6f
4:  mov x0, x11
    cbz x12, 6f
    mov x0, x12
    b 6f
fallo_entrada:
    mov x0, #ERROR_ENTRADA
6:  strb wzr, [x9, x11]
    add sp, sp, #16
    ret
