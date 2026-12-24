.include "include/constantes.inc"

.section .rodata

bienvenida:
    .ascii "\nEDITOR DE IMÁGENES Y ESTEGANOGRAFÍA ARM64\n"
bienvenida_len = . - bienvenida

pendiente:
    .ascii "\nMódulo pendiente de implementar.\n"
pendiente_len = . - pendiente

error:
    .ascii "\nError: opción inválida.\n"
error_len = . - error

despedida:
    .ascii "\nPrograma finalizado.\n"
despedida_len = . - despedida

solicitud_ruta: .asciz "\nRuta absoluta Linux/WSL de la imagen BMP: "
error_ruta_vacia: .asciz "\nError: debe ingresar una ruta.\n"
error_ruta_relativa: .asciz "\nError: ingrese una ruta absoluta.\n"
error_ruta_larga: .asciz "\nError: la ruta ingresada es demasiado larga.\n"
error_ruta_caracteres: .asciz "\nError: la ruta contiene caracteres no válidos.\n"
error_entrada: .asciz "\nError: no se pudo leer la entrada.\n"
error_no_existe: .asciz "\nError: el archivo no existe.\n"
error_permiso: .asciz "\nError: no tiene permiso para abrir el archivo.\n"
error_abrir: .asciz "\nError: no se pudo abrir el archivo.\n"
error_leer: .asciz "\nError: no se pudo leer el archivo.\n"
error_cerrar: .asciz "\nError: no se pudo cerrar el archivo.\n"
error_limite: .asciz "\nError: la imagen supera el límite de 16 MiB.\n"
error_bmp_formato: .asciz "\nError: el archivo no es una imagen BMP válida.\n"
error_bmp_bits: .asciz "\nError: solo se admiten imágenes BMP de 24 bits.\n"
error_bmp_compresion: .asciz "\nError: no se admiten imágenes BMP comprimidas.\n"
error_bmp_dimensiones: .asciz "\nError: las dimensiones de la imagen no son válidas.\n"
error_bmp_offset: .asciz "\nError: el inicio de los píxeles no es válido.\n"
error_bmp_incompleto: .asciz "\nError: la imagen está incompleta o dañada.\n"
error_copia: .asciz "\nError: no se pudo guardar la copia de la imagen.\n"
copia_correcta: .asciz "\nCopia guardada en imagenes/salida/copia.bmp.\n"
.section .bss
.global ruta_imagen
ruta_imagen: .skip CAPACIDAD_RUTA

.section .text
.global _start

_start:
    ldr x0, =bienvenida
    mov x1, #bienvenida_len
    bl imprimir
    b cargar_imagen_inicial

menu_principal:
    bl mostrar_menu
    bl leer_opcion

    cmp x0, #-1
    b.eq salir

    cmp x0, #6
    b.eq salir

    cbz x0, mostrar_error
    cmp x0, #FILTRO_SEPIA
    b.eq ejecutar_filtro
    cmp x0, #FILTRO_GRISES
    b.eq ejecutar_filtro
    cmp x0, #FILTRO_NEGATIVO
    b.eq ejecutar_filtro
    cmp x0, #OPERACION_LSB
    b.eq ejecutar_ocultacion
    cmp x0, #OPERACION_EXTRAER
    b.eq ejecutar_extraccion

    ldr x0, =pendiente
    mov x1, #pendiente_len
    bl imprimir

    b menu_principal

mostrar_error:
    ldr x0, =error
    mov x1, #error_len
    bl imprimir

    b menu_principal

salir:
    ldr x0, =despedida
    mov x1, #despedida_len
    bl imprimir

    mov x0, #0
    mov x8, #93
    svc #0

// Solicita y valida antes de entrar al menu existente.
cargar_imagen_inicial:
    ldr x0, =solicitud_ruta
    bl imprimir_cadena
    ldr x0, =ruta_imagen
    mov x1, #CAPACIDAD_RUTA
    bl leer_linea
    cmp x0, #FIN_ENTRADA
    b.eq salir
    cmp x0, #0
    b.lt error_operacion
    b.eq ruta_vacia
    ldr x0, =ruta_imagen
    ldrb w1, [x0]
    cmp w1, #'/'
    b.ne ruta_relativa
    bl cargar_archivo
    cmp x0, #0
    b.lt error_operacion
    mov x1, x0
    ldr x0, =imagen_buffer
    bl validar_bmp
    cbnz x0, error_operacion
    bl mostrar_info_bmp
.if COPIA_TEMPORAL
    bl guardar_copia
    cmp x0, #0
    ldr x0, =copia_correcta
    ldr x1, =error_copia
    csel x0, x0, x1, eq
    bl imprimir_cadena
.endif
    b menu_principal
ruta_vacia:
    ldr x0, =error_ruta_vacia
    b repetir_carga
ruta_relativa:
    ldr x0, =error_ruta_relativa
    b repetir_carga
// Selecciona el mensaje a partir del retorno de cada modulo.
error_operacion:
    cmp x0, #ERROR_RUTA_LARGA
    b.eq informar_ruta_larga
    cmp x0, #ERROR_RUTA_CARACTERES
    b.eq informar_ruta_caracteres
    cmp x0, #ERROR_ENTRADA
    b.eq informar_entrada
    cmp x0, #ERROR_NO_EXISTE
    b.eq informar_no_existe
    cmp x0, #ERROR_PERMISO
    b.eq informar_permiso
    cmp x0, #ERROR_ABRIR
    b.eq informar_abrir
    cmp x0, #ERROR_LEER
    b.eq informar_leer
    cmp x0, #ERROR_CERRAR
    b.eq informar_cerrar
    cmp x0, #ERROR_LIMITE
    b.eq informar_limite
    cmp x0, #ERROR_BMP_FORMATO
    b.eq informar_bmp_formato
    cmp x0, #ERROR_BMP_BITS
    b.eq informar_bmp_bits
    cmp x0, #ERROR_BMP_COMPRESION
    b.eq informar_bmp_compresion
    cmp x0, #ERROR_BMP_DIMENSIONES
    b.eq informar_bmp_dimensiones
    cmp x0, #ERROR_BMP_OFFSET
    b.eq informar_bmp_offset
    cmp x0, #ERROR_BMP_INCOMPLETO
    b.eq informar_bmp_incompleto
    ldr x0, =error_bmp_formato
    b repetir_carga
informar_ruta_larga:
    ldr x0, =error_ruta_larga
    b repetir_carga
informar_ruta_caracteres:
    ldr x0, =error_ruta_caracteres
    b repetir_carga
informar_entrada:
    ldr x0, =error_entrada
    b repetir_carga
informar_no_existe:
    ldr x0, =error_no_existe
    b repetir_carga
informar_permiso:
    ldr x0, =error_permiso
    b repetir_carga
informar_abrir:
    ldr x0, =error_abrir
    b repetir_carga
informar_leer:
    ldr x0, =error_leer
    b repetir_carga
informar_cerrar:
    ldr x0, =error_cerrar
    b repetir_carga
informar_limite:
    ldr x0, =error_limite
    b repetir_carga
informar_bmp_formato:
    ldr x0, =error_bmp_formato
    b repetir_carga
informar_bmp_bits:
    ldr x0, =error_bmp_bits
    b repetir_carga
informar_bmp_compresion:
    ldr x0, =error_bmp_compresion
    b repetir_carga
informar_bmp_dimensiones:
    ldr x0, =error_bmp_dimensiones
    b repetir_carga
informar_bmp_offset:
    ldr x0, =error_bmp_offset
    b repetir_carga
informar_bmp_incompleto:
    ldr x0, =error_bmp_incompleto
    b repetir_carga
repetir_carga:
    bl imprimir_cadena
    b cargar_imagen_inicial

ejecutar_filtro:
    bl aplicar_filtro
    b menu_principal
    

ejecutar_ocultacion:
    bl ocultar_mensaje
    b menu_principal

ejecutar_extraccion:
    bl extraer_mensaje
    b menu_principal
