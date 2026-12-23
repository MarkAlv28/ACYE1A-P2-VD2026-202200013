.include "include/constantes.inc"
.section .bss
.balign 16
buffer_trabajo: .skip CAPACIDAD_IMAGEN
nombre_salida: .skip CAPACIDAD_SALIDA
.section .rodata
.balign 4
coeficientes_sepia: .word 402,787,194,357,702,172,279,547,134
coeficientes_grises: .word 306,601,117,306,601,117,306,601,117
prefijo_salida: .asciz "imagenes/salida/"
sufijo_sepia: .asciz "_sepia.bmp"
sufijo_grises: .asciz "_grises.bmp"
sufijo_negativo: .asciz "_negativo.bmp"
sufijo_lsb: .asciz "_lsb.bmp"
texto_resta: .asciz "255 - "
mensaje_guardado: .asciz "\nImagen guardada en: "
mensaje_fallo: .asciz "\nError: no se pudo guardar la imagen. Revise permisos y si ya existe; puede quedar una salida parcial.\n"
mensaje_datos: .asciz "\nError: los datos de la imagen no son validos.\n"
texto_original: .asciz "\nPrimer pixel almacenado. RGB original: "
texto_final: .asciz "\nRGB final: "
texto_canal: .asciz "\nCanal "
texto_producto: .asciz " * "
texto_suma: .asciz " + "
texto_igual: .asciz " = "
texto_redondeo: .asciz "; + 512 = "
texto_corrimiento: .asciz "; >> 10 = "
texto_saturacion: .asciz "; saturado [0,255] = "
texto_coma: .asciz ", "
texto_salto: .asciz "\n"
.section .text
.global aplicar_filtro, preparar_trabajo, guardar_resultado, buffer_trabajo
// x0=1 sepia, 2 grises o 3 negativo. Siempre parte de la imagen original.
aplicar_filtro:
    stp x29, x30, [sp, #-96]!
    mov x29, sp
    stp x19, x20, [sp, #16]
    stp x21, x22, [sp, #32]
    stp x23, x24, [sp, #48]
    stp x25, x26, [sp, #64]
    stp x27, x28, [sp, #80]
    mov x28, x0
    bl preparar_trabajo
    cbnz x0, filtro_datos_invalidos
    ldr x19, =coeficientes_sepia
    cmp x28, #FILTRO_SEPIA
    b.eq preparar_recorrido
    ldr x19, =coeficientes_grises
preparar_recorrido:
    ldr x9, =bmp_info
    ldr x20, [x9, #INFO_ANCHO]
    ldr x21, [x9, #INFO_ALTO]
    cmp x21, #0
    cneg x21, x21, lt
    ldr x22, [x9, #INFO_STRIDE]
    ldr x10, [x9, #INFO_OFFSET]
    ldr x23, =buffer_trabajo
    add x23, x23, x10
    mov x27, #1
recorrer_filas:
    mov x24, x23
    mov x25, x20
recorrer_columnas:
    mov x0, x24
    mov x1, x19
    mov x2, x27
    cmp x28, #FILTRO_NEGATIVO
    b.eq usar_negativo
    bl transformar_pixel
    b pixel_procesado
usar_negativo:
    bl transformar_negativo
pixel_procesado:
    mov x27, #0
    add x24, x24, #3
    subs x25, x25, #1
    b.ne recorrer_columnas
    add x23, x23, x22
    subs x21, x21, #1
    b.ne recorrer_filas
    mov x0, x28
    bl guardar_resultado
    b filtro_fin
filtro_datos_invalidos:
    ldr x0, =mensaje_datos
    bl imprimir_cadena
filtro_fin:
    ldp x27, x28, [sp, #80]
    ldp x25, x26, [sp, #64]
    ldp x23, x24, [sp, #48]
    ldp x21, x22, [sp, #32]
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #96
    ret

// Ruta validada de hasta 4095 bytes; salida tiene 64 bytes adicionales.
// Conserva el nombre base y sustituye la ultima extension por el sufijo.
crear_nombre_salida:
    ldr x1, =sufijo_sepia
    cmp x0, #FILTRO_SEPIA
    b.eq buscar_nombre_base
    ldr x1, =sufijo_grises
    cmp x0, #FILTRO_GRISES
    b.eq buscar_nombre_base
    ldr x1, =sufijo_negativo
    cmp x0, #FILTRO_NEGATIVO
    b.eq buscar_nombre_base
    ldr x1, =sufijo_lsb
buscar_nombre_base:
    ldr x2, =ruta_imagen
    mov x3, x2
buscar_barra:
    ldrb w4, [x2], #1
    cbz w4, buscar_extension
    cmp w4, #'/'
    csel x3, x2, x3, eq
    b buscar_barra
buscar_extension:
    sub x5, x2, #1
    mov x6, x3
buscar_punto:
    ldrb w4, [x6]
    cbz w4, copiar_prefijo
    cmp w4, #'.'
    csel x5, x6, x5, eq
    add x6, x6, #1
    b buscar_punto
copiar_prefijo:
    ldr x6, =prefijo_salida
    ldr x7, =nombre_salida
copiar_directorio:
    ldrb w4, [x6], #1
    cbz w4, copiar_base
    strb w4, [x7], #1
    b copiar_directorio
copiar_base:
    cmp x3, x5
    b.hs copiar_sufijo
    ldrb w4, [x3], #1
    strb w4, [x7], #1
    b copiar_base
copiar_sufijo:
    ldrb w4, [x1], #1
    strb w4, [x7], #1
    cbnz w4, copiar_sufijo
    ret

// Conserva RGB original en la pila antes de escribir cualquier canal.
// x0=pixel BGR, x1=matriz, x2=mostrar procedimiento.
transformar_pixel:
    stp x29, x30, [sp, #-128]!
    mov x29, sp
    stp x19, x20, [sp, #16]
    stp x21, x22, [sp, #32]
    stp x23, x24, [sp, #48]
    mov x19, x0
    mov x20, x1
    mov x21, x2
    ldrb w9, [x19, #2]
    ldrb w10, [x19, #1]
    ldrb w11, [x19]
    stp w9, w10, [sp, #64]
    str w11, [sp, #72]
    cbz x21, preparar_canales
    ldr x0, =texto_original
    bl imprimir_cadena
    add x0, sp, #64
    bl imprimir_rgb
preparar_canales:
    mov x22, #0
calcular_canal:
    mov x23, #0
    mov w24, #0
calcular_producto:
    add x9, sp, #64
    ldr w10, [x9, x23, lsl #2]
    ldr w11, [x20, x23, lsl #2]
    mul w12, w10, w11
    add w24, w24, w12
    add x9, sp, #80
    str w12, [x9, x23, lsl #2]
    add x23, x23, #1
    cmp x23, #3
    b.lo calcular_producto
    add w9, w24, #512
    lsr w10, w9, #10
    mov w11, #255
    cmp w10, w11
    csel w11, w10, w11, lo
    add x12, sp, #96
    str w11, [x12, x22, lsl #2]
    stp w9, w10, [sp, #112]
    cbz x21, siguiente_canal
    ldr x0, =texto_canal
    bl imprimir_cadena
    add x0, x22, #1
    bl imprimir_entero
    ldr x0, =texto_igual
    bl imprimir_cadena
    ldr w0, [x20, #0]
    bl imprimir_entero
    ldr x0, =texto_producto
    bl imprimir_cadena
    ldr w0, [sp, #64]
    bl imprimir_entero
    ldr x0, =texto_suma
    bl imprimir_cadena
    ldr w0, [x20, #4]
    bl imprimir_entero
    ldr x0, =texto_producto
    bl imprimir_cadena
    ldr w0, [sp, #68]
    bl imprimir_entero
    ldr x0, =texto_suma
    bl imprimir_cadena
    ldr w0, [x20, #8]
    bl imprimir_entero
    ldr x0, =texto_producto
    bl imprimir_cadena
    ldr w0, [sp, #72]
    bl imprimir_entero
    ldr x0, =texto_igual
    bl imprimir_cadena
    ldr w0, [sp, #80]
    bl imprimir_entero
    ldr x0, =texto_suma
    bl imprimir_cadena
    ldr w0, [sp, #84]
    bl imprimir_entero
    ldr x0, =texto_suma
    bl imprimir_cadena
    ldr w0, [sp, #88]
    bl imprimir_entero
    ldr x0, =texto_igual
    bl imprimir_cadena
    mov w0, w24
    bl imprimir_entero
    ldr x0, =texto_redondeo
    bl imprimir_cadena
    ldr w0, [sp, #112]
    bl imprimir_entero
    ldr x0, =texto_corrimiento
    bl imprimir_cadena
    ldr w0, [sp, #116]
    bl imprimir_entero
    ldr x0, =texto_saturacion
    bl imprimir_cadena
    add x9, sp, #96
    ldr w0, [x9, x22, lsl #2]
    bl imprimir_entero
siguiente_canal:
    add x20, x20, #12
    add x22, x22, #1
    cmp x22, #3
    b.lo calcular_canal
    ldr w9, [sp, #96]
    strb w9, [x19, #2]
    ldr w9, [sp, #100]
    strb w9, [x19, #1]
    ldr w9, [sp, #104]
    strb w9, [x19]
    cbz x21, pixel_fin
    ldr x0, =texto_final
    bl imprimir_cadena
    add x0, sp, #96
    bl imprimir_rgb
    ldr x0, =texto_salto
    bl imprimir_cadena
pixel_fin:
    ldp x23, x24, [sp, #48]
    ldp x21, x22, [sp, #32]
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #128
    ret

// x0=tres enteros de 32 bits en orden RGB.
imprimir_rgb:
    stp x29, x30, [sp, #-32]!
    mov x29, sp
    stp x19, x20, [sp, #16]
    mov x19, x0
    mov x20, #0
imprimir_componente:
    ldr w0, [x19, x20, lsl #2]
    bl imprimir_entero
    add x20, x20, #1
    cmp x20, #3
    b.eq rgb_fin
    ldr x0, =texto_coma
    bl imprimir_cadena
    b imprimir_componente
rgb_fin:
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #32
    ret

// Valida y copia la imagen original al buffer compartido.
preparar_trabajo:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    ldr x0, =imagen_buffer
    ldr x9, =imagen_tamano
    ldr x1, [x9]
    bl validar_bmp
    cbnz x0, trabajo_fin
    ldr x0, =imagen_buffer
    ldr x1, =buffer_trabajo
    ldr x9, =imagen_tamano
    ldr x2, [x9]
copiar_original:
    ldrb w3, [x0], #1
    strb w3, [x1], #1
    subs x2, x2, #1
    b.ne copiar_original
    mov x0, #0
trabajo_fin:
    ldp x29, x30, [sp], #16
    ret

// x0=operacion. Guarda sin sobrescribir y muestra el resultado.
guardar_resultado:
    stp x29, x30, [sp, #-16]!
    mov x29, sp
    bl crear_nombre_salida
    ldr x0, =nombre_salida
    ldr x1, =buffer_trabajo
    ldr x9, =imagen_tamano
    ldr x2, [x9]
    bl guardar_archivo
    cbnz x0, filtro_guardado_fallido
    ldr x0, =mensaje_guardado
    bl imprimir_cadena
    ldr x0, =nombre_salida
    bl imprimir_cadena
    ldr x0, =texto_salto
    bl imprimir_cadena
    b resultado_fin
filtro_guardado_fallido:
    ldr x0, =mensaje_fallo
    bl imprimir_cadena
    b resultado_fin
resultado_fin:
    ldp x29, x30, [sp], #16
    ret

// x0=pixel BGR, x2=mostrar solo el primer pixel.
transformar_negativo:
    stp x29, x30, [sp, #-64]!
    mov x29, sp
    stp x19, x20, [sp, #16]
    stp x21, x22, [sp, #32]
    mov x19, x0
    mov x20, x2
    mov x21, #0
    cbz x20, negativo_canales
    ldr x0, =texto_original
    bl imprimir_cadena
    ldrb w9, [x19, #2]
    ldrb w10, [x19, #1]
    ldrb w11, [x19]
    stp w9, w10, [sp, #48]
    str w11, [sp, #56]
    add x0, sp, #48
    bl imprimir_rgb
negativo_canales:
    mov x9, #2
    sub x22, x9, x21
    ldrb w9, [x19, x22]
    eor w10, w9, #0xff
    strb w10, [x19, x22]
    cbz x20, negativo_siguiente
    ldr x0, =texto_canal
    bl imprimir_cadena
    add x0, x21, #1
    bl imprimir_entero
    ldr x0, =texto_igual
    bl imprimir_cadena
    ldr x0, =texto_resta
    bl imprimir_cadena
    add x9, sp, #48
    ldr w0, [x9, x21, lsl #2]
    bl imprimir_entero
    ldr x0, =texto_igual
    bl imprimir_cadena
    ldrb w0, [x19, x22]
    bl imprimir_entero
negativo_siguiente:
    add x21, x21, #1
    cmp x21, #3
    b.lo negativo_canales
    cbz x20, negativo_fin
    ldrb w9, [x19, #2]
    ldrb w10, [x19, #1]
    ldrb w11, [x19]
    stp w9, w10, [sp, #48]
    str w11, [sp, #56]
    ldr x0, =texto_final
    bl imprimir_cadena
    add x0, sp, #48
    bl imprimir_rgb
    ldr x0, =texto_salto
    bl imprimir_cadena
negativo_fin:
    ldp x21, x22, [sp, #32]
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #64
    ret
