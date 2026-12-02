; ============================================================================
; Trabajo Practico Final - Organizacion del Computador (75.03 / 95.57)
; Alumnos: [mamancayo ezequiel victor] y [Leonel Rolon]
; Descripcion: Codificador y Decodificador Base64
; ============================================================================

global main

section .data
    secuenciaBinariaA   db  0xC4, 0x94, 0x37, 0x95, 0x63, 0xA2, 0x1D, 0x3C 
                        db  0x86, 0xFC, 0x22, 0xA9, 0x3D, 0x7C, 0xA4, 0x51 
                        db  0x63, 0x7C, 0x29, 0x04, 0x93, 0xBB, 0x65, 0x18 
    largoSecuenciaA     db  0x18 ; 24d

    secuenciaImprmibleB db  "vhyAHZucgTUuznwTDciGQ8m4TuvUIyjU"
    largoSecuenciaB     db  0x20 ; 32d

    TablaConversion     db  "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

section .bss
    secuenciaImprimibleA    resb    32
    secuenciaBinariaB       resb    24
    
    ; Vector auxiliar para guardar los 24 bits separados (0 o 1)
    bits24                  resb    24

section .text
main:
    ; ========================================================================
    ; CODIFICACION (De binario a texto imprimible)
    ; ========================================================================
    mov rsi, 0                      ; rsi va a recorrer secuenciaBinariaA de 3 en 3
    mov rdi, 0                      ; rdi va a recorrer secuenciaImprimibleA de 4 en 4

ciclo_codificar:
    movzx rcx, byte [largoSecuenciaA] ; rcx guarda el largo total (24 bytes)
    cmp rsi, rcx                    ; Comparo rsi con el largo para ver si termine
    jge empezar_decodificacion      ; Si rsi llego a 24, paso a la decodificacion

    ; --- Paso 1: Pasar 3 bytes a 24 bits sueltos en el vector bits24 ---
    mov r8, 0                       ; r8 cuenta los bytes del grupo actual (de 0 a 2)
    mov r9, 0                       ; r9 marca la posicion dentro de bits24 (de 0 a 23)

cargar_tres_bytes:
    cmp r8, 3                       ; Verifico si ya cargue los 3 bytes
    jge convertir_a_cuatro_letras

    movzx ax, byte [secuenciaBinariaA + rsi + r8] ; Traigo el byte actual a al
    mov r10, 0                      ; r10 cuenta los 8 bits del byte actual

extraer_ocho_bits:
    cmp r10, 8                      ; Verifico si ya saque los 8 bits del byte
    jge siguiente_byte

    add al, al                      ; Multiplico al por 2 para sacar el bit mas alto al Carry Flag
    jc guardar_bit_uno              ; Si hubo acarreo (CF = 1), el bit es 1

guardar_bit_cero:
    mov byte [bits24 + r9], 0       ; Guardo un 0 en el vector de bits
    jmp avanzar_posicion_bit

guardar_bit_uno:
    mov byte [bits24 + r9], 1       ; Guardo un 1 en el vector de bits

avanzar_posicion_bit:
    inc r9                          ; Avanzo a la siguiente posicion en bits24
    inc r10                         ; Sumo 1 al contador de bits del byte
    jmp extraer_ocho_bits

siguiente_byte:
    inc r8                          ; Paso al siguiente byte del grupo de 3
    jmp cargar_tres_bytes

    ; --- Paso 2 y 3: Leer bits24 de a 6 bits y buscar la letra en la tabla ---
convertir_a_cuatro_letras:
    mov r8, 0                       ; r8 cuenta las letras que voy armando (de 0 a 3)
    mov r9, 0                       ; r9 vuelve al inicio de bits24 (posicion 0)

armar_cuatro_indices:
    cmp r8, 4                       ; Verifico si ya arme las 4 letras
    jge fin_bloque_codificar

    mov rax, 0                      ; rax va a acumular el valor decimal del indice (0 a 63)
    mov r10, 0                      ; r10 cuenta los 6 bits de cada grupo

leer_seis_bits:
    cmp r10, 6                      ; Verifico si ya lei los 6 bits
    jge buscar_caracter_en_tabla

    add al, al                      ; Multiplico el acumulador por 2
    add al, [bits24 + r9]           ; Le sumo el bit actual (0 o 1)

    inc r9                          ; Paso al siguiente bit en bits24
    inc r10                         ; Sumo 1 al contador de 6 bits
    jmp leer_seis_bits

buscar_caracter_en_tabla:
    mov dl, [TablaConversion + rax] ; Uso rax como indice para traer la letra de la tabla
    mov [secuenciaImprimibleA + rdi + r8], dl ; Guardo la letra en el vector de salida

    inc r8                          ; Paso a la siguiente letra del grupo de 4
    jmp armar_cuatro_indices

fin_bloque_codificar:
    add rsi, 3                      ; Avanzo 3 bytes en la entrada binaria
    add rdi, 4                      ; Avanzo 4 lugares en la salida imprimible
    jmp ciclo_codificar


    ; ========================================================================
    ; DECODIFICACION (De texto imprimible a binario)
    ; ========================================================================
empezar_decodificacion:
    mov rsi, 0                      ; rsi va a recorrer secuenciaImprmibleB de 4 en 4
    mov rdi, 0                      ; rdi va a recorrer secuenciaBinariaB de 3 en 3

ciclo_decodificar:
    movzx rcx, byte [largoSecuenciaB] ; rcx guarda el largo total (32 caracteres)
    cmp rsi, rcx                    ; Comparo rsi con el largo para ver si termine
    jge terminar                    ; Si rsi llego a 32, finaliza el programa

    ; --- Paso 1: Buscar 4 letras en la tabla y pasar sus indices a 24 bits ---
    mov r8, 0                       ; r8 cuenta los caracteres del grupo (de 0 a 3)
    mov r9, 0                       ; r9 marca la posicion en bits24 (de 0 a 23)

cargar_cuatro_caracteres:
    cmp r8, 4                       ; Verifico si ya procese los 4 caracteres
    jge convertir_a_tres_bytes

    mov dl, [secuenciaImprmibleB + rsi + r8] ; dl guarda el caracter actual a buscar
    mov rbx, 0                      ; rbx va a recorrer la TablaConversion (de 0 a 63)

buscar_indice_en_tabla:
    cmp rbx, 64                     ; Controlo no pasarme del final de la tabla
    jge terminar
    cmp dl, [TablaConversion + rbx] ; Comparo el caracter con la posicion rbx de la tabla
    je encontre_indice_letra        ; Si son iguales, rbx tiene el indice buscado
    inc rbx                         ; Si no coincide, paso al siguiente indice de la tabla
    jmp buscar_indice_en_tabla

encontre_indice_letra:
    ; bl tiene el indice (de 0 a 63), lo multiplico por 4 para acomodar los 6 bits a la izquierda
    add bl, bl
    add bl, bl

    mov r10, 0                      ; r10 cuenta los 6 bits del indice

extraer_seis_bits:
    cmp r10, 6                      ; Verifico si ya guarde los 6 bits en bits24
    jge siguiente_caracter

    add bl, bl                      ; Multiplico bl por 2 para sacar el bit mas alto al Carry Flag
    jc guardar_bit_indice_uno       ; Si hubo acarreo (CF = 1), el bit es 1

guardar_bit_indice_cero:
    mov byte [bits24 + r9], 0       ; Guardo un 0 en bits24
    jmp avanzar_posicion_decodificar

guardar_bit_indice_uno:
    mov byte [bits24 + r9], 1       ; Guardo un 1 en bits24

avanzar_posicion_decodificar:
    inc r9                          ; Avanzo a la siguiente posicion en bits24
    inc r10                         ; Sumo 1 al contador de 6 bits
    jmp extraer_seis_bits

siguiente_caracter:
    inc r8                          ; Paso al siguiente caracter del grupo de 4
    jmp cargar_cuatro_caracteres

    ; --- Paso 2: Leer bits24 de a 8 bits para armar los 3 bytes originales ---
convertir_a_tres_bytes:
    mov r8, 0                       ; r8 cuenta los bytes que voy armando (de 0 a 2)
    mov r9, 0                       ; r9 vuelve al inicio de bits24 (posicion 0)

armar_tres_bytes:
    cmp r8, 3                       ; Verifico si ya arme los 3 bytes
    jge fin_bloque_decodificar

    mov al, 0                       ; al va a acumular el valor del byte (0 a 255)
    mov r10, 0                      ; r10 cuenta los 8 bits de cada byte

leer_ocho_bits:
    cmp r10, 8                      ; Verifico si ya lei los 8 bits
    jge guardar_byte_decodificado

    add al, al                      ; Multiplico el acumulador por 2
    add al, [bits24 + r9]           ; Le sumo el bit actual (0 o 1)

    inc r9                          ; Paso al siguiente bit en bits24
    inc r10                         ; Sumo 1 al contador de 8 bits
    jmp leer_ocho_bits

guardar_byte_decodificado:
    mov [secuenciaBinariaB + rdi + r8], al ; Guardo el byte armado en el vector de salida
    inc r8                          ; Paso al siguiente byte del grupo de 3
    jmp armar_tres_bytes

fin_bloque_decodificar:
    add rsi, 4                      ; Avanzo 4 caracteres en la entrada imprimible
    add rdi, 3                      ; Avanzo 3 lugares en la salida binaria
    jmp ciclo_decodificar

terminar:
    mov eax, 0
    ret
