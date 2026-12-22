.include "include/constantes.inc"
.section .bss
.balign 8
.global bmp_info
// Diez campos de 64 bits en el orden de las etiquetas mostradas.
bmp_info: .skip 80
.section .rodata
etiquetas:
.asciz "\nAncho: "
.asciz "\nAlto: "
.asciz "\nBits por pixel: "
.asciz "\nCompresion: "
.asciz "\nOffset de pixeles: "
.asciz "\nTamano del archivo (bytes leidos): "
.asciz "\nBytes utiles por fila: "
.asciz "\nStride: "
.asciz "\nPadding: "
.asciz "\nCantidad total de pixeles: "
salto: .asciz "\n"
.section .text
.global validar_bmp, mostrar_info_bmp
// x0=buffer, x1=bytes reales. Retorna 0 o codigo de error BMP.
// Solo publica metadatos despues de validar todos los limites.
validar_bmp:
    cmp x1, #54
    b.lo bmp_formato_invalido
    ldrh w2, [x0]
    mov w3, #0x4d42
    cmp w2, w3
    b.ne bmp_formato_invalido
    ldr w2, [x0, #BMP_DIB]
    cmp x2, #40
    b.lo bmp_formato_invalido
    add x2, x2, #14
    cmp x2, x1
    b.hi bmp_incompleto
    ldr w3, [x0, #BMP_OFFSET]
    cmp x3, x2
    b.lo bmp_offset_invalido
    cmp x3, x1
    b.hs bmp_offset_invalido
    ldrh w2, [x0, #BMP_PLANOS]
    cmp w2, #1
    b.ne bmp_formato_invalido
    ldrh w2, [x0, #BMP_BITS]
    cmp w2, #24
    b.ne bmp_bits_invalidos
    ldr w2, [x0, #BMP_COMPRESION]
    cbnz w2, bmp_compresion_invalida
    ldrsw x4, [x0, #BMP_ANCHO]
    cmp x4, #0
    b.le bmp_dimensiones_invalidas
    ldrsw x5, [x0, #BMP_ALTO]
    cbz x5, bmp_dimensiones_invalidas
    cmp x5, #0
    cneg x6, x5, lt
    // Magnitudes de 32 bits: productos caben en 64 bits.
    add x7, x4, x4, lsl #1
    add x8, x7, #3
    and x8, x8, #0xfffffffffffffffc
    sub x9, x8, x7
    mul x10, x8, x6
    sub x11, x1, x3
    cmp x10, x11
    b.hi bmp_incompleto
    ldr w2, [x0, #BMP_TAMANO]
    cmp x2, x1
    b.ne bmp_incompleto
    ldr x12, =bmp_info
    stp x4, x5, [x12]
    mov x2, #24
    stp x2, xzr, [x12, #16]
    stp x3, x1, [x12, #32]
    stp x7, x8, [x12, #48]
    mul x10, x4, x6
    stp x9, x10, [x12, #64]
    mov x0, #0
    ret
bmp_formato_invalido:
    mov x0, #ERROR_BMP_FORMATO
    ret
bmp_bits_invalidos:
    mov x0, #ERROR_BMP_BITS
    ret
bmp_compresion_invalida:
    mov x0, #ERROR_BMP_COMPRESION
    ret
bmp_dimensiones_invalidas:
    mov x0, #ERROR_BMP_DIMENSIONES
    ret
bmp_offset_invalido:
    mov x0, #ERROR_BMP_OFFSET
    ret
bmp_incompleto:
    mov x0, #ERROR_BMP_INCOMPLETO
    ret
mostrar_info_bmp:
    stp x29, x30, [sp, #-48]!
    mov x29, sp
    stp x19, x20, [sp, #16]
    str x21, [sp, #32]
    ldr x19, =etiquetas
    ldr x20, =bmp_info
    mov x21, #10
1:  mov x0, x19
    bl imprimir_cadena
    ldr x0, [x20], #8
    bl imprimir_entero
2:  ldrb w9, [x19], #1
    cbnz w9, 2b
    subs x21, x21, #1
    b.ne 1b
    ldr x0, =salto
    bl imprimir_cadena
    ldr x21, [sp, #32]
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #48
    ret
