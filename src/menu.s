.section .rodata

menu:
    .ascii "\n==== MENÚ PRINCIPAL ====\n"
    .ascii "1. Aplicar filtro sepia\n"
    .ascii "2. Aplicar escala de grises\n"
    .ascii "3. Aplicar negativo fotográfico\n"
    .ascii "4. Ocultar mensaje en la imagen\n"
    .ascii "5. Extraer mensaje de la imagen\n"
    .ascii "6. Salir\n"
    .ascii "========================\n"
    .ascii "Seleccione una opción: "

menu_len = . - menu

.section .bss

opcion:
    .skip 1

.section .text
.global mostrar_menu
.global leer_opcion

mostrar_menu:
    ldr x0, =menu
    mov x1, #menu_len
    b imprimir

// Retorno:
// x0 = opcion entre 1 y 6
// x0 = 0 si es invalida
// x0 = -1 si termina la entrada

leer_opcion:
    mov w9, #0
    mov w10, #0

leer_caracter:
    mov x0, #0
    ldr x1, =opcion
    mov x2, #1
    mov x8, #63
    svc #0

    cmp x0, #1
    b.ne fin_entrada

    ldrb w3, [x1]

    cmp w3, #10
    b.eq fin_lectura

    cbnz w9, opcion_invalida

    cmp w3, #'1'
    b.lt opcion_invalida

    cmp w3, #'6'
    b.gt opcion_invalida

    sub w10, w3, #'0'
    mov w9, #1
    b leer_caracter

opcion_invalida:
    mov w9, #2
    b leer_caracter

fin_lectura:
    cmp w9, #1
    b.ne retorno_invalido

    mov w0, w10
    ret

retorno_invalido:
    mov x0, #0
    ret

fin_entrada:
    mov x0, #-1
    ret
