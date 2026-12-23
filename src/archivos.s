.include "include/constantes.inc"
.section .bss
.balign 16
.global imagen_buffer, imagen_tamano
imagen_buffer: .skip CAPACIDAD_IMAGEN
imagen_tamano: .skip 8
.section .rodata
ruta_copia: .asciz "imagenes/salida/copia.bmp"
.section .text
.global cargar_archivo, guardar_copia, escribir_completo
// x0=fd, x1=buffer, x2=longitud. 0 o error negativo.
escribir_completo:
    mov x9, x0
1:  cbz x2, 3f
    mov x0, x9
    mov x8, #64
    svc #0
    cmp x0, #-4
    b.eq 1b
    cmp x0, #0
    b.lt 4f
    b.eq 2f
    add x1, x1, x0
    sub x2, x2, x0
    b 1b
2:  mov x0, #-5
    ret
3:  mov x0, #0
4:  ret
// x0=ruta. Retorna bytes cargados o error negativo; siempre cierra.
cargar_archivo:
    stp x29, x30, [sp, #-64]!
    mov x29, sp
    stp x19, x20, [sp, #16]
    stp x21, x22, [sp, #32]
    ldr x9, =imagen_tamano
    str xzr, [x9]
    mov x1, x0
    mov x0, #-100
    mov x2, #0
    mov x3, #0
    mov x8, #56
    svc #0
    cmp x0, #0
    b.lt fallo_apertura
    mov x19, x0
    mov x20, #0
    ldr x21, =imagen_buffer
1:  mov x0, x19
    add x1, x21, x20
    mov x2, #CAPACIDAD_IMAGEN
    sub x2, x2, x20
    cbnz x2, 2f
    // Un byte adicional distingue limite exacto de desbordamiento.
    add x1, sp, #48
    mov x2, #1
2:  mov x8, #63
    svc #0
    cmp x0, #-4
    b.eq 1b
    cmp x0, #0
    b.lt fallo_lectura
    b.eq 4f
    mov x8, #CAPACIDAD_IMAGEN
    cmp x20, x8
    b.eq 6f
    add x20, x20, x0
    b 1b
6:  mov x0, #ERROR_LIMITE
3:  mov x22, x0
    b 7f
4:  mov x22, x20
7:  mov x0, x19
    mov x8, #57
    svc #0
    // Linux libera el descriptor incluso si close retorna EINTR.
    cmp x22, #0
    b.lt 8f
    cmp x0, #0
    b.lt fallo_cierre
    ldr x9, =imagen_tamano
    str x22, [x9]
8:  mov x0, x22
    b 5f
// Solo openat determina si falta el archivo o hay permisos insuficientes.
fallo_apertura:
    cmp x0, #-2
    b.eq archivo_no_existe
    cmp x0, #-13
    b.eq archivo_sin_permiso
    cmp x0, #-1
    b.eq archivo_sin_permiso
    mov x0, #ERROR_ABRIR
    b 5f
archivo_no_existe:
    mov x0, #ERROR_NO_EXISTE
    b 5f
archivo_sin_permiso:
    mov x0, #ERROR_PERMISO
    b 5f
fallo_lectura:
    mov x0, #ERROR_LEER
    b 3b
fallo_cierre:
    mov x0, #ERROR_CERRAR
5:  ldp x19, x20, [sp, #16]
    ldp x21, x22, [sp, #32]
    ldp x29, x30, [sp], #64
    ret
// Copia exacta del buffer global; 0 o error negativo.
// O_EXCL evita truncar originales, enlaces y copias existentes.
// En error de escritura puede quedar una copia parcial.
// Mantiene disponible la copia de Fase 2.
guardar_copia:
    ldr x0, =ruta_copia
    ldr x1, =imagen_buffer
    ldr x9, =imagen_tamano
    ldr x2, [x9]
    b guardar_archivo

.global guardar_archivo
// x0=ruta, x1=buffer, x2=bytes. Retorna 0 o error negativo.
guardar_archivo:
    stp x29, x30, [sp, #-48]!
    mov x29, sp
    stp x19, x20, [sp, #16]
    stp x21, x22, [sp, #32]
    mov x21, x1
    mov x22, x2
    cbz x22, guardar_vacio
    mov x1, x0
    mov x0, #-100
    mov x2, #193 // Crear sin sobrescribir archivos existentes.
    mov x3, #420
    mov x8, #56
    svc #0
    cmp x0, #0
    b.lt guardar_fin
    mov x19, x0
    mov x1, x21
    mov x2, x22
    bl escribir_completo
    mov x20, x0
    mov x0, x19
    mov x8, #57
    svc #0
    cmp x20, #0
    csel x0, x20, x0, lt
    b guardar_fin
guardar_vacio:
    mov x0, #-22
guardar_fin:
    ldp x21, x22, [sp, #32]
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #48
    ret
