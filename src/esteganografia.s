.include "include/constantes.inc"
.section .bss
mensaje_oculto: .skip LIMITE_MENSAJE + 1
mensaje_extraido: .skip LIMITE_MENSAJE + 1
.section .rodata
solicitud_mensaje: .asciz "\nMensaje ASCII (1 a 100 caracteres): "
error_texto_largo: .asciz "\nError: el mensaje supera los 100 caracteres.\n"
error_texto_vacio: .asciz "\nError: debe ingresar un mensaje.\n"
error_texto_ascii: .asciz "\nError: use solo caracteres ASCII imprimibles.\n"
error_texto_lectura: .asciz "\nError: no se pudo leer el mensaje.\n"
error_espacio: .asciz "\nError: el mensaje no cabe en la imagen.\n"
error_imagen_lsb: .asciz "\nError: los datos de la imagen no son validos.\n"
texto_extraido: .asciz "\nMensaje extraído: "
error_mensaje_invalido: .asciz "\nError: no se encontró un mensaje válido.\n"
error_mensaje_incompleto: .asciz "\nError: el mensaje está incompleto.\n"
salto_extraccion: .asciz "\n"
.section .text
.global ocultar_mensaje
// Valida el texto y su capacidad antes de modificar el buffer de trabajo.
ocultar_mensaje:
    stp x29, x30, [sp, #-48]!
    mov x29, sp
    stp x19, x20, [sp, #16]
    stp x21, x22, [sp, #32]
    ldr x0, =solicitud_mensaje
    bl imprimir_cadena
    ldr x0, =mensaje_oculto
    mov x1, #LIMITE_MENSAJE + 1
    bl leer_linea
    cmp x0, #FIN_ENTRADA
    b.eq ocultacion_fin
    cmp x0, #ERROR_RUTA_LARGA
    b.eq texto_largo
    cmp x0, #ERROR_RUTA_CARACTERES
    b.eq texto_no_ascii
    cmp x0, #0
    b.lt texto_no_leido
    b.eq texto_vacio
    mov x19, x0
    ldr x20, =mensaje_oculto
    mov x9, #0
validar_ascii:
    ldrb w10, [x20, x9]
    cmp w10, #32
    b.lo texto_no_ascii
    cmp w10, #126
    b.hi texto_no_ascii
    add x9, x9, #1
    cmp x9, x19
    b.lo validar_ascii
    ldr x0, =imagen_buffer
    ldr x9, =imagen_tamano
    ldr x1, [x9]
    bl validar_bmp
    cbnz x0, imagen_lsb_invalida
    ldr x9, =bmp_info
    ldr x10, [x9, #INFO_ANCHO]
    ldr x11, [x9, #INFO_ALTO]
    cmp x11, #0
    cneg x11, x11, lt
    mul x10, x10, x11
    add x10, x10, x10, lsl #1
    add x21, x19, #1
    lsl x21, x21, #3
    cmp x21, x10
    b.hi texto_sin_espacio
    bl preparar_trabajo
    cbnz x0, imagen_lsb_invalida
    mov x0, x20
    mov x1, x21
    bl insertar_bits_lsb
    mov x0, #OPERACION_LSB
    bl guardar_resultado
    b ocultacion_fin
texto_largo:
    ldr x0, =error_texto_largo
    b informar_ocultacion
texto_vacio:
    ldr x0, =error_texto_vacio
    b informar_ocultacion
texto_no_ascii:
    ldr x0, =error_texto_ascii
    b informar_ocultacion
texto_no_leido:
    ldr x0, =error_texto_lectura
    b informar_ocultacion
texto_sin_espacio:
    ldr x0, =error_espacio
    b informar_ocultacion
imagen_lsb_invalida:
    ldr x0, =error_imagen_lsb
informar_ocultacion:
    bl imprimir_cadena
ocultacion_fin:
    ldp x21, x22, [sp, #32]
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #48
    ret

// x0=texto con NUL, x1=bits incluyendo NUL; capacidad ya validada.
// Consume BGR en orden de memoria, saltando el padding de cada fila.
insertar_bits_lsb:
    ldr x9, =bmp_info
    ldr x2, [x9, #INFO_ANCHO]
    add x2, x2, x2, lsl #1
    ldr x3, [x9, #INFO_STRIDE]
    sub x3, x3, x2
    ldr x4, [x9, #INFO_OFFSET]
    ldr x5, =buffer_trabajo
    add x5, x5, x4
    mov x6, #0
    mov x7, #0
insertar_bit:
    lsr x9, x6, #3
    ldrb w10, [x0, x9]
    and x11, x6, #7
    lsrv w10, w10, w11
    and w10, w10, #1
    ldrb w12, [x5]
    and w12, w12, #0xfe
    orr w12, w12, w10
    strb w12, [x5], #1
    add x6, x6, #1
    cmp x6, x1
    b.eq insercion_fin
    add x7, x7, #1
    cmp x7, x2
    b.lo insertar_bit
    add x5, x5, x3
    mov x7, #0
    b insertar_bit
insercion_fin:
    ret

.global extraer_mensaje
// Lee la imagen cargada sin modificarla; imprime solo tras validar el NUL.
extraer_mensaje:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    ldr x0, =imagen_buffer
    ldr x9, =imagen_tamano
    ldr x1, [x9]
    bl validar_bmp
    cbnz x0, extraccion_imagen_invalida
    ldr x9, =bmp_info
    ldr x2, [x9, #INFO_ANCHO]
    add x2, x2, x2, lsl #1
    ldr x3, [x9, #INFO_STRIDE]
    sub x3, x3, x2
    ldr x4, [x9, #INFO_ALTO]
    cmp x4, #0
    cneg x4, x4, lt
    mul x4, x4, x2 // Bytes de color restantes, sin padding.
    ldr x5, [x9, #INFO_OFFSET]
    ldr x6, =imagen_buffer
    add x6, x6, x5
    ldr x7, =mensaje_extraido
    strb wzr, [x7]
    mov x10, #0 // Caracteres completos.
    mov x11, #0 // Bytes consumidos de la fila.
extraer_caracter:
    cmp x4, #8
    b.lo extraccion_incompleta
    mov w12, #0
    mov w13, #0
extraer_bit:
    ldrb w14, [x6], #1
    and w14, w14, #1
    lslv w14, w14, w13
    orr w12, w12, w14
    sub x4, x4, #1
    add x11, x11, #1
    cmp x11, x2
    b.lo continuar_byte_extraido
    add x6, x6, x3
    mov x11, #0
continuar_byte_extraido:
    add w13, w13, #1
    cmp w13, #8
    b.lo extraer_bit
    cbz w12, extraccion_terminada
    cmp w12, #32
    b.lo extraccion_invalida
    cmp w12, #126
    b.hi extraccion_invalida
    // El byte 101 debe ser NUL; nunca se almacena un caracter adicional.
    cmp x10, #LIMITE_MENSAJE
    b.hs extraccion_demasiado_larga
    strb w12, [x7, x10]
    add x10, x10, #1
    b extraer_caracter
extraccion_terminada:
    cbz x10, extraccion_invalida
    strb wzr, [x7, x10]
    ldr x0, =texto_extraido
    bl imprimir_cadena
    ldr x0, =mensaje_extraido
    bl imprimir_cadena
    ldr x0, =salto_extraccion
    b informar_extraccion
extraccion_invalida:
    ldr x0, =error_mensaje_invalido
    b descartar_extraccion
extraccion_incompleta:
    ldr x0, =error_mensaje_incompleto
    b descartar_extraccion
extraccion_demasiado_larga:
    ldr x0, =error_texto_largo
    b descartar_extraccion
extraccion_imagen_invalida:
    ldr x0, =error_imagen_lsb
descartar_extraccion:
    ldr x9, =mensaje_extraido
    strb wzr, [x9]
informar_extraccion:
    bl imprimir_cadena
    ldp x29, x30, [sp], #16
    ret
