.section .text
.global imprimir

// Entrada:
// x0 = direccion del mensaje
// x1 = longitud del mensaje

imprimir:
    mov x2, x1
    mov x1, x0
    mov x0, #1
    mov x8, #64
    svc #0
    ret