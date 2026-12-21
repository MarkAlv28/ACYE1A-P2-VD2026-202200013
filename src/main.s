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

.section .text
.global _start

_start:
    ldr x0, =bienvenida
    mov x1, #bienvenida_len
    bl imprimir

menu_principal:
    bl mostrar_menu
    bl leer_opcion

    cmp x0, #-1
    b.eq salir

    cmp x0, #6
    b.eq salir

    cbz x0, mostrar_error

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