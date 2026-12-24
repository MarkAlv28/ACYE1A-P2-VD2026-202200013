// Linux AArch64 y campos BMP Little-Endian.
.equ CAPACIDAD_IMAGEN, 16777216
.equ CAPACIDAD_RUTA, 4096
.equ BMP_TAMANO, 2
.equ BMP_OFFSET, 10
.equ BMP_DIB, 14
.equ BMP_ANCHO, 18
.equ BMP_ALTO, 22
.equ BMP_PLANOS, 26
.equ BMP_BITS, 28
.equ BMP_COMPRESION, 30
// Activar temporalmente para copiar al cargar. Ejecutar desde la raiz.
.equ COPIA_TEMPORAL, 0

// Retornos de lectura, carga y validacion.
.equ FIN_ENTRADA, -1
.equ ERROR_RUTA_LARGA, -2
.equ ERROR_RUTA_CARACTERES, -3
.equ ERROR_ENTRADA, -4
.equ ERROR_NO_EXISTE, -10
.equ ERROR_PERMISO, -11
.equ ERROR_ABRIR, -12
.equ ERROR_LEER, -13
.equ ERROR_CERRAR, -14
.equ ERROR_LIMITE, -15
.equ ERROR_BMP_FORMATO, -20
.equ ERROR_BMP_BITS, -21
.equ ERROR_BMP_COMPRESION, -22
.equ ERROR_BMP_DIMENSIONES, -23
.equ ERROR_BMP_OFFSET, -24
.equ ERROR_BMP_INCOMPLETO, -25

// Campos de bmp_info utilizados por los filtros.
.equ INFO_ANCHO, 0
.equ INFO_ALTO, 8
.equ INFO_OFFSET, 32
.equ INFO_STRIDE, 56
.equ FILTRO_SEPIA, 1
.equ FILTRO_GRISES, 2
.equ CAPACIDAD_SALIDA, CAPACIDAD_RUTA + 64

.equ FILTRO_NEGATIVO, 3
.equ OPERACION_LSB, 4
// Hasta 100 caracteres de texto, mas NUL; extraer hasta 101 bytes.
.equ LIMITE_MENSAJE, 100

.equ OPERACION_EXTRAER, 5
