; ==========================================================================
; H.E.R.O. - 16 KB, vistos dos veces en el volcado de 32 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x00000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y la direccion de INIT, 0x0041
;   0x0000..0x0004  (4 bytes)
DATA_cabecera:
	defb 041h,042h,041h,000h	; 0000

; ----------------------------------------------------------------------
; DATOS relleno_0004: Doce ceros
;   0x0004..0x0010  (12 bytes)
DATA_relleno_0004:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 0004  ............

; ----------------------------------------------------------------------
; DATOS t_lentitud: Entre 2 elevado a cuanto se divide la velocidad de los
;   bichos en cada uno de los 20 niveles
;   0x0010..0x0024  (20 bytes)
DATA_t_lentitud:
	defb 006h,006h,006h,006h,006h,006h,006h,006h,006h,005h,005h,005h,005h,005h,005h,005h,005h,004h,004h,004h	; 0010  ....................

; ----------------------------------------------------------------------
; DATOS t_rumbo_demo: Hacia donde va la demostracion en cada sala de los
;   niveles 1 a 4 (2 derecha, 8 izquierda)
;   0x0024..0x0038  (20 bytes)
DATA_t_rumbo_demo:
	defb 002h,008h	; 0024
	defb 002h,008h,002h,002h	; 0026
	defb 002h,008h,002h,008h,002h,008h	; 002a
	defb 002h,002h,008h,002h,008h,002h,008h,002h	; 0030  ........

; ======================================================================
; CODIGO 0x0038..0x003b  (3 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== INTERRUPCION Y ARRANQUE =====
; El cartucho ocupa la pagina 0 en lugar de la BIOS: la interrupcion 0x0038 y el arranque 0x0041 son suyos.
; ----------------------------------------------------------------------
interrupcion_z80:		; Vector del modo 1 del Z80
	jp interrupcion		;0038   ; todo el juego corre dentro de la interrupcion

; ----------------------------------------------------------------------
; DATOS t_registros: Los registros 2 a 7 del VDP: nombres 0x1800, colores
;   0x2000, caracteres 0x0000, atributos 0x1C00, sprites 0x3800, fondo negro
;   0x003b..0x0041  (6 bytes)
DATA_t_registros:
	defb 006h,0ffh,003h,038h,007h,000h	; 003b

; ======================================================================
; CODIGO 0x0041..0x0428  (999 bytes)
; ======================================================================


init:		; INIT: la BIOS salta aqui con el cartucho ya puesto en 0x0000
	ld sp,0e000h		;0041   ; la pila, al final de los 8 KB que usa: 0xC000-0xDFFF
	im 1		;0044   ; modo 1: siempre a 0x0038
	xor a			;0046   ; A = 0
	ld (0c03fh),a		;0047   ; aun no hay ningun cuadro acabado
	ei			;004a
	ld de,0c001h		;004b   ; desde 0xC001
	ld c,030h		;004e   ; 48 variables
L_0050:
	call rellena		;0050   ; a cero
	ld a,001h		;0053   ; opcion 1
	ld (0c003h),a		;0055   ; la opcion elegida, 1 a 5
reinicia:		; Vuelta a empezar: apaga la pantalla, borra la RAM y arranca la demostracion o la partida
	ld sp,0e000h		;0058   ; se puede llegar desde dentro de la interrupcion: la pila, de nuevo
	ld b,001h		;005b   ; registro 1 del VDP
	ld c,082h		;005d   ; 16 KB, pantalla apagada y sprites de 16x16
	call pon_registro		;005f   ; al VDP
	ld b,000h		;0062   ; registro 0
	ld c,002h		;0064   ; SCREEN 2
	call pon_registro		;0066   ; al VDP
	call borde_negro		;0069   ; borde y fondo negros
	ld hl,0c031h		;006c   ; desde 0xC031
	ld bc,01fcfh		;006f   ; hasta el final de la RAM de trabajo
L_0072:
	ld (hl),000h		;0072
	inc hl			;0074
	dec bc			;0075   ; siguiente byte
	ld a,b			;0076
	or c			;0077   ; quedan bytes?
	jr nz,L_0072		;0078
	ld hl,DATA_t_registros		;007a   ; los valores de los registros 2 al 7
	ld b,002h		;007d   ; el primero, el registro 2
L_007F:
	ld c,(hl)			;007f
	inc hl			;0080
	push bc			;0081
	push hl			;0082   ; guarda el puntero y la cuenta
	call pon_registro		;0083   ; al VDP
	pop hl			;0086
	pop bc			;0087
	inc b			;0088
	ld a,b			;0089
	cp 008h		;008a   ; hasta el 7
	jr c,L_007F		;008c
	ld a,(0c004h)		;008e   ; FF si los graficos ya estan en la VRAM
	and a			;0091   ; ya estan los graficos cargados?
	jr nz,L_00A0		;0092
	ld hl,00000h		;0094   ; la VRAM entera
	ld de,04000h		;0097   ; los 16 KB
	call rellena_vram		;009a   ; a cero
	call carga_graficos		;009d   ; carga los graficos
L_00A0:
	ld a,(0c004h)		;00a0   ; FF si los graficos ya estan en la VRAM
	and a			;00a3   ; la segunda vez no se repite
	jr nz,L_00BA		;00a4
	ld (0c001h),a		;00a6   ; 0 = partida; FF = demostracion
	ld (0c002h),a		;00a9   ; el nivel en que se empieza
	call pinta_puntos		;00ac   ; el marcador de puntos
	call pinta_nivel		;00af   ; el nivel
	ld a,0ffh		;00b2   ; desde ahora, demostracion
	ld (0c001h),a		;00b4   ; 0 = partida; FF = demostracion
	ld (0c004h),a		;00b7   ; FF si los graficos ya estan en la VRAM
L_00BA:
	ld a,(0c001h)		;00ba   ; 0 = partida; FF = demostracion
	and a			;00bd
	jr z,L_00C9		;00be
	xor a			;00c0   ; la demostracion, en el nivel 1
	ld (0c280h),a		;00c1   ; el nivel, de 0 a 19
	call rotulo_rojo		;00c4   ; las letras del rotulo, rojas
	jr L_00D5		;00c7
L_00C9:
	ld a,(0c002h)		;00c9   ; el nivel en que se empieza
	ld (0c280h),a		;00cc   ; el nivel, de 0 a 19
	call rotulo_blanco		;00cf   ; las letras del rotulo, blancas
	call pinta_activision		;00d2   ; "ACTIVISION" al pie
L_00D5:
	call calla		;00d5   ; calla el PSG
	ld a,007h		;00d8   ; registro 7 del PSG
	out (0a0h),a		;00da
	ld a,09ch		;00dc   ; tonos A y B, y ruido por el C
	out (0a1h),a		;00de
	ld a,006h		;00e0   ; seis cartuchos de dinamita
	ld (0c032h),a		;00e2   ; los cartuchos de dinamita
	ld a,003h		;00e5   ; tres vidas de reserva
	ld (0c031h),a		;00e7   ; las vidas de reserva
	ld a,003h		;00ea   ; dos puntos por unidad de velocidad entre ocho
	ld (0c034h),a		;00ec   ; el divisor del movimiento del heroe
	call prepara_parpadeo		;00ef   ; la tabla del parpadeo
	call empieza_nivel		;00f2   ; prepara el nivel
	call pinta_puntos		;00f5   ; los puntos
	call quita_pausa		;00f8   ; y quita la pausa
espera_cuadro:		; El bucle principal entero: solo dice que el cuadro anterior ya acabo
	ld a,027h		;00fb   ; la interrupcion solo juega un cuadro si lee este 27
	ld (0c03fh),a		;00fd   ; 27 = el cuadro anterior ya acabo
	jr espera_cuadro		;0100   ; para siempre
nivel_siguiente:		; Pasa de nivel. Tras el 20 vuelve al 13 y el marcador pone "PRO"; con la opcion 5 el nivel sale al azar
	ld hl,0c280h		;0102   ; el nivel, de 0 a 19
	ld a,(0c003h)		;0105   ; la opcion elegida, 1 a 5
	cp 005h		;0108   ; la opcion 5 es "PRO"
	jr nz,L_0119		;010a
	ld a,(0c03dh)		;010c   ; el contador de cuadros
	add a,010h		;010f   ; el contador de cuadros hace de azar
L_0111:
	sub 014h		;0111   ; resto de dividir entre 20
	jr nc,L_0111		;0113
	add a,014h		;0115   ; lo deja entre 0 y 19
	jr L_0126		;0117
L_0119:
	ld a,(hl)			;0119
	inc a			;011a   ; el siguiente
	cp 014h		;011b   ; hay 20
	jr c,L_0126		;011d
	ld a,0ffh		;011f   ; a partir de aqui, "PRO"
	ld (0c035h),a		;0121   ; FF = ya se han pasado los 20 niveles
	ld a,00ch		;0124   ; vuelve al nivel 13
L_0126:
	ld (hl),a			;0126
	ld a,(0c001h)		;0127   ; 0 = partida; FF = demostracion
	and a			;012a
	jr z,empieza_nivel		;012b   ; la demostracion no pasa del nivel 4
	ld a,(hl)			;012d
	and 003h		;012e   ; se queda entre 0 y 3
	ld (hl),a			;0130
empieza_nivel:		; Deja a cero lo del nivel y mete al heroe en la primera sala
	ld hl,00010h		;0131   ; cuanto se dividen los movimientos de los bichos
	ld a,(0c280h)		;0134   ; el nivel, de 0 a 19
	call lee_tabla		;0137   ; 6 en los niveles 1 a 9, 5 en los 10 a 17, 4 en los 18 a 20
	ld (0c033h),a		;013a   ; lo lentos que van los bichos en este nivel
	call para_partida		;013d
	xor a			;0140   ; A = 0
	ld (0c039h),a		;0141   ; la cuenta de la dinamita; 0 = no hay
	ld (0c048h),a		;0144   ; FF = parandose
	ld (0c281h),a		;0147   ; la sala
	ld (0c04ah),a		;014a   ; hacia donde mira: 0 derecha, 7 izquierda
	ld (0c258h),a		;014d   ; FF = va en la balsa
	cpl			;0150   ; A = FF
	ld (0c26bh),a		;0151   ; el heroe entra por el aire
	ld (0c25bh),a		;0154   ; FF = no hay suelo bajo los pies
	ld a,006h		;0157
	ld (0c032h),a		;0159   ; los cartuchos de dinamita
	ld de,0c282h		;015c   ; las 16 salas, sin tocar
	ld c,010h		;015f
	xor a			;0161
	call rellena		;0162   ; a cero: ni paredes rotas, ni bichos muertos, ni lamparas apagadas
	ld a,(0c001h)		;0165   ; 0 = partida; FF = demostracion
	and a			;0168
	jr z,L_0170		;0169
	ld a,003h		;016b   ; en la demostracion siempre hay tres vidas
	ld (0c031h),a		;016d   ; las vidas de reserva
L_0170:
	call borde_negro		;0170
	call carga_sprites		;0173
	call entra_en_sala		;0176
	call pinta_nivel		;0179
	call pinta_vidas		;017c
	call pinta_dinamita		;017f
	call dibuja_postura		;0182
	call prepara_heroe		;0185
	jp llena_energia		;0188   ; y que se llene la energia
entra_en_sala:		; Prepara la sala 0xC281: sus paredes, sus bichos y los pedidos para pintarla
	ld de,01c00h		;018b
	ld hl,0c050h		;018e   ; un solo sprite
	ld (hl),0d0h		;0191   ; Y = D0: ninguno a la vista mientras se pinta
	ld c,001h		;0193
	call a_vram		;0195   ; a la VRAM
	xor a			;0198
	ld (0c269h),a		;0199   ; lo quemada que esta la columna izquierda
	ld (0c26ah),a		;019c   ; lo quemada que esta la columna derecha
	ld (0c25ch),a		;019f   ; FF = el tentaculo o el agua lo hunde
	cpl			;01a2   ; A = FF
	ld (0c165h),a		;01a3   ; el paso de las animaciones
	call prepara_sala		;01a6
	call pide_sala		;01a9
	call pide_colores		;01ac
	call prepara_vaivenes		;01af
	call prepara_balsa		;01b2
	call prepara_tentaculo		;01b5   ; si la sala tiene tentaculo
	ld a,(0c001h)		;01b8   ; 0 = partida; FF = demostracion
	and a			;01bb
	ret z			;01bc
	call rumbo_demo		;01bd
	jp mueve_heroe		;01c0
rumbo_demo:		; En la demostracion: hacia donde hay que ir en esta sala, para llegar al minero
	ld hl,DATA_t_primera_sala		;01c3   ; la primera sala de cada nivel
	ld a,(0c280h)		;01c6   ; el nivel, de 0 a 19
	call lee_tabla		;01c9   ; lee el que toca
	ld hl,00024h		;01cc   ; 0x0024: el rumbo de cada sala, 02 derecha y 08 izquierda
	call lee_tabla		;01cf   ; lee el que toca
	ld a,(0c281h)		;01d2   ; la sala
	jp lee_tabla		;01d5   ; lee el que toca
rumbo_tras_bomba:		; En la demostracion: vuelve al rumbo despues de poner o de estallar la dinamita
	ld a,(0c001h)		;01d8   ; 0 = partida; FF = demostracion
	and a			;01db
	ret z			;01dc
	ld a,(0c193h)		;01dd   ; la velocidad horizontal del heroe
	and a			;01e0
	ld a,002h		;01e1   ; hacia la derecha
	jp m,mueve_heroe		;01e3
	ld a,008h		;01e6   ; hacia la izquierda
	jp mueve_heroe		;01e8

; ----------------------------------------------------------------------
; ===== UN CUADRO DEL JUEGO =====
; Lo llama la interrupcion. Primero lo que toca la VRAM, en el retrazado; despues las reglas.
; ----------------------------------------------------------------------
un_cuadro:		; Un cuadro entero del juego
	ld a,(0c04dh)		;01eb   ; FF = en pausa
	and a			;01ee
	jr nz,L_0210		;01ef
	call tareas		;01f1   ; las tareas pesadas de pintar
	ld hl,(0c03dh)		;01f4   ; el contador de cuadros
	inc hl			;01f7
	ld (0c03dh),hl		;01f8   ; el contador de cuadros
	call dinamita		;01fb   ; la dinamita
	call sube_sprites		;01fe   ; los sprites a la VRAM
	call pinta_heroe		;0201   ; el dibujo del heroe
	call pinta_laser		;0204   ; el rayo del laser
	call mueve_helice		;0207   ; la helice
	call mueve_piernas		;020a   ; las piernas
	call tarea_agua		;020d   ; el agua, si no se ha pintado la sala
L_0210:
	call lee_mandos		;0210   ; lee los mandos
	call atiende_mandos		;0213   ; y hace caso de lo que haya cambiado
	ld a,(0c04dh)		;0216   ; en pausa no se mueve nada
	and a			;0219
	ret nz			;021a
	call acelera		;021b   ; coge velocidad andando
	call mueve_todos		;021e   ; los nueve moviles
	call demo		;0221   ; la demostracion
	call anima_bichos		;0224   ; las animaciones de los bichos
	call toca_al_heroe		;0227   ; si algo toca al heroe
	call laser_y_bichos		;022a   ; si el laser toca algo
	call mueve_agua		;022d   ; pide mover el agua
	call cuenta_muerte		;0230   ; la cuenta de la muerte
	call recuento_dinamita		;0233   ; el recuento de la dinamita
	call pared_quemada		;0236   ; la pared quemada con el laser
	call parpadeo_pared		;0239   ; el parpadeo de la pared que mata
	call cierra_pared		;023c   ; la pared que se cierra
	call mensajes		;023f   ; los mensajes de la demostracion
	call mira_suelo		;0242   ; si hay suelo bajo los pies
	call coloca_sprites		;0245   ; coloca los sprites
	call alcance_laser		;0248   ; hasta donde llega el rayo
	call pausa_sola		;024b   ; la pausa sola
	jp sonidos_lentos		;024e   ; y los sonidos
pausa_sola:		; Cada 65.536 cuadros sin tocar nada suma uno; al llegar a 15 pone la pausa
	ld hl,0c03dh		;0251   ; cuando el contador da la vuelta
	ld a,(hl)			;0254
	inc hl			;0255
	or (hl)			;0256
	ret nz			;0257
	ld hl,0c04eh		;0258   ; 65.536 cuadros son 18 minutos
	inc (hl)			;025b
	ld a,(hl)			;025c
	cp 00fh		;025d   ; 15 veces: cuatro horas y media
	jp z,pausa		;025f   ; pausa
	ret			;0262
recuento_dinamita:		; Tras salvar al minero: un cartucho cada 14 cuadros, 50 puntos cada uno, y al siguiente nivel
	ld a,(0c037h)		;0263   ; la espera entre cartucho y cartucho del recuento
	and a			;0266
	ret z			;0267
	dec a			;0268
	ld (0c037h),a		;0269   ; la espera entre cartucho y cartucho del recuento
	ret nz			;026c
	ld a,(0c032h)		;026d   ; ya no quedan
	and a			;0270
	jp z,nivel_siguiente		;0271
	dec a			;0274   ; uno menos
	ld (0c032h),a		;0275   ; los cartuchos de dinamita
	call suena_golpe		;0278   ; el golpe
	call pinta_dinamita		;027b
	ld a,00eh		;027e   ; 14 cuadros hasta el siguiente
	ld (0c037h),a		;0280   ; la espera entre cartucho y cartucho del recuento
	ld de,00050h		;0283   ; 50 puntos
	jp suma_puntos		;0286   ; los puntos
cuenta_muerte:		; La cuenta de 105 cuadros de la muerte
	ld a,(0c25dh)		;0289   ; la cuenta de la muerte
	and a			;028c
	ret z			;028d
	dec a			;028e
	ld (0c25dh),a		;028f   ; la cuenta de la muerte
	jp z,vuelve_a_salir		;0292   ; al llegar a cero, vuelve a salir
	cp 00fh		;0295   ; cuando faltan 15
	ret nz			;0297
	call quita_bicho		;0298   ; quita al bicho que lo ha matado
	jp borra_heroe		;029b   ; y al heroe
parpadeo_pared:		; Pide el parpadeo de la pared que mata, cada ocho cuadros
	ld a,(0c29bh)		;029e   ; la pared que se rompe y como es la sala
	and 002h		;02a1   ; bit 1: en esta sala la pared quema
	ret z			;02a3
	ld a,(0c03dh)		;02a4   ; el contador de cuadros
	and 007h		;02a7   ; cada ocho cuadros
	cp 005h		;02a9
	call z,color_pared		;02ab
	jp pide_parpadeo		;02ae
color_pared:		; Rojo oscuro o rojo vivo, segun el bit 3 del contador
	ld a,(0c29bh)		;02b1   ; la pared que se rompe y como es la sala
	and 002h		;02b4
	ret z			;02b6
	ld a,(0c03dh)		;02b7   ; el contador de cuadros
	and 008h		;02ba
	ld a,060h		;02bc   ; rojo oscuro
	ld c,000h		;02be
	jr nz,L_02C6		;02c0
	ld a,080h		;02c2   ; rojo
	ld c,0ffh		;02c4
L_02C6:
	ld (0c21bh),a		;02c6   ; el color de la pared de en medio
	ld a,c			;02c9
	ld (0c038h),a		;02ca   ; de que color esta la pared que mata
	ret			;02cd
pared_quemada:		; Rompe la columna que lleva 180 pasos de laser
	ld hl,0c269h		;02ce   ; lo quemada que esta la columna izquierda
	ld b,005h		;02d1   ; la columna izquierda: bit 0 de 0xC282
	call quita_columna		;02d3
	ld hl,0c26ah		;02d6   ; lo quemada que esta la columna derecha
	ld b,004h		;02d9   ; la columna derecha: bit 1
quita_columna:		; Si esa columna ya esta quemada, la rompe
	ld a,(hl)			;02db
	cp 0b4h		;02dc   ; 180 pasos de rayo encima
	ret c			;02de
	call suena_explosion		;02df   ; el ruido
	ld (hl),000h		;02e2   ; la cuenta, a cero
	call apunta_hecho		;02e4   ; la apunta como rota
	jp pon_pared		;02e7   ; y la quita de la sala
pon_dinamita:		; Enciende un cartucho a los pies del heroe
	ld a,(0c039h)		;02ea   ; la cuenta de la dinamita; 0 = no hay
	ld hl,0c258h		;02ed   ; en la balsa no se puede
	or (hl)			;02f0   ; una a la vez, y nunca en la balsa
	ret nz			;02f1
	ld a,(0c032h)		;02f2   ; los cartuchos de dinamita
	and a			;02f5
	ret z			;02f6
	ld a,(0c247h)		;02f7   ; la Y del sprite de las piernas
	ld (0c03ch),a		;02fa   ; la altura de la dinamita
	add a,003h		;02fd   ; tres puntos mas abajo que las piernas
	ld (0c279h),a		;02ff   ; la dinamita: Y, X y cuenta
	ld a,(0c248h)		;0302   ; la X del sprite de las piernas
	ld (0c27ah),a		;0305   ; la X de la dinamita
	xor a			;0308
	ld (0c27bh),a		;0309   ; la cuenta del rotulo de la dinamita
	ld (0c03ah),a		;030c   ; si la explosion ya ha roto algo
	ld a,(0c281h)		;030f   ; la sala
	ld (0c03bh),a		;0312   ; en que sala esta la dinamita
	ld a,02eh		;0315   ; 46 cuadros: 0,77 segundos
	ld (0c039h),a		;0317   ; la cuenta de la dinamita; 0 = no hay
	ld hl,0c032h		;031a   ; gasta un cartucho
	dec (hl)			;031d
	call pinta_dinamita		;031e   ; el marcador
	call repinta_a_oscuras		;0321   ; si estaba a oscuras, repinta
	jp suena_mecha		;0324   ; la mecha
dinamita:		; La cuenta de la dinamita: mecha, explosion y destello
	ld a,(0c039h)		;0327   ; la cuenta de la dinamita; 0 = no hay
	and a			;032a
	ret z			;032b   ; no hay dinamita
	dec a			;032c
	ld (0c039h),a		;032d   ; un cuadro menos
	ld hl,DATA_d_mecha		;0330   ; los dibujos de la mecha
	cp 011h		;0333   ; los ultimos 16 cuadros
	jr nc,L_033A		;0335
	ld hl,DATA_d_explosion		;0337   ; los dibujos de la explosion
L_033A:
	push af			;033a
	srl a		;033b   ; un dibujo cada dos cuadros
	and 003h		;033d   ; cuatro dibujos
	call pon_dibujo		;033f   ; a los sprites
	pop af			;0342
	cp 011h		;0343   ; faltan 17: destello blanco
	jr z,L_036A		;0345
	cp 00fh		;0347   ; faltan 15: negro
	jr z,L_0365		;0349
	cp 00ah		;034b   ; faltan 10: blanco
	jr z,L_036A		;034d
	cp 008h		;034f   ; faltan 8: negro
	jr z,L_0365		;0351
	cp 003h		;0353   ; faltan 3: solo si ha roto algo
	jr z,L_035D		;0355
	cp 001h		;0357   ; falta 1: negro
	jr z,L_0365		;0359
	jr L_036D		;035b
L_035D:
	ld a,(0c03ah)		;035d   ; si la explosion ya ha roto algo
	and a			;0360
	jr z,borde_blanco		;0361   ; `jr z` a 0x03A8 desde aqui: otro destello si no ha roto nada
	jr L_036D		;0363
L_0365:
	call borde_negro		;0365   ; borde negro
	jr L_036D		;0368
L_036A:
	call borde_blanco		;036a   ; borde blanco
L_036D:
	ld a,(0c039h)		;036d   ; la cuenta de la dinamita; 0 = no hay
	cp 011h		;0370   ; en el 17 suena la explosion
	call z,suena_explosion		;0372
	ld a,(0c03bh)		;0375   ; en que sala esta la dinamita
	ld c,a			;0378
	ld a,(0c281h)		;0379   ; la sala
	cp c			;037c   ; en otra sala ya no hace nada mas
	ret nz			;037d
	ld a,(0c039h)		;037e   ; la cuenta de la dinamita; 0 = no hay
	cp 018h		;0381   ; un poco antes, la demostracion sigue andando
	jp z,rumbo_tras_bomba		;0383
	cp 00fh		;0386
	jp z,estalla		;0388   ; en el 15, mira a quien ha pillado
	cp 001h		;038b
	jp z,repinta_a_oscuras		;038d   ; en el 1, vuelve la oscuridad
	ret			;0390
remata_dinamita:		; Al caer a la sala de abajo con una dinamita a punto de estallar: hace ya sus destrozos
	ld a,(0c039h)		;0391   ; la cuenta de la dinamita; 0 = no hay
	and a			;0394
	ret z			;0395
	cp 010h		;0396   ; si le quedan 16 o mas, no
	ret c			;0398   ; ya hara sus destrozos cuando toque
	call rompe_pared		;0399   ; la pared
	call dinamita_y_bichos		;039c   ; los bichos
	xor a			;039f
	ld (0c03ah),a		;03a0   ; si la explosion ya ha roto algo
	ret			;03a3
borde_negro:		; Registro 7 del VDP: borde negro
	ld c,001h		;03a4
	jr L_03AA		;03a6
borde_blanco:		; Registro 7 del VDP: borde blanco
	ld c,00fh		;03a8
L_03AA:
	ld b,007h		;03aa   ; el registro 7
	jp pon_registro		;03ac   ; al VDP
estalla:		; Lo que hace la explosion: al heroe, a la pared y a los bichos
	call mata_al_de_al_lado		;03af
	call rompe_pared		;03b2
	jp dinamita_y_bichos		;03b5
mata_al_de_al_lado:		; Si el heroe esta en el suelo, a la misma altura y a menos de 18 puntos, la dinamita lo mata
	ld a,(0c247h)		;03b8   ; la Y del sprite de las piernas
	ld c,a			;03bb
	ld a,(0c03ch)		;03bc   ; la altura de la dinamita
	cp c			;03bf   ; a otra altura no le hace nada
	ret nz			;03c0
	ld a,(0c26bh)		;03c1   ; FF = el heroe va por el aire
	and a			;03c4
	ret nz			;03c5   ; en el aire tampoco
	ld a,(0c244h)		;03c6   ; la X del sprite del heroe
	ld hl,0c27ah		;03c9   ; la X de la dinamita
	sub (hl)			;03cc
	jp p,L_03D2		;03cd   ; sin signo
	neg		;03d0
L_03D2:
	cp 012h		;03d2   ; 18 puntos
	ret nc			;03d4
	ld a,004h		;03d5   ; volvera a salir en el mismo sitio
	ld (0c25fh),a		;03d7   ; donde vuelve a salir; 4 = en el sitio
	xor a			;03da
	jp muere		;03db   ; ningun bicho que quitar
ha_roto_algo:		; La explosion que rompe pared dura tres cuadros menos
	ld a,(0c039h)		;03de   ; la cuenta de la dinamita; 0 = no hay
	sub 003h		;03e1   ; tres cuadros menos
	ld (0c039h),a		;03e3   ; la cuenta de la dinamita; 0 = no hay
	ld a,0ffh		;03e6
	ld (0c03ah),a		;03e8   ; si la explosion ya ha roto algo
	ret			;03eb
repinta_a_oscuras:		; Vuelve a pedir los colores si la lampara esta apagada
	ld a,(0c215h)		;03ec   ; FF = la lampara esta apagada
	and a			;03ef
	ret z			;03f0
	jp pide_colores		;03f1
interrupcion:		; Cada cuadro: el sonido corto siempre, y un cuadro de juego si el anterior ha acabado
	push af			;03f4   ; los registros de lo que se haya interrumpido
	push bc			;03f5
	push de			;03f6
	push hl			;03f7
	push ix		;03f8   ; guarda los dos juegos de registros
	push iy		;03fa
	ex af,af'			;03fc   ; y los del otro juego
	exx			;03fd
	push af			;03fe
	push bc			;03ff
	push de			;0400
	push hl			;0401
	call lee_estado		;0402   ; leer el estado apaga el aviso del VDP
	ld (0c040h),a		;0405   ; el estado del VDP
	ei			;0408   ; desde aqui otra interrupcion puede entrar encima
	call sonidos_cortos		;0409   ; el sonido no espera
	ld a,(0c03fh)		;040c   ; 27 = el cuadro anterior ya acabo
	cp 027h		;040f   ; si el juego no ha vuelto al bucle, este cuadro se lo salta
	ld a,000h		;0411   ; desde ahora hay un cuadro a medias
	ld (0c03fh),a		;0413   ; 27 = el cuadro anterior ya acabo
	call z,un_cuadro		;0416   ; un cuadro de juego
	pop hl			;0419
	pop de			;041a
	pop bc			;041b
	pop af			;041c
	exx			;041d
	ex af,af'			;041e
	pop iy		;041f
	pop ix		;0421
	pop hl			;0423
	pop de			;0424
	pop bc			;0425
	pop af			;0426
	ret			;0427   ; devuelve todo

; ----------------------------------------------------------------------
; DATOS t_rutinas_mando: Las cuatro rutinas de los mandos: fuego, segundo
;   boton, direccion y teclas
;   0x0428..0x0430  (8 bytes)

; ----------------------------------------------------------------------
; ===== LOS MANDOS =====
; ----------------------------------------------------------------------
DATA_t_rutinas_mando:
	defw 00430h,0043ah,004aah,0058bh	; 0428  -> cambia_fuego nada cambia_direccion cambia_tecla

; ======================================================================
; CODIGO 0x0430..0x0581  (337 bytes)
; ======================================================================


cambia_fuego:		; Ha cambiado el fuego
	and a			;0430
	call nz,quita_pausa_si		;0431   ; cualquier tecla quita la pausa
	ld (0c042h),a		;0434   ; el fuego del primer hueco
	jp junta_fuego		;0437
nada:		; El segundo boton no hace nada
	ret			;043a
junta_fuego:		; Junta el fuego de los dos huecos y lo compara con el de antes
	ld hl,0c042h		;043b   ; el fuego del primer hueco
	ld a,(hl)			;043e
	inc hl			;043f
	or (hl)			;0440   ; el otro hueco
	inc hl			;0441
	cp (hl)			;0442
	jr nz,L_044B		;0443   ; igual que antes?
	ret			;0445
suelta_fuego:		; Lo mismo si se ha soltado
	ld a,(0c044h)		;0446   ; el fuego de antes
	and a			;0449
	ret z			;044a
L_044B:
	ld (0c044h),a		;044b   ; el fuego de antes
	ld a,(0c001h)		;044e   ; en la demostracion no se dispara a mano
	and a			;0451
	ret nz			;0452
	ld a,(0c173h)		;0453   ; FF = todo listo, a falta de una tecla
	and a			;0456
	jr z,enciende_laser		;0457
	call arranca_partida		;0459   ; el heroe estaba esperando: empieza la partida
	call haz_direccion		;045c
enciende_laser:		; Laser encendido o apagado
	ld a,(0c172h)		;045f   ; FF = la partida esta parada
	and a			;0462
	ret nz			;0463   ; parado no dispara
	ld a,(0c044h)		;0464   ; el fuego de antes
	and a			;0467
	jp z,apaga_laser		;0468   ; apagado
	jp enciende_rayo		;046b   ; encendido
prueba_dinamita:		; Al pulsar abajo: solo con los pies en el suelo, con cartuchos y fuera de la sala del minero
	ld a,(0c26bh)		;046e   ; FF = el heroe va por el aire
	and a			;0471   ; volando no
	ret nz			;0472
	ld a,(0c032h)		;0473   ; los cartuchos de dinamita
	and a			;0476   ; no queda ninguna
	ret z			;0477
	ld a,(0c281h)		;0478   ; la sala
	ld c,a			;047b
	ld a,(0c29ch)		;047c   ; la sala del minero
	cp c			;047f
	ret z			;0480   ; en la sala del minero no se puede
	ld a,(0c244h)		;0481   ; la X del sprite del heroe
	add a,004h		;0484   ; el pie izquierdo
	ld c,a			;0486
	ld a,(0c243h)		;0487   ; la Y del sprite del heroe
	add a,024h		;048a   ; la altura de los pies
	ld b,a			;048c
	push bc			;048d
	call que_hay		;048e   ; hay suelo?
	pop bc			;0491
	jr c,L_049D		;0492
	ld a,c			;0494
	add a,008h		;0495   ; el pie derecho, ocho puntos mas alla
	ld c,a			;0497
	ld a,b			;0498
	call que_hay		;0499   ; mira que hay
	ret nc			;049c   ; tampoco: nada
L_049D:
	call pon_dinamita		;049d   ; la enciende
	jp rumbo_tras_bomba		;04a0
suelta_direccion:		; Repasa la direccion, si hay alguna
	ld b,000h		;04a3
	ld a,(0c045h)		;04a5   ; la direccion pulsada
	and a			;04a8
	ret z			;04a9
cambia_direccion:		; Ha cambiado la direccion
	and a			;04aa
	call nz,quita_pausa_si		;04ab   ; tambien quita la pausa
	ld c,a			;04ae   ; la nueva
	ld a,b			;04af
	ld (0c046h),a		;04b0   ; de que hueco viene la direccion
	ld a,(0c045h)		;04b3   ; la direccion pulsada
	ld (0c047h),a		;04b6   ; la direccion de antes
	ld a,c			;04b9
	ld (0c045h),a		;04ba   ; la direccion pulsada
	ld a,(0c001h)		;04bd   ; 0 = partida; FF = demostracion
	and a			;04c0
	ret nz			;04c1
	ld a,(0c173h)		;04c2   ; FF = todo listo, a falta de una tecla
	and a			;04c5   ; estaba esperando?
	jr z,haz_direccion		;04c6
	call arranca_partida		;04c8   ; empieza la partida
	call enciende_laser		;04cb
haz_direccion:		; Lo que pide la direccion
	ld a,(0c172h)		;04ce   ; FF = la partida esta parada
	and a			;04d1
	ret nz			;04d2
	ld a,(0c046h)		;04d3   ; de que hueco viene la direccion
	bit 0,a		;04d6
	jr z,L_04E8		;04d8
	ld a,(0c045h)		;04da   ; solo la del hueco 1
	ld c,a			;04dd
	ld a,(0c047h)		;04de   ; la direccion de antes
	cpl			;04e1   ; bits que antes estaban a cero
	and c			;04e2   ; bit 2: abajo, recien pulsado
	bit 2,a		;04e3
	call nz,prueba_dinamita		;04e5
L_04E8:
	ld a,(0c045h)		;04e8   ; la direccion pulsada
mueve_heroe:		; Bit 0 arriba, bit 1 derecha, bit 3 izquierda
	ld c,a			;04eb
	ld a,001h		;04ec
	bit 0,c		;04ee   ; arriba?
	jr nz,L_04F4		;04f0
	neg		;04f2   ; sin pulsar arriba, el empuje baja
L_04F4:
	ld (0c199h),a		;04f4   ; si el empuje sube o baja
	bit 1,c		;04f7   ; derecha?
	ld a,000h		;04f9
	ld b,00fh		;04fb   ; hacia la derecha, 15
	jr nz,L_0507		;04fd
	bit 3,c		;04ff   ; izquierda?
	ld a,007h		;0501
	ld b,0f1h		;0503   ; hacia la izquierda, -15
	jr z,para_heroe		;0505
L_0507:
	ld (0c04ah),a		;0507   ; hacia donde mira: 0 derecha, 7 izquierda
	ld a,b			;050a
	ld (0c193h),a		;050b   ; la velocidad horizontal del heroe
	xor a			;050e
	ld (0c048h),a		;050f   ; FF = parandose
	ld a,(0c258h)		;0512   ; FF = va en la balsa
	and a			;0515
	ret nz			;0516   ; en la balsa no anda
	call dibuja_postura		;0517   ; el dibujo de las piernas
	call prepara_laser		;051a   ; el laser, por el otro lado
	ld a,006h		;051d   ; arranca despacio seis cuadros
	ld (0c049h),a		;051f   ; cuadros hasta coger velocidad
	jp L_052A		;0522
para_heroe:		; Se para, pero acaba el paso
	ld a,0ffh		;0525
	ld (0c048h),a		;0527   ; FF = parandose
L_052A:
	ld c,008h		;052a   ; 8: un punto por cuadro
pon_velocidad:		; Pone C como velocidad, con el signo que tenia
	ld hl,0c193h		;052c   ; la velocidad horizontal del heroe
	ld a,(hl)			;052f
	and a			;0530
	ret z			;0531
	cp 080h		;0532   ; hacia la izquierda?
	ld a,c			;0534
	jr c,L_0539		;0535
	neg		;0537   ; negativa
L_0539:
	ld (hl),a			;0539
	ret			;053a
velocidad_entera:		; 15: casi dos puntos por cuadro
	ld c,00fh		;053b
	jr pon_velocidad		;053d
acelera:		; A los seis cuadros de andar, velocidad entera
	ld a,(0c049h)		;053f   ; cuadros hasta coger velocidad
	and a			;0542
	ret z			;0543
	dec a			;0544
	ld (0c049h),a		;0545   ; cuadros hasta coger velocidad
	ld hl,0c048h		;0548   ; FF = parandose
	or (hl)			;054b
	ret nz			;054c
	jr velocidad_entera		;054d
demo:		; Tras el GAME OVER: los dos segundos de espera y, 2.100 cuadros despues, la demostracion desde el principio
	ld a,(0c001h)		;054f   ; 0 = partida; FF = demostracion
	and a			;0552
	ret z			;0553
	ld a,(0c036h)		;0554   ; la espera antes de atender los mandos
	and a			;0557
	jr z,L_0571		;0558
	dec a			;055a
	ld (0c036h),a		;055b   ; la espera antes de atender los mandos
	ret nz			;055e
	call suelta_direccion		;055f   ; mira los mandos por si acaso
	call suelta_fuego		;0562
	ld a,(0c001h)		;0565   ; 0 = partida; FF = demostracion
	and a			;0568
	ret z			;0569
	ld hl,00834h		;056a   ; 2.100 cuadros: 35 segundos
	ld (0c04bh),hl		;056d   ; lo que le queda a la demostracion
	ret			;0570
L_0571:
	ld hl,(0c04bh)		;0571   ; lo que le queda a la demostracion
	ld a,h			;0574
	or l			;0575
	ret z			;0576
	dec hl			;0577   ; uno menos
	ld (0c04bh),hl		;0578   ; lo que le queda a la demostracion
	ld a,h			;057b
	or l			;057c
	ret nz			;057d
	jp reinicia		;057e   ; se acabo: vuelve a empezar

; ----------------------------------------------------------------------
; DATOS t_nivel_opcion: En que nivel empieza cada opcion: 1, 5, 9, 13 y 17
;   0x0581..0x0586  (5 bytes)
DATA_t_nivel_opcion:
	defb 001h,005h,009h,00dh,011h	; 0581

; ======================================================================
; CODIGO 0x0586..0x0628  (162 bytes)
; ======================================================================


suelta_tecla:		; Ya se puede leer otra tecla
	xor a			;0586
	ld (0c030h),a		;0587   ; la tecla ya se ha atendido
	ret			;058a
cambia_tecla:		; Una tecla de las de fuera del juego: 1 a 6, ESC o STOP
	cp 00fh		;058b   ; ninguna
	jr z,suelta_tecla		;058d
	ld c,a			;058f
	ld a,(0c030h)		;0590   ; la tecla ya se ha atendido
	and a			;0593
	ret nz			;0594   ; una pulsacion, una orden
	ld a,0ffh		;0595
	ld (0c030h),a		;0597   ; la tecla ya se ha atendido
	ld a,(0c001h)		;059a   ; 0 = partida; FF = demostracion
	and a			;059d
	jr z,L_05C3		;059e
	ld a,c			;05a0   ; en la demostracion
	cp 006h		;05a1   ; 6: la misma opcion que la ultima vez
	jr z,misma_opcion		;05a3
	cp 001h		;05a5   ; menos de 1
	ret c			;05a7
	cp 006h		;05a8   ; mas de 5
	ret nc			;05aa
	ld (0c003h),a		;05ab   ; la opcion elegida, 1 a 5
empieza_partida:		; Empieza en el nivel 1, 5, 9, 13 o 17
	dec a			;05ae   ; las opciones van de 1 a 5
	ld hl,DATA_t_nivel_opcion		;05af   ; niveles 1, 5, 9, 13 y 17
	call lee_tabla		;05b2   ; lee el que toca
	dec a			;05b5   ; el nivel, desde 0
	ld (0c002h),a		;05b6   ; el nivel en que se empieza
	xor a			;05b9
	ld (0c001h),a		;05ba   ; 0 = partida; FF = demostracion
	call quita_pausa_si		;05bd
	jp reinicia		;05c0   ; todo de nuevo, ya en partida
L_05C3:
	ld a,c			;05c3   ; en la partida
	cp 00ah		;05c4   ; ESC: pausa
	jr z,pausa_o_sigue		;05c6
	sub 00bh		;05c8   ; STOP: abandona
	ret nz			;05ca
	ld (0c031h),a		;05cb   ; sin vidas
	ld (0c2bch),a		;05ce   ; FF = en esta sala la pared se cierra
	ld (0c16ah),a		;05d1   ; FF = el heroe esta entrando
	ld (0c173h),a		;05d4   ; FF = todo listo, a falta de una tecla
	ld (0c25dh),a		;05d7   ; la cuenta de la muerte
	call quita_pausa_si		;05da
	call fin_de_partida		;05dd   ; acaba la partida
	ld a,001h		;05e0   ; y sin espera
	ld (0c036h),a		;05e2   ; la espera antes de atender los mandos
	ret			;05e5
pausa_o_sigue:		; ESC pone la pausa y la quita
	ld a,(0c04dh)		;05e6   ; FF = en pausa
	and a			;05e9   ; estaba puesta?
	jp z,pausa		;05ea
	jp quita_pausa_si		;05ed
misma_opcion:		; La tecla 6 repite la ultima opcion
	ld a,(0c003h)		;05f0   ; la opcion elegida, 1 a 5
	jr empieza_partida		;05f3
quita_pausa_si:		; La quita si estaba puesta
	push af			;05f5
	push bc			;05f6
	xor a			;05f7
	ld (0c04eh),a		;05f8   ; la cuenta de la pausa sola
	ld a,(0c04dh)		;05fb   ; la pausa sola vuelve a contar desde cero
	and a			;05fe
	call nz,quita_pausa		;05ff
	pop bc			;0602
	pop af			;0603
	ret			;0604
pausa:		; Salta a poner la pausa
	jp pon_pausa		;0605
quita_pausa:		; Enciende la pantalla y sigue
	ld b,001h		;0608   ; registro 1
	ld c,0a2h		;060a   ; sigue apagada: la enciende la tarea 0x1307
	call pon_registro		;060c   ; al VDP
	xor a			;060f
	ld (0c04dh),a		;0610   ; FF = en pausa
	jp pide_encender		;0613
pon_pausa:		; Pantalla negra y silencio
	call borde_negro		;0616
	ld b,001h		;0619
	ld c,0a2h		;061b   ; pantalla apagada
	call pon_registro		;061d   ; al VDP
	ld a,0ffh		;0620
	ld (0c04dh),a		;0622   ; FF = en pausa
	jp calla_canales		;0625   ; calla el PSG

; ----------------------------------------------------------------------
; DATOS t_mandos: Que variable (desde 0xC007) mira cada rutina, dos por rutina
;   0x0628..0x0631  (9 bytes)
DATA_t_mandos:
	defb 002h,007h,005h,00ah,003h,008h,006h,00bh	; 0628  ........
	defb 000h	; 0630

; ======================================================================
; CODIGO 0x0631..0x070e  (221 bytes)
; ======================================================================


atiende_mandos:		; Compara cada mando con el cuadro anterior y llama a su rutina si ha cambiado
	ld hl,DATA_t_mandos		;0631   ; que variables mirar, por parejas
	ld ix,DATA_t_rutinas_mando		;0634   ; las cuatro rutinas
L_0638:
	ld b,000h		;0638
L_063A:
	ld a,(hl)			;063a
	and a			;063b   ; fin de la lista
	jr z,L_0669		;063c
	inc hl			;063e
	push hl			;063f
	ld hl,0c007h		;0640   ; las ordenes de los mandos
	call lee_tabla		;0643   ; su valor de ahora
	ld de,0001dh		;0646   ; 0x1D mas alla, el del cuadro anterior
	add hl,de			;0649
	cp (hl)			;064a   ; igual?
	jr z,L_065C		;064b
	ld e,(ix+000h)		;064d   ; la rutina
	ld d,(ix+001h)		;0650
	push bc			;0653
	push ix		;0654
	call salta_a_DE		;0656   ; salta a ella con el valor en A
	pop ix		;0659
	pop bc			;065b
L_065C:
	pop hl			;065c
	inc b			;065d   ; dos por clase
	ld a,b			;065e
	cp 002h		;065f
	jr c,L_063A		;0661
	inc ix		;0663   ; la siguiente rutina
	inc ix		;0665
	jr L_0638		;0667
L_0669:
	ld hl,0c009h		;0669   ; lo de ahora
	ld de,0c026h		;066c   ; sera lo de antes
	ld bc,0000ah		;066f
	ldir		;0672   ; en el cuadro que viene
	ret			;0674
lee_mandos:		; El mando 1 y el teclado
	xor a			;0675
	ld (0c04fh),a		;0676   ; todo lo pulsado en el mando
	ld ix,0c00ch		;0679   ; el mando de este cuadro
	ld c,08fh		;067d   ; registro 15 del PSG: elige el mando 1
	call lee_mando		;067f
	xor a			;0682
	out (0aah),a		;0683   ; fila 0: los numeros
	in a,(0a9h)		;0685
	cpl			;0687   ; un uno es tecla pulsada
	srl a		;0688   ; fuera el 0
	ld bc,00601h		;068a   ; del 1 al 6
L_068D:
	srl a		;068d
	jr c,L_0699		;068f
	inc c			;0691
	djnz L_068D		;0692
	call suelta_tecla		;0694   ; ninguna
	ld c,00fh		;0697   ; 0F: ninguna
L_0699:
	ld a,007h		;0699   ; fila 7
	out (0aah),a		;069b
	in a,(0a9h)		;069d   ; las ocho teclas
	cp 0efh		;069f   ; bit 4
	jr nz,L_06A7		;06a1   ; STOP
	ld c,00bh		;06a3   ; 0B: abandonar
	jr L_06AD		;06a5   ; a la lista
L_06A7:
	cp 0fbh		;06a7   ; ESC
	jr nz,L_06AD		;06a9
	ld c,00ah		;06ab   ; 0A: pausa
L_06AD:
	ld (ix+001h),c		;06ad   ; la tecla
	ld a,(0c04fh)		;06b0   ; todo lo pulsado en el mando
	and a			;06b3
	ret nz			;06b4   ; con algo en el mando, el teclado no cuenta
	ld a,008h		;06b5   ; fila 8: espacio y flechas
	out (0aah),a		;06b7
	in a,(0a9h)		;06b9   ; las ocho teclas
	cpl			;06bb   ; un uno es pulsada
	ld c,a			;06bc
	and 001h		;06bd   ; bit 0: el espacio
	ld (ix+002h),a		;06bf   ; el fuego
	ld a,c			;06c2
	srl a		;06c3   ; las flechas, abajo
	srl a		;06c5
	srl a		;06c7
	srl a		;06c9
	ld c,a			;06cb
	and 009h		;06cc   ; izquierda y derecha a la vez
	cp 009h		;06ce
	ld a,c			;06d0
	jr nz,L_06D5		;06d1   ; no: tal cual
	and 006h		;06d3   ; se anulan
L_06D5:
	ld hl,DATA_t_bits_teclado		;06d5   ; de bits del teclado a los del juego
	call lee_tabla		;06d8   ; lee el que toca
	ld (ix+003h),a		;06db   ; la direccion
	ret			;06de
lee_mando:		; Las seis lineas del mando
	ld a,00fh		;06df   ; registro 15
	out (0a0h),a		;06e1   ; lo elige en el PSG
	ld a,c			;06e3   ; C elige el mando
	out (0a1h),a		;06e4
	ld a,00eh		;06e6   ; registro 14
	out (0a0h),a		;06e8
	in a,(0a2h)		;06ea   ; lee el mando
	cpl			;06ec   ; un uno es pulsado
	and 03fh		;06ed   ; seis lineas
	ld c,a			;06ef
	ld hl,0c04fh		;06f0   ; todo lo pulsado en el mando
	or (hl)			;06f3   ; junta todo lo pulsado
	ld (hl),a			;06f4
	ld a,c			;06f5
	and 010h		;06f6   ; el primer boton
	ld (ix+002h),a		;06f8   ; bit 4: el primer boton
	ld a,c			;06fb
	and 020h		;06fc   ; el segundo
	ld (ix+005h),a		;06fe   ; bit 5: el segundo
	ld a,c			;0701   ; las cuatro direcciones
	and 00fh		;0702   ; cuatro bits
	ld hl,DATA_t_bits_mando		;0704   ; de bits del mando a los del juego
	call lee_tabla		;0707   ; lee el que toca
	ld (ix+003h),a		;070a   ; la direccion
	ret			;070d

; ----------------------------------------------------------------------
; DATOS t_bits_mando: De las direcciones del mando a las del juego: 1 arriba,
;   2 derecha, 4 abajo, 8 izquierda
;   0x070e..0x071e  (16 bytes)
DATA_t_bits_mando:
	defb 000h,001h,004h,005h,008h,009h,00ch,00dh,002h,003h,006h,007h,00ah,00bh,00eh,00fh	; 070e  ................

; ----------------------------------------------------------------------
; DATOS t_bits_teclado: De las flechas a las direcciones del juego
;   0x071e..0x072e  (16 bytes)
DATA_t_bits_teclado:
	defb 000h,008h,001h,009h,004h,00ch,005h,00dh,002h,00ah,003h,00bh,006h,00eh,007h,00fh	; 071e  ................

; ======================================================================
; CODIGO 0x072e..0x080a  (220 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== UTILIDADES, MARCADOR Y VRAM =====
; ----------------------------------------------------------------------
lee_tabla:		; HL += A y A = (HL)
	add a,l			;072e
	ld l,a			;072f
	jr nc,L_0733		;0730
	inc h			;0732   ; pasa de pagina
L_0733:
	ld a,(hl)			;0733
	ret			;0734
rellena:		; C bytes con A desde DE
	push bc			;0735
	ld b,c			;0736
L_0737:
	ld (de),a			;0737
	inc de			;0738
	djnz L_0737		;0739
	pop bc			;073b
	ret			;073c
repite_bloque:		; Copia B veces los C bytes de DE a continuacion
	push bc			;073d
	push hl			;073e
	ld l,c			;073f
	ld h,000h		;0740   ; el largo de una copia
	push de			;0742
	ex de,hl			;0743   ; HL queda C bytes atras
	and a			;0744
	sbc hl,de		;0745
	pop de			;0747
L_0748:
	push bc			;0748   ; una copia
	ld b,000h		;0749
	push hl			;074b
	ldir		;074c
	pop hl			;074e
	pop bc			;074f
	djnz L_0748		;0750
	pop hl			;0752
	pop bc			;0753
	ret			;0754
descomprime_en:		; Descomprime en DE lo que haya en HL; C = cuantos bytes
	push de			;0755
	jr L_075C		;0756
descomprime:		; Lo mismo, en la memoria intermedia
	push de			;0758
	ld de,0c050h		;0759   ; la memoria intermedia
L_075C:
	ld a,(hl)			;075c   ; la cuenta
	inc hl			;075d
	and a			;075e   ; un cero acaba
	jr z,L_0776		;075f
	bit 7,a		;0761   ; bit 7: bytes sueltos
	jr nz,L_076D		;0763
	ld c,a			;0765   ; un byte repetido
	ld a,(hl)			;0766
	inc hl			;0767
	call rellena		;0768
	jr L_075C		;076b
L_076D:
	and 07fh		;076d   ; cuantos sueltos
	ld c,a			;076f
	ld b,000h		;0770
	ldir		;0772
	jr L_075C		;0774
L_0776:
	push hl			;0776   ; HL queda detras del cero
	ld hl,03fb0h		;0777   ; -0xC050: el largo, en C
	add hl,de			;077a
	ld c,l			;077b
	pop hl			;077c
	pop de			;077d
	ret			;077e
copia_8:		; Ocho bytes de HL a la VRAM
	push bc			;077f
	push hl			;0780
	ld c,008h		;0781
	jr L_0790		;0783
copia_48:		; Cuarenta y ocho bytes de HL a la VRAM
	push bc			;0785
	push hl			;0786
	ld c,030h		;0787
	jr L_0790		;0789
a_vram:		; C bytes de la memoria intermedia a la VRAM (DE); DE queda detras
	push bc			;078b
	push hl			;078c
	ld hl,0c050h		;078d   ; la memoria intermedia
L_0790:
	push de			;0790   ; el destino
	ld b,000h		;0791
	push bc			;0793
	push ix		;0794
	di			;0796   ; sin interrupciones entre la direccion y los datos
	call copia_vram		;0797
	ei			;079a
	pop ix		;079b
	pop bc			;079d
	pop hl			;079e
	add hl,bc			;079f   ; DE avanza lo copiado
	ex de,hl			;07a0
	pop hl			;07a1
	pop bc			;07a2
	ret			;07a3
suma_puntos:		; Suma DE en BCD (E las dos cifras bajas) y da una vida cada 20.000
	ld a,(0c001h)		;07a4   ; 0 = partida; FF = demostracion
	ld hl,0c153h		;07a7   ; en la demostracion o pasado el millon, nada
	or (hl)			;07aa
	ret nz			;07ab
	ld hl,0c150h		;07ac   ; las dos cifras bajas
	ld c,a			;07af
	ld a,e			;07b0   ; sin acarreo
	and a			;07b1
	call suma_bcd		;07b2
	ld a,d			;07b5   ; las dos de en medio
	call suma_bcd		;07b6
	ld a,000h		;07b9   ; y las dos altas
	call suma_bcd		;07bb
	ld a,c			;07be   ; se ha pasado de 999.999
	bit 0,a		;07bf
	jr z,L_07C8		;07c1
	ld a,0ffh		;07c3
	ld (0c153h),a		;07c5   ; FF = se ha pasado del millon
L_07C8:
	ld a,c			;07c8   ; ha cambiado la quinta cifra
	bit 1,a		;07c9
	jr z,L_07E4		;07cb
	ld a,(0c152h)		;07cd   ; par: 20.000, 40.000...
	bit 0,a		;07d0
	jr nz,L_07E4		;07d2
	ld a,(0c031h)		;07d4   ; como mucho seis
	cp 006h		;07d7
	jr nc,L_07E4		;07d9
	inc a			;07db   ; una vida mas
	ld (0c031h),a		;07dc   ; las vidas de reserva
	push bc			;07df
	call pinta_vidas		;07e0
	pop bc			;07e3
L_07E4:
	jr pinta_puntos		;07e4
suma_bcd:		; Dos cifras; guarda el acarreo en C
	adc a,(hl)			;07e6
	daa			;07e7   ; en decimal
	ld (hl),a			;07e8
	rl c		;07e9   ; el acarreo, a C
	ld b,c			;07eb
	srl b		;07ec   ; y de vuelta al acarreo
	inc hl			;07ee
	ret			;07ef
pinta_puntos:		; Las seis cifras, o "!!!!!!" al pasar del millon
	ld a,(0c001h)		;07f0   ; 0 = partida; FF = demostracion
	and a			;07f3
	ret nz			;07f4
	ld a,(0c153h)		;07f5   ; FF = se ha pasado del millon
	and a			;07f8
	jr nz,$+20		;07f9
	ld ix,01ab2h		;07fb   ; donde van
	ld de,0c056h		;07ff   ; seis cifras de la memoria intermedia
	ld hl,0c150h		;0802   ; seis cifras
	ld c,006h		;0805
	jp pinta_cifras		;0807

; ----------------------------------------------------------------------
; DATOS r_millon: Comprimido: seis signos de admiracion
;   0x080a..0x080d  (3 bytes)
DATA_r_millon:
	defb 006h,00ch,000h	; 080a

; ======================================================================
; CODIGO 0x080d..0x083f  (50 bytes)
; ======================================================================


pinta_millon:		; Seis signos de admiracion
	ld hl,DATA_r_millon		;080d
	ld de,01ab2h		;0810   ; direccion de la VRAM
	jp descomprime_a_vram		;0813   ; a la VRAM
pinta_nivel:		; El numero del nivel, o "PRO"
	ld a,(0c001h)		;0816   ; 0 = partida; FF = demostracion
	and a			;0819
	ret nz			;081a
	ld a,(0c035h)		;081b   ; FF = ya se han pasado los 20 niveles
	and a			;081e
	jr nz,$+36		;081f
	ld a,(0c003h)		;0821   ; la opcion elegida, 1 a 5
	cp 005h		;0824   ; opcion 5
	jr z,$+29		;0826
	ld hl,0c154h		;0828   ; el nivel en BCD
	ld a,(0c280h)		;082b   ; en decimal
	inc a			;082e
	call a_bcd		;082f
	ld (hl),a			;0832
	ld ix,01aach		;0833   ; a la izquierda de las vidas
	ld de,0c052h		;0837   ; dos cifras de la memoria intermedia
	ld c,002h		;083a
	jp pinta_cifras		;083c

; ----------------------------------------------------------------------
; DATOS r_pro: Comprimido: los dos caracteres de "PRO"
;   0x083f..0x0843  (4 bytes)
DATA_r_pro:
	defb 082h,014h,015h,000h	; 083f

; ======================================================================
; CODIGO 0x0843..0x09f6  (435 bytes)
; ======================================================================


pinta_pro:		; "PRO"
	ld hl,DATA_r_pro		;0843
	ld de,01aach		;0846   ; direccion de la VRAM
	jp descomprime_a_vram		;0849   ; a la VRAM
pinta_cifras:		; C cifras BCD de HL a la VRAM (IX), sin ceros a la izquierda
	ld b,c			;084c
	srl b		;084d   ; dos cifras por byte
	xor a			;084f
L_0850:
	rrd		;0850   ; una cifra
	dec de			;0852
	ld (de),a			;0853   ; a la memoria intermedia, de atras adelante
	rrd		;0854
	dec de			;0856
	ld (de),a			;0857   ; la otra
	rrd		;0858   ; el byte vuelve a su sitio
	inc hl			;085a   ; las dos siguientes
	djnz L_0850		;085b
	push bc			;085d
	ld b,c			;085e
	ld c,000h		;085f   ; la primera que no sea cero
L_0861:
	dec b			;0861   ; la ultima se pinta siempre
	jr z,L_086A		;0862
	ld a,(de)			;0864   ; cero a la izquierda?
	or c			;0865   ; ya ha salido alguna?
	jr z,L_086F		;0866
	ld c,0ffh		;0868   ; desde aqui se pintan todas
L_086A:
	ld a,(de)			;086a
	add a,002h		;086b   ; los caracteres de las cifras van desde el 2
	jr L_0871		;086d
L_086F:
	ld a,000h		;086f   ; hueco
L_0871:
	ld (de),a			;0871   ; a la memoria intermedia
	inc de			;0872
	inc b			;0873
	djnz L_0861		;0874
	pop bc			;0876
	push ix		;0877
	pop de			;0879   ; el sitio
	jp a_vram		;087a   ; a la VRAM
a_bcd:		; A = B en decimal
	ld b,a			;087d
	xor a			;087e
L_087F:
	add a,001h		;087f   ; uno mas
	daa			;0881   ; en decimal
	djnz L_087F		;0882
	ret			;0884
pinta_iconos:		; Seis huecos en dos medias filas: C o nada, segun B
	push bc			;0885
	ld a,b			;0886
	ld b,006h		;0887
	ld hl,0c050h		;0889   ; la memoria intermedia
L_088C:
	cp 006h		;088c
	jr c,L_0893		;088e
	ld (hl),c			;0890   ; lleno
	jr L_0895		;0891
L_0893:
	ld (hl),000h		;0893   ; vacio
L_0895:
	inc hl			;0895
	inc a			;0896
	djnz L_088C		;0897
	ld (hl),000h		;0899   ; el septimo, siempre vacio
	ld c,007h		;089b
	call a_vram		;089d   ; a la VRAM
	pop bc			;08a0
	ret			;08a1
pinta_vidas:		; Las vidas de reserva: caracteres 16 y 17
	ld a,(0c031h)		;08a2   ; las vidas de reserva
	ld b,a			;08a5
	ld c,016h		;08a6   ; la cabeza
	ld de,01a68h		;08a8   ; direccion de la VRAM
	call pinta_iconos		;08ab
	inc c			;08ae   ; el cuerpo
	ld de,01a88h		;08af   ; direccion de la VRAM
	jp pinta_iconos		;08b2
pinta_dinamita:		; Los cartuchos: caracteres 18 y 19
	ld a,(0c032h)		;08b5   ; los cartuchos de dinamita
	ld b,a			;08b8
	ld c,018h		;08b9
	ld de,01a72h		;08bb   ; direccion de la VRAM
	call pinta_iconos		;08be
	inc c			;08c1   ; la fila de abajo
	ld de,01a92h		;08c2   ; direccion de la VRAM
	jp pinta_iconos		;08c5
pinta_energia:		; La barra de energia: 13 caracteres, 104 puntos
	ld a,(0c174h)		;08c8   ; la energia
	ld hl,0c050h		;08cb   ; la memoria intermedia
	ld c,00dh		;08ce   ; trece caracteres
	ld b,a			;08d0
	and 007h		;08d1   ; los puntos sueltos
	sra b		;08d3
	sra b		;08d5   ; entre ocho
	sra b		;08d7
	jr z,L_08E1		;08d9   ; ninguno entero
L_08DB:
	ld (hl),01ch		;08db   ; caracteres llenos
	inc hl			;08dd
	dec c			;08de   ; uno menos
	djnz L_08DB		;08df
L_08E1:
	ld (hl),01bh		;08e1   ; el del borde
	inc hl			;08e3
	dec c			;08e4
	jr z,L_08ED		;08e5   ; ya estan los trece
	ld b,c			;08e7
L_08E8:
	ld (hl),01ah		;08e8   ; y vacios
	inc hl			;08ea
	djnz L_08E8		;08eb   ; hasta trece
L_08ED:
	ld de,01a4bh		;08ed   ; al panel
	ld c,00dh		;08f0   ; trece
	push af			;08f2
	call a_vram		;08f3   ; a la VRAM
	pop af			;08f6
	ld hl,0c050h		;08f7   ; la memoria intermedia
	ld c,000h		;08fa   ; el dibujo del borde: tantos puntos como sobren
	and a			;08fc
	jr z,L_0905		;08fd   ; justo en el borde: vacio
	ld b,a			;08ff
L_0900:
	scf			;0900
	rr c		;0901   ; un punto
	djnz L_0900		;0903   ; tantos como sobren
L_0905:
	ld b,005h		;0905   ; cinco filas
L_0907:
	ld (hl),c			;0907   ; cinco filas iguales
	inc hl			;0908
	djnz L_0907		;0909
	ld de,010d8h		;090b   ; el caracter 1B del ultimo tercio
	ld c,005h		;090e   ; cinco bytes
	jp a_vram		;0910   ; a la VRAM
lee_estado:		; El estado del VDP; leerlo borra el aviso
	in a,(099h)		;0913
	ret			;0915
pon_registro:		; Registro B del VDP = C
	ld a,c			;0916
	out (099h),a		;0917
	ld a,b			;0919   ; bit 7: es un registro
	or 080h		;091a
	out (099h),a		;091c
	ret			;091e
rellena_vram:		; DE bytes de la VRAM desde HL con A
	ld b,a			;091f
	ld a,l			;0920
	out (099h),a		;0921
	ld a,h			;0923
	or 040h		;0924   ; bit 6: escribir
	out (099h),a		;0926
L_0928:
	ld a,b			;0928   ; el dato
	out (098h),a		;0929
	dec de			;092b
	ld a,e			;092c
	or d			;092d
	jr nz,L_0928		;092e
	ret			;0930
copia_vram:		; BC bytes de HL a la VRAM (DE)
	ld a,e			;0931
	out (099h),a		;0932
	ld a,d			;0934
	or 040h		;0935
	out (099h),a		;0937
	ld e,b			;0939   ; la cuenta, al reves para `outi`
	ld b,c			;093a
	ld c,098h		;093b
L_093D:
	outi		;093d   ; un byte
	nop			;093f   ; aire para el VDP
	nop			;0940
	jp nz,L_093D		;0941
	dec e			;0944
	jp p,L_093D		;0945   ; las paginas que falten
	ret			;0948

; ----------------------------------------------------------------------
; ===== LOS SONIDOS =====
; No hay partituras: ocho efectos, cada uno con su interruptor (0xC155-0xC15C) y su paso.
; ----------------------------------------------------------------------
calla:		; Apaga los tres canales y los ocho efectos
	call calla_canales		;0949
	ld de,0c155h		;094c   ; suena la carga de energia
	ld c,008h		;094f   ; los ocho interruptores
	xor a			;0951
	jp rellena		;0952
sonidos_lentos:		; Los efectos que van al ritmo del juego
	ld a,(0c04dh)		;0955   ; FF = en pausa
	and a			;0958
	ret nz			;0959
	call sigue_carga		;095a   ; la carga de energia
	call sigue_pitido		;095d   ; el pitido
	call sigue_muerte		;0960   ; la muerte
	jp sigue_golpe		;0963   ; el golpe
sonidos_cortos:		; Los que suenan aunque el juego se salte el cuadro
	ld a,(0c04dh)		;0966   ; FF = en pausa
	and a			;0969
	ret nz			;096a
	call sigue_laser		;096b   ; el laser
	call sigue_explosion		;096e   ; la explosion
	call sigue_helice		;0971   ; la helice
	jp sigue_mecha		;0974   ; la mecha
suena_golpe:		; Un cartucho del recuento: ruido que se apaga
	ld a,(0c001h)		;0977   ; 0 = partida; FF = demostracion
	and a			;097a
	ret nz			;097b
	cpl			;097c
	ld (0c15ch),a		;097d   ; suena el golpe del recuento
	ld a,0fch		;0980   ; empieza en -4: cuatro cuadros a todo volumen
	ld (0c164h),a		;0982   ; el paso del golpe
	ld c,002h		;0985
	ld de,01b00h		;0987   ; periodo de ruido 1B
	call pon_ruido		;098a   ; el periodo del ruido
	jp pon_volumen		;098d   ; volumen maximo
sigue_golpe:
	ld a,(0c15ch)		;0990   ; suena el golpe del recuento
	and a			;0993
	ret z			;0994
	ld hl,0c164h		;0995   ; el paso del golpe
	inc (hl)			;0998   ; un paso
	ld a,(hl)			;0999
	srl a		;099a   ; medio punto por cuadro
	jp p,L_09A0		;099c
	xor a			;099f   ; al principio, el maximo
L_09A0:
	ld e,a			;09a0
	ld c,002h		;09a1
	call pon_volumen		;09a3   ; el volumen
	ld a,e			;09a6
	sub 00fh		;09a7   ; hasta el silencio
	ret nz			;09a9
	ld (0c15ch),a		;09aa   ; suena el golpe del recuento
	ret			;09ad
suena_muerte:		; Tono grave por el canal A
	ld a,(0c001h)		;09ae   ; 0 = partida; FF = demostracion
	and a			;09b1
	ret nz			;09b2
	ld (0c163h),a		;09b3   ; el paso de la muerte
	cpl			;09b6
	ld (0c15bh),a		;09b7   ; suena la muerte
	ld c,000h		;09ba   ; canal A
	ld e,000h		;09bc
	ld hl,0011ch		;09be   ; 394 Hz: 0x11C
	call pon_tono		;09c1   ; el tono
	jp pon_volumen		;09c4   ; el volumen
calla_muerte:
	xor a			;09c7
	ld (0c15bh),a		;09c8   ; suena la muerte
	ld c,a			;09cb
	ld e,00fh		;09cc
	jp pon_volumen		;09ce   ; el volumen
sigue_muerte:		; El volumen baja un punto cada 16 cuadros y tiembla cada cuatro
	ld a,(0c15bh)		;09d1   ; suena la muerte
	and a			;09d4
	ret z			;09d5
	ld hl,0c163h		;09d6   ; el paso de la muerte
	inc (hl)			;09d9
	ld a,(hl)			;09da   ; entre 16
	srl a		;09db
	srl a		;09dd
	srl a		;09df
	srl a		;09e1
	ld c,a			;09e3
	ld a,(0c163h)		;09e4   ; cuatro pasos
	and 003h		;09e7
	ld hl,DATA_t_temblor_muerte		;09e9   ; 07, 04, 02 y 00
	call lee_tabla		;09ec   ; lee el que toca
	add a,c			;09ef   ; mas la caida
	ld e,a			;09f0
	ld c,000h		;09f1
	jp pon_volumen		;09f3   ; el volumen

; ----------------------------------------------------------------------
; DATOS t_temblor_muerte: Lo que se le quita al volumen en el tono de la
;   muerte
;   0x09f6..0x09fa  (4 bytes)
DATA_t_temblor_muerte:
	defb 007h,004h,002h,000h	; 09f6

; ======================================================================
; CODIGO 0x09fa..0x0a27  (45 bytes)
; ======================================================================


suena_mecha:		; La mecha: ruido 04 con el volumen al azar de una tabla
	ld a,(0c001h)		;09fa   ; 0 = partida; FF = demostracion
	and a			;09fd
	ret nz			;09fe
	ld (0c159h),a		;09ff   ; suena la helice
	cpl			;0a02
	ld (0c15ah),a		;0a03   ; suena la mecha
	ld c,002h		;0a06
	ld de,00404h		;0a08   ; ruido 04 y volumen 11 de salida
	call pon_ruido		;0a0b   ; el periodo del ruido
	jp pon_volumen		;0a0e   ; el volumen
sigue_mecha:
	ld a,(0c15ah)		;0a11   ; suena la mecha
	and a			;0a14
	ret z			;0a15
	ld a,(0c03dh)		;0a16   ; el contador de cuadros
	and 00fh		;0a19   ; un valor por cuadro
	ld hl,DATA_t_mecha		;0a1b   ; los 16 volumenes
	call lee_tabla		;0a1e   ; lee el que toca
	ld e,a			;0a21
	ld c,002h		;0a22
	jp pon_volumen		;0a24   ; el volumen

; ----------------------------------------------------------------------
; DATOS t_mecha: Lo que se le quita al volumen de la mecha, un valor por
;   cuadro
;   0x0a27..0x0a37  (16 bytes)
DATA_t_mecha:
	defb 001h,004h,008h,002h,002h,006h,004h,009h,001h,006h,003h,004h,001h,004h,007h,003h	; 0a27  ................

; ======================================================================
; CODIGO 0x0a37..0x0a8c  (85 bytes)
; ======================================================================


suena_helice:		; La helice, si el canal C esta libre
	ld a,(0c001h)		;0a37   ; 0 = partida; FF = demostracion
	ld hl,0c159h		;0a3a   ; suena la helice
	or (hl)			;0a3d
	inc hl			;0a3e
	or (hl)			;0a3f   ; ni la mecha, ni la propia helice
	ld hl,0c157h		;0a40   ; suena la explosion
	or (hl)			;0a43   ; ni la explosion
	ret nz			;0a44
	ld (0c162h),a		;0a45   ; el paso de la helice
	cpl			;0a48
	ld (0c159h),a		;0a49   ; suena la helice
	ld c,002h		;0a4c
	ld de,01705h		;0a4e   ; ruido 17
	call pon_ruido		;0a51   ; el periodo del ruido
	jp pon_volumen		;0a54   ; el volumen
calla_helice:
	ld a,(0c159h)		;0a57   ; suena la helice
	and a			;0a5a
	ret z			;0a5b
	xor a			;0a5c
	ld (0c159h),a		;0a5d   ; suena la helice
	ld c,002h		;0a60
	ld e,00fh		;0a62
	jp pon_volumen		;0a64   ; el volumen
sigue_helice:		; Tres volumenes que se repiten, dos cuadros cada uno
	ld a,(0c159h)		;0a67   ; suena la helice
	and a			;0a6a
	ret z			;0a6b
	ld hl,0c162h		;0a6c   ; el paso de la helice
	inc (hl)			;0a6f
	ld a,(hl)			;0a70
	srl a		;0a71
	ret c			;0a73   ; cuadros impares, nada
	cp 003h		;0a74   ; tres pasos
	jr c,L_0A79		;0a76
	xor a			;0a78
L_0A79:
	sla a		;0a79
	ld (0c162h),a		;0a7b   ; el paso de la helice
	srl a		;0a7e   ; 04, 06 y 08
	ld hl,DATA_t_helice		;0a80
	call lee_tabla		;0a83   ; lee el que toca
	ld e,a			;0a86
	ld c,002h		;0a87
	jp pon_volumen		;0a89   ; el volumen

; ----------------------------------------------------------------------
; DATOS t_helice: Lo que se le quita al volumen de la helice, tres pasos
;   0x0a8c..0x0a8f  (3 bytes)
DATA_t_helice:
	defb 004h,006h,008h	; 0a8c

; ======================================================================
; CODIGO 0x0a8f..0x0b18  (137 bytes)
; ======================================================================


suena_carga:		; La energia que se llena: ruido cada vez mas agudo
	ld a,(0c001h)		;0a8f   ; 0 = partida; FF = demostracion
	and a			;0a92
	ret nz			;0a93
	ld (0c15ch),a		;0a94   ; suena el golpe del recuento
	cpl			;0a97
	ld (0c155h),a		;0a98   ; suena la carga de energia
	ld a,03eh		;0a9b   ; el periodo baja desde 3E entre 2
	ld (0c15dh),a		;0a9d   ; el paso de la carga
	ld c,002h		;0aa0
	ld de,01f01h		;0aa2
	call pon_ruido		;0aa5   ; el periodo del ruido
	jp pon_volumen		;0aa8   ; el volumen
calla_carga:
	xor a			;0aab
	ld (0c155h),a		;0aac   ; suena la carga de energia
	ld c,002h		;0aaf
	ld e,00fh		;0ab1
	jp pon_volumen		;0ab3   ; el volumen
sigue_carga:
	ld a,(0c155h)		;0ab6   ; suena la carga de energia
	and a			;0ab9
	ret z			;0aba
	ld hl,0c15dh		;0abb   ; el paso de la carga
	dec (hl)			;0abe
	ld a,(hl)			;0abf
	and a			;0ac0
	jp p,L_0AC5		;0ac1
	xor a			;0ac4   ; no baja de cero
L_0AC5:
	srl a		;0ac5   ; un punto cada dos cuadros
	ld d,a			;0ac7
	ld c,002h		;0ac8
	ld e,001h		;0aca
	call pon_ruido		;0acc   ; el periodo del ruido
	jp pon_volumen		;0acf   ; el volumen
suena_laser:		; Canal B, cuatro tonos que se repiten
	ld a,(0c001h)		;0ad2   ; 0 = partida; FF = demostracion
	and a			;0ad5
	ret nz			;0ad6
	ld (0c15eh),a		;0ad7   ; el paso del laser
	cpl			;0ada
	ld (0c156h),a		;0adb   ; suena el laser
	ld hl,00113h		;0ade   ; 407 Hz
	ld c,001h		;0ae1
	ld e,005h		;0ae3   ; volumen
	call pon_tono		;0ae5   ; el tono
	jp pon_volumen		;0ae8   ; el volumen
calla_laser:
	xor a			;0aeb
	ld (0c156h),a		;0aec   ; suena el laser
	ld c,001h		;0aef
	ld e,00fh		;0af1
	jp pon_volumen		;0af3   ; el volumen
sigue_laser:
	ld a,(0c156h)		;0af6   ; suena el laser
	and a			;0af9
	ret z			;0afa
	ld hl,0c15eh		;0afb   ; el paso del laser
	inc (hl)			;0afe
	ld a,(hl)			;0aff
	and 003h		;0b00   ; cuatro tonos
	ld hl,DATA_t_tonos_laser		;0b02   ; dos bytes cada uno
	sla a		;0b05
	call lee_tabla		;0b07   ; lee el que toca
	ld e,a			;0b0a
	inc hl			;0b0b
	ld d,(hl)			;0b0c
	ex de,hl			;0b0d
	ld c,001h		;0b0e
	ld e,002h		;0b10
	call pon_tono		;0b12   ; el tono
	jp pon_volumen		;0b15   ; el volumen

; ----------------------------------------------------------------------
; DATOS t_tonos_laser: Los cuatro tonos del laser: 407, 304, 513 y 257 Hz
;   0x0b18..0x0b20  (8 bytes)
DATA_t_tonos_laser:
	defw 00113h,00170h,000dah,001b4h	; 0b18  -> 0x0113 L_0170 0x00da 0x01b4

; ======================================================================
; CODIGO 0x0b20..0x0bd6  (182 bytes)
; ======================================================================


suena_explosion:		; Ruido grave que se apaga; calla la helice y la mecha
	ld a,(0c001h)		;0b20   ; 0 = partida; FF = demostracion
	and a			;0b23
	ret nz			;0b24
	ld (0c159h),a		;0b25   ; suena la helice
	ld (0c15ah),a		;0b28   ; suena la mecha
	cpl			;0b2b
	ld (0c157h),a		;0b2c   ; suena la explosion
	ld a,0f3h		;0b2f   ; empieza en -13
	ld (0c15fh),a		;0b31   ; el paso de la explosion
	ld c,002h		;0b34
	ld de,01f00h		;0b36
	call pon_ruido		;0b39   ; el periodo del ruido
	jp pon_volumen		;0b3c   ; el volumen
sigue_explosion:
	ld a,(0c157h)		;0b3f   ; suena la explosion
	and a			;0b42
	ret z			;0b43
	ld hl,0c15fh		;0b44   ; el paso de la explosion
	inc (hl)			;0b47
	ld a,(hl)			;0b48
	sra a		;0b49
	jp p,L_0B4F		;0b4b   ; medio punto por cuadro
	xor a			;0b4e
L_0B4F:
	ld e,a			;0b4f
	ld c,002h		;0b50
	call pon_volumen		;0b52   ; el volumen
	ld a,e			;0b55
	sub 00fh		;0b56   ; hasta el silencio
	ret nz			;0b58
	ld (0c157h),a		;0b59   ; suena la explosion
	ret			;0b5c
suena_pitido:		; El recuento de la energia: tres cuadros de tono, cinco de silencio
	ld a,(0c001h)		;0b5d   ; 0 = partida; FF = demostracion
	and a			;0b60
	ret nz			;0b61
	cpl			;0b62
	ld (0c158h),a		;0b63   ; suena el pitido del recuento
	ld (0c161h),a		;0b66   ; FF = el pitido se repite
	ld a,008h		;0b69   ; ocho cuadros
	ld (0c160h),a		;0b6b   ; el paso del pitido
	ld c,000h		;0b6e
	ld e,002h		;0b70
	ld hl,00158h		;0b72   ; 325 Hz
	call pon_tono		;0b75   ; el tono
	jp pon_volumen		;0b78   ; el volumen
sigue_pitido:
	ld a,(0c158h)		;0b7b   ; suena el pitido del recuento
	and a			;0b7e
	ret z			;0b7f
	ld hl,0c160h		;0b80   ; el paso del pitido
	dec (hl)			;0b83
	ld a,(hl)			;0b84
	jr z,L_0B91		;0b85
	cp 005h		;0b87   ; a los tres cuadros, calla
	ret nz			;0b89
	ld c,000h		;0b8a
	ld e,00fh		;0b8c
	jp pon_volumen		;0b8e   ; el volumen
L_0B91:
	ld a,(0c161h)		;0b91   ; otra vez, mientras siga pedido
	and a			;0b94
	jp nz,suena_pitido		;0b95
	ret			;0b98
calla_pitido:		; No repite mas
	xor a			;0b99
	ld (0c161h),a		;0b9a   ; FF = el pitido se repite
	ret			;0b9d
pon_ruido:		; Periodo del ruido = D
	push af			;0b9e
	ld a,006h		;0b9f   ; registro 6
	out (0a0h),a		;0ba1
	ld a,d			;0ba3
	out (0a1h),a		;0ba4
	pop af			;0ba6
	ret			;0ba7
pon_tono:		; Tono HL en el canal C
	push af			;0ba8
	push bc			;0ba9
	sla c		;0baa   ; dos registros por canal
	ld a,c			;0bac
	out (0a0h),a		;0bad
	ld a,l			;0baf   ; el byte bajo
	out (0a1h),a		;0bb0
	inc c			;0bb2
	ld a,c			;0bb3   ; el alto
	out (0a0h),a		;0bb4
	ld a,h			;0bb6
	out (0a1h),a		;0bb7
	pop bc			;0bb9
	pop af			;0bba
	ret			;0bbb
pon_volumen:		; Volumen 15 menos E en el canal C
	push af			;0bbc
	ld a,008h		;0bbd   ; registros 8, 9 y 10
	add a,c			;0bbf
	out (0a0h),a		;0bc0
	ld a,e			;0bc2   ; E = 0 es lo mas fuerte
	cpl			;0bc3
	and 00fh		;0bc4
	out (0a1h),a		;0bc6
	pop af			;0bc8
	ret			;0bc9
calla_canales:
	ld e,00fh		;0bca   ; silencio
	ld b,003h		;0bcc   ; los tres
L_0BCE:
	ld c,b			;0bce
	dec c			;0bcf
	call pon_volumen		;0bd0   ; el volumen
	djnz L_0BCE		;0bd3
	ret			;0bd5

; ----------------------------------------------------------------------
; DATOS t_rutinas_moviles: De cada uno de los nueve moviles: rutina de cada
;   cuadro, al llegar al tope bajo y al llegar al alto
;   0x0bd6..0x0c0c  (54 bytes)
DATA_t_rutinas_moviles:
	defw 011a1h,0113ah,0114dh	; 0bd6  -> mueve_energia energia_agotada energia_llena
	defw 00c4dh,010b8h,010c1h	; 0bdc  -> no_hace_nada vaiven_sube vaiven_baja
	defw 00c4dh,010b8h,010c1h	; 0be2  -> no_hace_nada vaiven_sube vaiven_baja
	defw 00c4eh,00c55h,00c55h	; 0be8  -> mueve_balsa balsa_en_tope balsa_en_tope
	defw 00dc7h,01042h,01047h	; 0bee  -> mueve_y sale_por_arriba sale_por_abajo
	defw 00e42h,01058h,0105eh	; 0bf4  -> mueve_x sale_por_la_izquierda sale_por_la_derecha
	defw 00d49h,00c4dh,00c4dh	; 0bfa  -> mueve_empuje no_hace_nada no_hace_nada
	defw 00c8dh,00c4dh,00c92h	; 0c00  -> mueve_laser no_hace_nada laser_a_cero
	defw 00c2eh,00c4dh,00c4dh	; 0c06  -> mueve_tentaculo no_hace_nada no_hace_nada

; ======================================================================
; CODIGO 0x0c0c..0x0d16  (266 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LOS NUEVE MOVILES =====
; Seis bytes cada uno desde 0xC174: valor, velocidad, tope bajo, tope alto, fraccion y estado (bit 7 en marcha, bits 4 y 5 en un tope,
; bits 0-3 entre cuanto se divide la velocidad). Son la energia, dos vaivenes, la balsa, la Y y la X del heroe, el empuje, el laser y el tentaculo.
; ----------------------------------------------------------------------
prepara_tentaculo:		; Lo pone en el lado del heroe
	ld a,(0c2bfh)		;0c0c   ; FF = sala con tentaculo
	and a			;0c0f
	ret z			;0c10   ; solo si la sala lo tiene
	ld ix,0c1a4h		;0c11   ; el tentaculo
	ld de,032beh		;0c15   ; de 0x32 a 0xBE
	call pon_topes		;0c18   ; sus topes
	ld de,00000h		;0c1b   ; quieto hasta el primer cuadro
	call pon_velocidad_movil		;0c1e   ; su velocidad
	call arranca_movil		;0c21   ; en marcha
	ld a,(0c192h)		;0c24   ; la X del heroe
	and a			;0c27   ; mitad derecha de la pantalla
	jp m,al_final		;0c28   ; al lado derecho
	jp al_principio		;0c2b   ; al izquierdo
mueve_tentaculo:		; El tentaculo va hacia la X del heroe. No echa a andar hasta que el heroe se mueve de lado (0x0EE1)
	push ix		;0c2e
	ld ix,0c1a4h		;0c30   ; el tentaculo
	ld a,(0c192h)		;0c34   ; la X del heroe
	sub (ix+000h)		;0c37   ; donde esta el heroe
	ld d,000h		;0c3a
	jr z,L_0C44		;0c3c   ; en su vertical: quieto
	ld d,008h		;0c3e   ; a la derecha
	jr nc,L_0C44		;0c40
	ld d,0f8h		;0c42   ; a la izquierda
L_0C44:
	ld a,(0c033h)		;0c44   ; mas rapido en los niveles altos
	ld e,a			;0c47
	call pon_velocidad_movil		;0c48   ; su velocidad
	pop ix		;0c4b
no_hace_nada:		; Para los moviles sin rutina en ese momento
	ret			;0c4d
mueve_balsa:		; Arrastra al heroe si va encima
	ld ix,0c192h		;0c4e   ; la X del heroe
	jp mueve_x		;0c52
balsa_en_tope:		; Da la vuelta, y el heroe con ella
	call da_la_vuelta		;0c55
	jp dibuja_postura		;0c58
prepara_balsa:		; De 0x30 a 0xC0, punto y medio por cuadro, saliendo del lado del heroe
	ld ix,0c186h		;0c5b   ; la balsa
	ld de,030c0h		;0c5f
	call pon_topes		;0c62   ; sus topes
	ld de,01804h		;0c65   ; direccion de la VRAM
	call pon_velocidad_movil		;0c68   ; su velocidad
	ld a,(0c192h)		;0c6b   ; la X del heroe
	and a			;0c6e
	jp m,al_final		;0c6f   ; mitad derecha
	jp al_principio		;0c72
prepara_laser:		; El rayo crece de 0 a 30, seis puntos por cuadro
	ld ix,0c19eh		;0c75   ; el largo del disparo
	ld de,0001eh		;0c79
	call pon_topes		;0c7c   ; sus topes
	ld d,006h		;0c7f
	ld e,000h		;0c81
	call pon_velocidad_movil		;0c83   ; su velocidad
	xor a			;0c86   ; desde cero
	call pon_valor		;0c87   ; su valor
	jp arranca_movil		;0c8a   ; en marcha
mueve_laser:		; Si choca con la pared vuelve a salir desde la mano
	ld a,(0c263h)		;0c8d   ; FF = el rayo choca con la pared
	and a			;0c90
	ret z			;0c91   ; no choca
laser_a_cero:		; Vuelve a empezar
	xor a			;0c92
	jp pon_valor		;0c93   ; su valor
da_la_vuelta:		; Cambia el signo de la velocidad
	ld a,(ix+001h)		;0c96   ; la velocidad
	neg		;0c99   ; al reves
	ld (ix+001h),a		;0c9b   ; la velocidad
	ret			;0c9e
anima_bichos:		; Cambia los dibujos de los bichos que hay en la sala
	ld a,(0c27fh)		;0c9f   ; que clases de bicho hay en la sala
	ld c,a			;0ca2   ; bit 0 aranya, 1 murcielago, 2 polilla, 3 serpiente, 4 tentaculo
	ld a,(0c25ch)		;0ca3   ; FF = el tentaculo o el agua lo hunde
	and a			;0ca6
	jr nz,L_0CAE		;0ca7   ; con el heroe hundiendose, el tentaculo sigue
	ld a,(0c172h)		;0ca9   ; FF = la partida esta parada
	and a			;0cac
	ret nz			;0cad
L_0CAE:
	bit 4,c		;0cae   ; hay tentaculo?
	jr z,L_0CCE		;0cb0
	ld a,(0c03dh)		;0cb2   ; el contador de cuadros
	and 007h		;0cb5   ; cada ocho cuadros
	jr nz,L_0CCE		;0cb7
	ld a,(0c166h)		;0cb9   ; el paso del tentaculo
	inc a			;0cbc   ; un paso mas
	ld (0c166h),a		;0cbd   ; el paso del tentaculo
	bit 2,a		;0cc0   ; de 0 a 4 y vuelta: 0 1 2 3 4 3 2 1
	jr z,L_0CC6		;0cc2
	neg		;0cc4   ; 5, 6 y 7 pasan a 3, 2 y 1
L_0CC6:
	and 007h		;0cc6
	ld hl,DATA_d_tentaculo		;0cc8   ; sus cinco dibujos
	call pon_dibujo		;0ccb   ; a los sprites
L_0CCE:
	ld a,(0c172h)		;0cce   ; FF = la partida esta parada
	and a			;0cd1
	ret nz			;0cd2
L_0CD3:
	ld b,002h		;0cd3   ; cada cuatro cuadros
	ld a,(0c03dh)		;0cd5   ; el contador de cuadros
L_0CD8:
	srl a		;0cd8   ; los dos bits bajos a cero
	ret c			;0cda
	djnz L_0CD8		;0cdb
	ld a,(0c165h)		;0cdd   ; el paso de las animaciones
	inc a			;0ce0
	ld (0c165h),a		;0ce1   ; un paso
	and 003h		;0ce4   ; la polilla tiene cuatro dibujos
	ld hl,DATA_d_polilla		;0ce6
	ld b,000h		;0ce9   ; hay polilla?
	bit 2,c		;0ceb   ; hay polilla?
	call nz,pon_dibujo		;0ced
	srl a		;0cf0   ; los demas, dos, y la mitad de rapido
	ret c			;0cf2
	and 001h		;0cf3
	ld hl,DATA_d_aranya		;0cf5   ; la aranya
	bit 0,c		;0cf8   ; hay aranya?
	call nz,pon_dibujo		;0cfa
	ld hl,DATA_d_murcielago		;0cfd   ; el murcielago
	bit 1,c		;0d00   ; hay murcielago?
	call nz,pon_dibujo		;0d02
	ld hl,DATA_d_serpiente		;0d05   ; la serpiente
	bit 3,c		;0d08   ; hay serpiente?
	call nz,pon_dibujo		;0d0a
	ret			;0d0d
pinta_bichos:		; Los dibujos de todos, haya o no
	ld a,0ffh		;0d0e
	ld (0c165h),a		;0d10   ; el paso de las animaciones
	ld c,a			;0d13   ; FF: todas las clases
	jr L_0CD3		;0d14

; ----------------------------------------------------------------------
; DATOS t_empuje: Del empuje, 0 a 15, a la velocidad vertical en octavos de
;   punto: de 2 puntos por cuadro hacia abajo a 2 hacia arriba
;   0x0d16..0x0d26  (16 bytes)
DATA_t_empuje:
	defb 010h,008h,006h,006h,000h,000h,000h,000h,000h,000h,000h,000h,0fah,0fah,0f8h,0f0h	; 0d16  ................

; ======================================================================
; CODIGO 0x0d26..0x0fc7  (673 bytes)
; ======================================================================


prepara_empuje:		; El empuje va de 0 a 15, medio punto por cuadro
	ld ix,0c198h		;0d26   ; el empuje de la helice, 0 a 15
	ld de,0000fh		;0d2a
	call pon_topes		;0d2d   ; sus topes
	ld de,00002h		;0d30
	call pon_velocidad_movil		;0d33   ; su velocidad
	call empuje_a_ocho		;0d36   ; empieza en 8: quieto en el aire
	jp arranca_movil		;0d39   ; en marcha
empuje_a_ocho:		; En el centro: ni sube ni baja
	ld a,008h		;0d3c
pon_empuje:		; Pone el empuje y su velocidad
	push ix		;0d3e
	ld ix,0c198h		;0d40   ; el empuje de la helice, 0 a 15
	call pon_valor		;0d44   ; su valor
	pop ix		;0d47
mueve_empuje:		; De empuje a velocidad vertical
	ld a,(0c198h)		;0d49   ; el empuje de la helice, 0 a 15
	ld hl,DATA_t_empuje		;0d4c   ; 0: cae a 2 puntos por cuadro; de 4 a 11, quieto; 15: sube a 2
	call lee_tabla		;0d4f   ; lee el que toca
	ld (0c18dh),a		;0d52   ; la velocidad de la Y del heroe
	ret			;0d55
frena_empuje:		; Al chocar en vertical el empuje no pasa de los topes 2 y 15
	ld a,(0c198h)		;0d56   ; el empuje de la helice, 0 a 15
	cp 002h		;0d59
	jr nc,L_0D61		;0d5b
	ld a,002h		;0d5d   ; al menos 2
	jr L_0D66		;0d5f
L_0D61:
	cp 00fh		;0d61   ; como mucho 15
	ret c			;0d63
	ld a,00fh		;0d64
L_0D66:
	jp pon_empuje		;0d66
prepara_heroe:		; Al empezar el nivel: entra por arriba en X = 3A y baja hasta Y = 40
	ld a,040h		;0d69
	ld (0c168h),a		;0d6b   ; la ultima altura buena del heroe
	ld a,03ah		;0d6e
	ld (0c169h),a		;0d70   ; la ultima X buena del heroe
mete_heroe:		; Entra por arriba y baja solo hasta la altura que toque
	ld a,0ffh		;0d73
	ld (0c16ah),a		;0d75   ; entrando
	ld ix,0c18ch		;0d78   ; la altura del heroe
	ld de,00082h		;0d7c   ; la Y, de 0 a 0x82
	ld a,(0c168h)		;0d7f   ; la ultima altura buena del heroe
	ld (0c167h),a		;0d82   ; hasta donde baja
	ld a,000h		;0d85   ; desde arriba del todo
	ld b,008h		;0d87   ; un punto por cuadro
	call prepara_movil		;0d89
	ld ix,0c192h		;0d8c   ; la X del heroe
	ld de,008e8h		;0d90   ; la X, de 8 a 0xE8
	ld a,(0c169h)		;0d93   ; la ultima X buena del heroe
	ld b,000h		;0d96   ; quieta
	call prepara_movil		;0d98
	jp mascaras_pared		;0d9b   ; las mascaras de la pared
prepara_movil:		; Topes DE, valor A y velocidad B; en marcha
	push bc			;0d9e
	call pon_topes		;0d9f   ; sus topes
	call pon_valor		;0da2   ; su valor
	pop bc			;0da5
	ld d,b			;0da6
	ld a,(0c034h)		;0da7   ; el divisor del movimiento del heroe
	ld e,a			;0daa
	call pon_velocidad_movil		;0dab   ; su velocidad
	jp arranca_movil		;0dae   ; en marcha
baja_heroe:		; Mientras entra: hasta que llega a su altura
	ld a,(0c167h)		;0db1   ; la altura a la que hay que llegar
	cp (ix+000h)		;0db4   ; el valor
	ret nz			;0db7   ; aun no
	xor a			;0db8
	ld (0c16ah),a		;0db9   ; ya ha entrado
	ld (ix+001h),a		;0dbc   ; quieto
	ld a,(0c175h)		;0dbf   ; la velocidad de la energia
	and a			;0dc2   ; con la energia aun llenandose, a esperar
	ret p			;0dc3
	jp listo		;0dc4   ; si es otra vida, listo ya
mueve_y:		; La Y del heroe en cada cuadro
	ld a,(0c16ah)		;0dc7   ; FF = el heroe esta entrando
	and a			;0dca   ; esta entrando
	jr nz,baja_heroe		;0dcb
	ld a,(0c25ch)		;0dcd   ; FF = el tentaculo o el agua lo hunde
	and a			;0dd0
	jp nz,hunde_heroe		;0dd1   ; se esta hundiendo
	ld a,(0c258h)		;0dd4   ; FF = va en la balsa
	and a			;0dd7
	jr z,L_0DE8		;0dd8
	ld a,(0c18ch)		;0dda   ; la altura del heroe
	cp 076h		;0ddd   ; la altura de la balsa
	ld a,076h		;0ddf
	jr nc,L_0DF0		;0de1
	call baja_de_la_balsa		;0de3   ; ha subido: se baja de la balsa
	jr L_0DFB		;0de6
L_0DE8:
	call choca_heroe		;0de8   ; choca con algo?
	jr nc,L_0DFB		;0deb
	ld a,(0c168h)		;0ded   ; pues se queda donde estaba
L_0DF0:
	ld (ix+000h),a		;0df0   ; el valor
	ld a,(0c25ch)		;0df3   ; FF = el tentaculo o el agua lo hunde
	and a			;0df6
	ret nz			;0df7
	call frena_empuje		;0df8   ; y pierde el empuje
L_0DFB:
	ld a,(ix+000h)		;0dfb   ; el valor
	ld (0c168h),a		;0dfe   ; altura buena
	ret			;0e01
mira_suelo:		; Hay suelo bajo los pies? Solo se puede estar de pie en dos alturas
	ld a,(0c258h)		;0e02   ; FF = va en la balsa
	and a			;0e05   ; en la balsa no
	jr nz,L_0E34		;0e06
	ld a,(0c243h)		;0e08   ; la Y del sprite del heroe
	cp 00eh		;0e0b   ; la altura del suelo de la banda de arriba
	jr z,L_0E13		;0e0d
	cp 038h		;0e0f   ; la de la banda de en medio
	jr nz,L_0E30		;0e11
L_0E13:
	ld a,(0c244h)		;0e13   ; la X del sprite del heroe
	add a,004h		;0e16   ; el pie izquierdo
	ld c,a			;0e18
	ld a,(0c243h)		;0e19   ; la Y del sprite del heroe
	add a,024h		;0e1c   ; los pies
	ld b,a			;0e1e
	push bc			;0e1f
	call que_hay		;0e20   ; hay pared debajo?
	pop bc			;0e23
	jr c,L_0E34		;0e24
	ld a,c			;0e26
	add a,008h		;0e27   ; el derecho
	ld c,a			;0e29
	ld a,b			;0e2a
	call que_hay		;0e2b   ; mira que hay
	jr c,L_0E34		;0e2e
L_0E30:
	ld a,0ffh		;0e30   ; en el aire
	jr L_0E35		;0e32
L_0E34:
	xor a			;0e34   ; en el suelo, o en la balsa
L_0E35:
	ld (0c25bh),a		;0e35   ; FF = no hay suelo bajo los pies
	ret			;0e38
es_la_ultima:		; La sala del minero?
	ld a,(0c281h)		;0e39   ; la sala
	ld c,a			;0e3c
	ld a,(0c29ch)		;0e3d   ; la sala del minero
	cp c			;0e40
	ret			;0e41
mueve_x:		; La X del heroe en cada cuadro
	ld a,(0c16ah)		;0e42   ; FF = el heroe esta entrando
	and a			;0e45
	ret nz			;0e46   ; mientras entra no se mueve de lado
	ld a,(0c258h)		;0e47   ; FF = va en la balsa
	and a			;0e4a   ; en la balsa va con ella
	jr z,L_0E56		;0e4b
	ld a,(0c186h)		;0e4d   ; la balsa
	ld (ix+000h),a		;0e50   ; el valor
	jp L_0EAF		;0e53   ; y mira si ha llegado al minero
L_0E56:
	ld a,(0c048h)		;0e56   ; FF = parandose
	and a			;0e59
	jr z,L_0E8D		;0e5a   ; no se esta parando
	ld a,(0c169h)		;0e5c   ; la ultima X buena del heroe
	add a,002h		;0e5f   ; el centro del cuerpo
	ld c,a			;0e61   ; solo se para en X que encajen con las columnas de pared
	and 003h		;0e62
	jr nz,L_0E8D		;0e64
	ld a,c			;0e66   ; y en una columna par
	call a_columna		;0e67
	srl a		;0e6a
	jr nc,L_0E77		;0e6c   ; a mitad de columna
	srl c		;0e6e
	srl c		;0e70
	xor c			;0e72
	and 001h		;0e73   ; y en la pareja que toca
	jr z,L_0E8D		;0e75
L_0E77:
	ld a,(0c169h)		;0e77   ; se para aqui
	ld (ix+000h),a		;0e7a   ; el valor
	xor a			;0e7d
	ld (ix+001h),a		;0e7e   ; la velocidad
	ld (0c048h),a		;0e81   ; FF = parandose
	ld a,(0c172h)		;0e84   ; FF = la partida esta parada
	and a			;0e87
	call z,dibuja_postura		;0e88   ; el dibujo de pie
	jr L_0EAF		;0e8b
L_0E8D:
	call choca_heroe		;0e8d   ; choca con algo?
	jr nc,L_0EAF		;0e90   ; no
	ld a,(0c169h)		;0e92   ; vuelve a la X de antes
	ld (ix+000h),a		;0e95   ; el valor
	ld a,(0c048h)		;0e98   ; FF = parandose
	and a			;0e9b
	jr nz,L_0EA7		;0e9c   ; estaba parandose
	ld a,(0c001h)		;0e9e   ; 0 = partida; FF = demostracion
	and a			;0ea1   ; en la partida se queda ahi
	call nz,prueba_dinamita		;0ea2   ; la demostracion pone dinamita en cada pared que toca
	jr L_0EAF		;0ea5
L_0EA7:
	ld a,(ix+001h)		;0ea7   ; la velocidad
	neg		;0eaa   ; el que se estaba parando rebota
	ld (ix+001h),a		;0eac   ; la velocidad
L_0EAF:
	call es_la_ultima		;0eaf   ; y si es la sala del minero
	jr nz,L_0ED7		;0eb2   ; no lo es
	ld a,(0c243h)		;0eb4   ; la Y del sprite del heroe
	cp 039h		;0eb7   ; en la banda de en medio
	jr nc,L_0ED7		;0eb9
	ld a,(0c29bh)		;0ebb   ; la pared que se rompe y como es la sala
	srl a		;0ebe   ; la columna de la pared
	srl a		;0ec0
	cp 014h		;0ec2   ; el minero esta a la izquierda o a la derecha
	ld a,(ix+000h)		;0ec4   ; el valor
	jr nc,L_0ED0		;0ec7
	cp 040h		;0ec9   ; al lado del minero?
	jr nc,L_0ED7		;0ecb
	jp nivel_hecho		;0ecd   ; nivel hecho
L_0ED0:
	cp 0b0h		;0ed0   ; al lado, por la derecha
	jr c,L_0ED7		;0ed2
	jp nivel_hecho		;0ed4   ; nivel hecho
L_0ED7:
	ld a,(ix+000h)		;0ed7   ; el valor
	ld (0c169h),a		;0eda   ; X buena
	ld a,(0c2bfh)		;0edd   ; FF = sala con tentaculo
	and a			;0ee0
	call nz,mueve_tentaculo		;0ee1   ; el tentaculo, detras
	ret			;0ee4
choca_heroe:		; Mira cuatro puntos del heroe: dos en la cabeza y dos en los pies. Acarreo si choca; si lo que toca quema, lo mata
	ld a,(0c192h)		;0ee5   ; la X del heroe
	add a,003h		;0ee8   ; el lado izquierdo
	ld c,a			;0eea   ; la columna
	ld a,(0c18ch)		;0eeb   ; la altura del heroe
	add a,0f0h		;0eee   ; la cabeza
	call que_hay		;0ef0   ; mira que hay
	jr c,L_0F08		;0ef3
	call que_hay_al_lado		;0ef5   ; el derecho
	jr c,L_0F08		;0ef8
	ld a,(0c18ch)		;0efa   ; la altura del heroe
	add a,007h		;0efd   ; los pies
	call que_hay_a_la_altura		;0eff   ; a otra altura, la misma columna
	jr c,L_0F08		;0f02
	call que_hay_al_lado		;0f04   ; y el derecho
	ret nc			;0f07   ; no toca nada
L_0F08:
	ld a,(0c29bh)		;0f08   ; ha tocado
	bit 1,a		;0f0b   ; bit 1: la pared de esta sala quema
	jr nz,L_0F13		;0f0d
	xor a			;0f0f   ; en esta sala las paredes no queman
	ld (0c16bh),a		;0f10   ; si no quema, da igual
L_0F13:
	ld a,(0c16bh)		;0f13   ; FF = lo que ha tocado puede quemar
	and a			;0f16   ; no lo mata
	push ix		;0f17
	jr z,L_0F41		;0f19   ; no quema
	ld c,004h		;0f1b   ; volvera a salir en el mismo sitio
	ld a,(0c168h)		;0f1d   ; la ultima altura buena del heroe
	cp 068h		;0f20   ; en que banda
	jr c,L_0F26		;0f22   ; por encima de 0x68, en el mismo sitio
	ld c,002h		;0f24   ; mas abajo, en la banda de abajo
L_0F26:
	cp 027h		;0f26
	jr nc,L_0F2C		;0f28   ; por encima de 0x27
	ld c,000h		;0f2a   ; en la de arriba
L_0F2C:
	ld a,c			;0f2c
	ld (0c25fh),a		;0f2d   ; donde vuelve a salir; 4 = en el sitio
	ld a,000h		;0f30   ; ningun bicho que quitar
	call muere		;0f32   ; lo mata
	call para_heroe		;0f35   ; lo para
	ld ix,0c192h		;0f38   ; la X del heroe
	call arranca_movil		;0f3c   ; en marcha
	jr L_0F56		;0f3f
L_0F41:
	ld a,(0c16ch)		;0f41   ; FF = ha tocado el agua
	and a			;0f44   ; es agua?
	jr z,L_0F56		;0f45   ; ni pared que quema ni agua
	ld a,0ffh		;0f47   ; se hunde
	ld (0c25ch),a		;0f49   ; FF = el tentaculo o el agua lo hunde
	ld a,002h		;0f4c   ; volvera a salir en la banda de abajo
	ld (0c25fh),a		;0f4e   ; donde vuelve a salir; 4 = en el sitio
	ld a,000h		;0f51   ; lo mata
	call muere		;0f53
L_0F56:
	pop ix		;0f56
	scf			;0f58   ; acarreo: ha tocado
	ret			;0f59
que_hay:		; Que hay en el punto X = C, Y = A. Acarreo si es pared
	push af			;0f5a
	ld a,c			;0f5b   ; la X
	ld (0c170h),a		;0f5c   ; la X que se mira
	and 003h		;0f5f   ; el resto, para el laser
	ld (0c171h),a		;0f61   ; el resto de la X entre 4
	ld a,c			;0f64   ; a columnas de 0 a 39
	call a_columna		;0f65   ; la columna
	ld (0c16fh),a		;0f68   ; la columna de pared, 0 a 39
	pop af			;0f6b
que_hay_a_la_altura:		; Lo mismo con la columna ya sabida
	push af			;0f6c
	xor a			;0f6d
	ld (0c16bh),a		;0f6e   ; FF = lo que ha tocado puede quemar
	ld (0c16ch),a		;0f71   ; FF = ha tocado el agua
	pop af			;0f74
	cp 0c0h		;0f75   ; por encima de la pantalla
	jr c,L_0F7B		;0f77
	ld a,010h		;0f79   ; cuenta como arriba
L_0F7B:
	cp 007h		;0f7b   ; el borde de arriba
	jr nc,L_0F89		;0f7d
	ld a,(0c281h)		;0f7f   ; la sala
	and a			;0f82   ; en la primera sala no se sale por arriba
	ld a,000h		;0f83
	jr nz,L_0F89		;0f85
	scf			;0f87   ; choca
	ret			;0f88
L_0F89:
	ld hl,0c29dh		;0f89   ; la capa del techo
	cp 02eh		;0f8c   ; hasta 0x2E
	jr c,L_0FAB		;0f8e
	ld hl,0c2a7h		;0f90   ; la de en medio
	cp 058h		;0f93   ; hasta 0x58
	jr c,L_0FA6		;0f95
	ld hl,0c2b1h		;0f97   ; la del suelo
	cp 080h		;0f9a   ; hasta 0x80
	jr c,L_0FAB		;0f9c
	ld a,(0c281h)		;0f9e   ; la sala
	cp 00ah		;0fa1   ; desde la sala 10, debajo hay agua
	ccf			;0fa3   ; acarreo si es la 10 o mas
	jr c,L_0FB4		;0fa4
L_0FA6:
	ld a,0ffh		;0fa6   ; puede quemar
	ld (0c16bh),a		;0fa8   ; FF = lo que ha tocado puede quemar
L_0FAB:
	ld (0c16dh),hl		;0fab   ; la capa de pared que toca mirar
	ld a,(0c16fh)		;0fae   ; la columna de pared, 0 a 39
	jp mira_columna		;0fb1   ; y mira el bit
L_0FB4:
	ld a,0ffh		;0fb4   ; agua
	ld (0c16ch),a		;0fb6   ; FF = ha tocado el agua
	ret			;0fb9
a_columna:		; De 256 puntos a 40 columnas
	push hl			;0fba
	srl a		;0fbb   ; entre cuatro
	srl a		;0fbd
	ld hl,DATA_t_columnas		;0fbf   ; y por la tabla: 1,6 columnas por cada 8 puntos
	call lee_tabla		;0fc2   ; lee el que toca
	pop hl			;0fc5
	ret			;0fc6

; ----------------------------------------------------------------------
; DATOS t_columnas: De X entre cuatro a la columna de pared, de 0 a 39
;   0x0fc7..0x1007  (64 bytes)
DATA_t_columnas:
	defb 000h,000h,000h,001h,001h,002h,003h,003h,004h,005h,005h,006h,007h,007h,008h,009h	; 0fc7  ................
	defb 009h,00ah,00bh,00bh,00ch,00dh,00dh,00eh,00fh,00fh,010h,011h,011h,012h,013h,013h	; 0fd7  ................
	defb 014h,015h,015h,016h,017h,017h,018h,019h,019h,01ah,01bh,01bh,01ch,01dh,01dh,01eh	; 0fe7  ................
	defb 01fh,01fh,020h,021h,021h,022h,023h,023h,024h,025h,025h,026h,027h,027h,027h,027h	; 0ff7  .. !!"##$%%&''''

; ======================================================================
; CODIGO 0x1007..0x11c1  (442 bytes)
; ======================================================================


que_hay_antes:		; Cuatro puntos a la izquierda, para seguir el rayo
	ld a,003h		;1007
	ld (0c171h),a		;1009   ; el resto, otra vez entero
	ld hl,(0c16dh)		;100c   ; la capa de pared que toca mirar
	ld a,(0c170h)		;100f   ; la X que se mira
	sub 004h		;1012
	ld (0c170h),a		;1014   ; la X que se mira
	call a_columna		;1017
	ld (0c16fh),a		;101a   ; la columna de pared, 0 a 39
	jr mira_columna		;101d
que_hay_al_lado:		; Nueve puntos a la derecha: el otro lado del heroe
	ld hl,(0c16dh)		;101f   ; la capa de pared que toca mirar
	ld a,(0c170h)		;1022   ; la X que se mira
	add a,009h		;1025
	call a_columna		;1027
mira_columna:		; El bit de la columna A en la capa HL
	cp 028h		;102a
	ret nc			;102c
	ld c,a			;102d   ; fuera de las 40: libre
	and 003h		;102e
	neg		;1030
	add a,004h		;1032   ; cuantos bits girar
	ld b,a			;1034   ; cuatro columnas por byte
	ld a,c			;1035
	srl a		;1036
	srl a		;1038
	call lee_tabla		;103a   ; lee el que toca
L_103D:
	rr a		;103d   ; hasta el acarreo
	djnz L_103D		;103f
	ret			;1041
sale_por_arriba:		; A la sala anterior, por abajo
	call al_final		;1042
	jr L_1071		;1045   ; a la sala anterior
sale_por_abajo:		; A la sala siguiente, por arriba
	ld a,(0c25ch)		;1047   ; FF = el tentaculo o el agua lo hunde
	and a			;104a
	ret nz			;104b   ; hundiendose no
	push ix		;104c
	call remata_dinamita		;104e   ; la dinamita que quede hace ya sus destrozos
	pop ix		;1051
	call al_principio		;1053   ; arriba del todo
	jr L_106B		;1056
sale_por_la_izquierda:		; A la sala que diga el bit 0 de 0xC294
	call al_final		;1058
	xor a			;105b
	jr L_1063		;105c
sale_por_la_derecha:
	call al_principio		;105e
	ld a,001h		;1061
L_1063:
	ld hl,0c294h		;1063   ; si el nivel sigue por este lado, a la siguiente; si no, a la anterior
	xor (hl)			;1066
	rr a		;1067
	jr nc,L_1071		;1069
L_106B:
	ld a,(0c281h)		;106b   ; la sala
	inc a			;106e   ; una mas
	jr L_1075		;106f
L_1071:
	ld a,(0c281h)		;1071   ; la sala
	dec a			;1074   ; una menos
L_1075:
	ld (0c281h),a		;1075   ; la sala
	push ix		;1078
	call entra_en_sala		;107a   ; la monta
	pop ix		;107d
	ld a,(0c18ch)		;107f   ; desde donde entra ya es sitio bueno
	ld (0c168h),a		;1082   ; la ultima altura buena del heroe
	ld a,(0c192h)		;1085   ; la X del heroe
	ld (0c169h),a		;1088   ; la ultima X buena del heroe
	ret			;108b
al_principio:		; Lo pone un punto despues del tope bajo
	ld a,(ix+002h)		;108c   ; el tope bajo
	add a,001h		;108f
	jp pon_valor		;1091   ; su valor
al_final:		; Lo pone un punto antes del tope alto
	ld a,(ix+003h)		;1094   ; el tope alto
	sub 001h		;1097
	jp pon_valor		;1099   ; su valor
prepara_vaivenes:		; Los dos vaivenes de los bichos: 0 a 12 y 0 a 32
	ld ix,0c17ah		;109c   ; el vaiven corto de los bichos
	ld de,0000ch		;10a0
	call prepara_vaiven		;10a3
	ld ix,0c180h		;10a6   ; el vaiven largo de los bichos
	ld de,00020h		;10aa
prepara_vaiven:
	call pon_topes		;10ad   ; sus topes
	call arranca_movil		;10b0   ; en marcha
	ld a,004h		;10b3   ; los dos empiezan en 4
	call pon_valor		;10b5   ; su valor
vaiven_sube:
	ld d,015h		;10b8   ; 21 entre 64, 32 o 16 puntos por cuadro
vaiven_pon:
	ld a,(0c033h)		;10ba   ; lo lentos que van los bichos en este nivel
	ld e,a			;10bd   ; lo que toque por el nivel
	jp pon_velocidad_movil		;10be   ; su velocidad
vaiven_baja:
	ld d,0ebh		;10c1
	jr vaiven_pon		;10c3
para_todo:		; Los nueve moviles, quietos
	ld ix,0c174h		;10c5   ; la energia
	ld b,009h		;10c9   ; nueve
L_10CB:
	call para_movil		;10cb   ; quieto
	ld de,00006h		;10ce   ; el siguiente
	add ix,de		;10d1
	djnz L_10CB		;10d3
	ret			;10d5
para_partida:		; Todo quieto y sin laser
	call para_todo		;10d6
	call apaga_laser		;10d9
	ld a,0ffh		;10dc
	ld (0c172h),a		;10de   ; FF = la partida esta parada
	ld a,(0c25ch)		;10e1   ; el tentaculo sigue si es el que lo ha pillado
	ld c,a			;10e4
	ld a,(0c2bfh)		;10e5   ; FF = sala con tentaculo
	and c			;10e8
	ret z			;10e9
	push ix		;10ea
	ld ix,0c1a4h		;10ec   ; el tentaculo
	call arranca_movil		;10f0   ; en marcha
	pop ix		;10f3
	ret			;10f5
nivel_hecho:		; El heroe ha llegado al minero
	call calla_helice		;10f6
	call para_partida		;10f9
	xor a			;10fc
	ld (0c193h),a		;10fd   ; la velocidad horizontal del heroe
	call dibuja_postura		;1100   ; de pie
	call pinta_minero		;1103   ; el minero levanta los brazos
	jp vacia_energia		;1106   ; y a contar la energia
llena_energia:		; La energia sube de 0 a 103, punto y medio por cuadro
	ld ix,0c174h		;1109   ; la energia
	ld de,00067h		;110d
	call pon_topes		;1110   ; sus topes
	ld a,000h		;1113
	call pon_valor		;1115   ; su valor
	ld de,00301h		;1118
	call pon_velocidad_movil		;111b   ; su velocidad
	call arranca_movil		;111e   ; en marcha
	jp suena_carga		;1121   ; con su ruido
vacia_energia:		; Y al salvar al minero baja, dando puntos
	ld ix,0c174h		;1124   ; la energia
	ld a,(ix+000h)		;1128   ; el valor
	and a			;112b
	jr z,energia_agotada		;112c   ; no queda
	call suena_pitido		;112e   ; el pitido
	ld de,0ec05h		;1131   ; 0,625 puntos por cuadro
	call pon_velocidad_movil		;1134   ; su velocidad
	jp arranca_movil		;1137   ; en marcha
energia_agotada:		; Se ha vaciado: en la partida, muerte; en el recuento, la dinamita
	call para_movil		;113a   ; quieto
	ld a,(0c172h)		;113d   ; FF = la partida esta parada
	and a			;1140
	jp z,muere_sin_energia		;1141   ; en juego: se acabo el tiempo
	call calla_pitido		;1144
	ld a,00eh		;1147   ; dentro de 14 cuadros, el primer cartucho
	ld (0c037h),a		;1149   ; la espera entre cartucho y cartucho del recuento
	ret			;114c
energia_llena:
	call calla_carga		;114d   ; calla
	call para_movil		;1150   ; quieto
listo:		; Todo dispuesto; la partida arranca con la primera tecla
	ld a,0ffh		;1153
	ld (0c173h),a		;1155   ; FF = todo listo, a falta de una tecla
	ld a,(0c001h)		;1158   ; la demostracion no espera
	and a			;115b
	jr nz,L_1164		;115c
	call suelta_fuego		;115e   ; por si ya hay algo pulsado
	jp suelta_direccion		;1161
L_1164:
	call arranca_partida		;1164
	call enciende_rayo		;1167   ; en la demostracion el laser va siempre encendido
	call rumbo_demo		;116a
	jp mueve_heroe		;116d
arranca_partida:		; Echa a andar la energia, el empuje y los bichos
	xor a			;1170
	ld (0c173h),a		;1171   ; FF = todo listo, a falta de una tecla
	ld (0c172h),a		;1174   ; FF = la partida esta parada
	ld ix,0c174h		;1177   ; 5 entre 256 por cuadro: 5.273 cuadros, 88 segundos
	ld de,0fb08h		;117b
	call pon_velocidad_movil		;117e   ; su velocidad
	call arranca_movil		;1181   ; en marcha
	call prepara_empuje		;1184   ; el empuje
	ld ix,0c17ah		;1187   ; los vaivenes
	call arranca_movil		;118b   ; en marcha
	ld ix,0c180h		;118e   ; el vaiven largo de los bichos
	call arranca_movil		;1192   ; en marcha
	ld a,(0c2bfh)		;1195   ; FF = sala con tentaculo
	and a			;1198   ; y el tentaculo
	ret z			;1199
	ld ix,0c1a4h		;119a   ; el tentaculo
	jp arranca_movil		;119e   ; en marcha
mueve_energia:		; Cada vez que baja o sube un punto: pinta la barra y, en el recuento, suma puntos
	call pinta_energia		;11a1
	ld a,(0c172h)		;11a4   ; FF = la partida esta parada
	and a			;11a7   ; en la partida no
	ret z			;11a8
	bit 7,(ix+001h)		;11a9   ; la velocidad
	ret z			;11ad   ; y subiendo tampoco
	ld a,(0c280h)		;11ae   ; el nivel
	ld hl,DATA_t_puntos_nivel		;11b1   ; cuanto vale en cada nivel cada punto de energia que baja
	call lee_tabla		;11b4   ; lee el que toca
	and 00fh		;11b7   ; la cifra baja son las centenas
	ld d,a			;11b9
	ld a,(hl)			;11ba   ; y la alta, las decenas
	and 0f0h		;11bb
	ld e,a			;11bd
	jp suma_puntos		;11be   ; los puntos

; ----------------------------------------------------------------------
; DATOS t_puntos_nivel: Puntos por cada punto de energia que quede, un byte
;   por nivel: la cifra baja son centenas y la alta decenas
;   0x11c1..0x11d5  (20 bytes)
DATA_t_puntos_nivel:
	defb 010h,020h,040h,060h,080h,001h,021h,051h,081h,012h,042h,072h,003h,003h,003h,003h,003h,003h,003h,003h	; 11c1  . @`..!Q..Br........

; ======================================================================
; CODIGO 0x11d5..0x1455  (640 bytes)
; ======================================================================


pon_valor:		; Valor A, sin fraccion y con los topes mirados
	ld (ix+000h),a		;11d5   ; el valor
	xor a			;11d8
	ld (ix+004h),a		;11d9   ; la fraccion
	call ajusta_a_topes		;11dc
	jp apunta_topes		;11df
pon_topes:		; D el bajo y E el alto
	ld (ix+002h),d		;11e2   ; el tope bajo
	ld (ix+003h),e		;11e5   ; el tope alto
	ret			;11e8
pon_velocidad_movil:		; Velocidad D entre 2 elevado a E
	ld (ix+001h),d		;11e9   ; la velocidad
	ld a,(ix+005h)		;11ec   ; el divisor y el estado
	and 0f0h		;11ef   ; los bits 0 a 3
	or e			;11f1
	ld (ix+005h),a		;11f2   ; el divisor y el estado
	ret			;11f5
para_movil:
	res 7,(ix+005h)		;11f6   ; el divisor y el estado
	ret			;11fa
arranca_movil:
	set 7,(ix+005h)		;11fb   ; el divisor y el estado
	ret			;11ff
ajusta_a_topes:		; No deja pasar de los topes; C = 10 en el bajo, 20 en el alto
	ld c,000h		;1200
	ld a,(ix+000h)		;1202   ; el valor
	ld d,(ix+003h)		;1205   ; por encima?
	cp d			;1208
	jr c,L_120F		;1209
	ld c,020h		;120b
	jr L_1219		;120d   ; justo en el tope alto
L_120F:
	ld d,a			;120f
	ld a,(ix+002h)		;1210   ; el tope bajo
	cp d			;1213   ; por debajo?
	jr c,L_1219		;1214
	ld d,a			;1216
	ld c,010h		;1217   ; en el bajo
L_1219:
	ld (ix+000h),d		;1219   ; el valor
	ret			;121c
apunta_topes:		; Guarda C en los bits 4 y 5
	ld a,(ix+005h)		;121d   ; el divisor y el estado
	and 0cfh		;1220
	or c			;1222
	ld (ix+005h),a		;1223   ; el divisor y el estado
	ret			;1226
mueve_movil:		; Suma la velocidad al valor y llama a sus rutinas
	ld d,(ix+001h)		;1227   ; la velocidad
	ld e,000h		;122a   ; en 16 bits
	ld a,(ix+005h)		;122c   ; el divisor y el estado
	and 00fh		;122f   ; sin dividir
	jr z,L_123A		;1231
	ld b,a			;1233
L_1234:
	sra d		;1234   ; la mitad, con signo
	rr e		;1236
	djnz L_1234		;1238
L_123A:
	ld l,(ix+004h)		;123a   ; fraccion y valor
	ld h,(ix+000h)		;123d   ; el valor de antes
	push hl			;1240   ; suma
	and a			;1241
	adc hl,de		;1242   ; se ha pasado de 0 o de 255?
	rr a		;1244
	xor d			;1246
	rl a		;1247
	jr nc,L_1252		;1249
	bit 7,d		;124b   ; hacia abajo
	ld h,000h		;124d   ; se queda en cero
	jr nz,L_1252		;124f
	dec h			;1251   ; o en 255
L_1252:
	ld (ix+004h),l		;1252   ; la fraccion
	ld (ix+000h),h		;1255   ; el valor
	call ajusta_a_topes		;1258
	ld a,(ix+005h)		;125b   ; los topes de antes
	cpl			;125e
	ld b,a			;125f
	call apunta_topes		;1260   ; los de ahora
	and b			;1263   ; solo si acaba de llegar
	ld b,a			;1264
	pop af			;1265
	cp (ix+000h)		;1266   ; se ha movido?
	push iy		;1269
	call rutina_si		;126b   ; la primera rutina, si se ha movido
	bit 4,b		;126e   ; la segunda, al llegar al tope bajo
	call rutina_si		;1270
	bit 5,b		;1273   ; la tercera, al llegar al alto
	call rutina_si		;1275
	pop iy		;1278
	ret			;127a
rutina_si:		; Lee la siguiente rutina de la tabla y la llama si no hay cero
	ld e,(iy+000h)		;127b
	ld d,(iy+001h)		;127e
	inc iy		;1281
	inc iy		;1283
	ret z			;1285   ; nada
	push bc			;1286
	push ix		;1287
	push iy		;1289
	call salta_a_DE		;128b   ; la llama
	pop iy		;128e
	pop ix		;1290
	pop bc			;1292
	ret			;1293
salta_a_DE:		; Mete DE en la pila y "vuelve" a ella
	push de			;1294
	ret			;1295
mueve_todos:		; Los nueve moviles
	ld b,009h		;1296   ; nueve
	ld ix,0c174h		;1298   ; la energia
	ld iy,DATA_t_rutinas_moviles		;129c   ; sus rutinas
L_12A0:
	bit 7,(ix+005h)		;12a0   ; el divisor y el estado
	push bc			;12a4   ; en marcha?
	call nz,mueve_movil		;12a5
	pop bc			;12a8
	ld de,00006h		;12a9   ; seis bytes cada movil y cada terna de rutinas
	add ix,de		;12ac
	add iy,de		;12ae
	djnz L_12A0		;12b0
	ret			;12b2

; ----------------------------------------------------------------------
; ===== TAREAS DE PINTAR =====
; ----------------------------------------------------------------------
tareas:		; Una o dos tareas de pintar por cuadro, si estan pedidas
	ld de,0c1aah		;12b3   ; pedido: pintar la sala
	ld hl,01325h		;12b6   ; pintar la sala
	ld a,(de)			;12b9
	ld (0c1b0h),a		;12ba   ; apunta si toca
	and a			;12bd
	jr z,L_12C9		;12be
	call salta_a_HL		;12c0   ; la hace
	xor a			;12c3
	ld (0c1abh),a		;12c4   ; ya no hace falta repintar la banda
	jr L_12D4		;12c7   ; ya no toca la banda
L_12C9:
	ld de,0c1abh		;12c9   ; pedido: repintar la banda de en medio
	ld hl,017ffh		;12cc   ; repintar la banda de en medio
	ld a,(de)			;12cf
	and a			;12d0
	call nz,salta_a_HL		;12d1
L_12D4:
	ld de,0c1aeh		;12d4   ; pedido: los colores de la sala
	ld hl,01c88h		;12d7   ; los colores
	ld a,(de)			;12da
	and a			;12db
	jr z,L_12E7		;12dc   ; no hay colores que poner
	call salta_a_HL		;12de
	xor a			;12e1
	ld (0c1adh),a		;12e2   ; y sobra el parpadeo
	jr L_12F2		;12e5
L_12E7:
	ld de,0c1adh		;12e7   ; pedido: parpadeo de la pared que mata
	ld hl,01c61h		;12ea   ; el parpadeo
	ld a,(de)			;12ed
	and a			;12ee
	call nz,salta_a_HL		;12ef
L_12F2:
	ld de,0c1afh		;12f2   ; pedido: encender la pantalla
	ld hl,01307h		;12f5   ; encender la pantalla
	ld a,(de)			;12f8
	and a			;12f9
	call nz,salta_a_HL		;12fa
	ret			;12fd
salta_a_HL:		; Borra el pedido y salta
	xor a			;12fe
	ld (de),a			;12ff   ; borrado antes de hacerlo
	jp (hl)			;1300   ; las seis tareas estan en src/hero.entries
pide_encender:
	ld a,0ffh		;1301
	ld (0c1afh),a		;1303   ; pedido: encender la pantalla
	ret			;1306
enciende:		; Registro 1: pantalla encendida, 16 KB, interrupciones y sprites de 16x16
	ld b,001h		;1307
	ld c,0e2h		;1309
	jp pon_registro		;130b   ; al VDP
tarea_agua:		; El agua, si este cuadro no se ha pintado la sala
	ld a,(0c1b0h)		;130e   ; este cuadro se ha pintado la sala entera
	and a			;1311
	ret nz			;1312
	ld de,0c1ach		;1313   ; pedido: mover el agua
	ld hl,0183ah		;1316   ; la rutina
	ld a,(de)			;1319
	and a			;131a
	call nz,salta_a_HL		;131b
	ret			;131e
pide_sala:
	ld a,0ffh		;131f
	ld (0c1aah),a		;1321   ; pedido: pintar la sala
	ret			;1324
pinta_sala:		; La sala entera: 17 filas de 32 caracteres
	call borde_negro		;1325   ; el destello, fuera
	ld iy,01800h		;1328
	ld hl,0c29dh		;132c   ; la fila de arriba, con la capa del techo
	ld a,000h		;132f
	ld (0c1b1h),a		;1331   ; que banda se pinta, 0 a 2
	ld c,0e0h		;1334   ; los caracteres E0 en adelante
	call pinta_borde		;1336
	call prepara_tiras		;1339   ; las tres capas, a caracteres
	ld ix,0c0d0h		;133c   ; la banda de arriba
	call pinta_banda		;1340
	ld a,001h		;1343
	ld (0c1b1h),a		;1345   ; que banda se pinta, 0 a 2
	ld ix,0c0f0h		;1348   ; la de en medio
	call pinta_banda		;134c
	ld a,002h		;134f
	ld (0c1b1h),a		;1351   ; que banda se pinta, 0 a 2
	ld ix,0c110h		;1354   ; la de abajo
	call pinta_banda		;1358
	ld hl,0c2b1h		;135b   ; la fila de abajo, con la capa del suelo
	ld c,0f0h		;135e
	call pinta_borde		;1360
	call es_la_ultima		;1363
	call z,pinta_minero		;1366   ; el minero
	jp pon_pared		;1369   ; y la pared que se rompe
prepara_tiras:		; Las tres capas como tiras de 32 caracteres; la primera y la ultima, repetidas
	ld hl,0c29dh		;136c   ; la capa del techo, 40 columnas
	ld de,0c0b0h		;136f   ; la tira del techo
	ld c,000h		;1372   ; sin sumar nada
	push de			;1374
	call tira_de_capa		;1375
	pop hl			;1378
	ld bc,00020h		;1379
	ldir		;137c   ; la de arriba tambien hace de vecina
	ld hl,0c2a7h		;137e   ; la de en medio
	ld c,000h		;1381
	call tira_de_capa		;1383
	ld hl,0c2b1h		;1386   ; y la de abajo
	push de			;1389
	call tira_de_capa		;138a
	pop hl			;138d
	ld bc,00020h		;138e
	ldir		;1391
	ret			;1393
pinta_banda:		; Cinco filas; IX es su tira, y a 32 bytes estan la de arriba y la de abajo
	xor a			;1394
	ld (0c1b3h),a		;1395   ; que caracter de la banda, 0 a 159
	ld (0c1b2h),a		;1398   ; que fila de la banda
L_139B:
	push ix		;139b   ; cada fila
	ld b,020h		;139d   ; 32 caracteres
	ld de,0c050h		;139f   ; la memoria intermedia
L_13A2:
	push bc			;13a2
	ld a,(ix+000h)		;13a3   ; 0: hueco
	cp 000h		;13a6
	jp z,caracter_hueco		;13a8
	cp 001h		;13ab   ; 1: pared entera
	jp z,caracter_pared		;13ad
	jp caracter_borde		;13b0
pon_caracter:
	ld (de),a			;13b3
	inc de			;13b4
	inc ix		;13b5
	ld hl,0c1b3h		;13b7   ; cuenta el caracter
	inc (hl)			;13ba
	pop bc			;13bb
	djnz L_13A2		;13bc
	pop ix		;13be
	call fila_a_vram		;13c0   ; a la pantalla
	ld hl,0c1b2h		;13c3   ; que fila de la banda
	inc (hl)			;13c6
	ld a,(hl)			;13c7
	cp 005h		;13c8   ; cinco filas
	jr c,L_139B		;13ca
	ret			;13cc
caracter_borde:		; De 2 a 5: un lado de la pared
	ld a,(0c29bh)		;13cd   ; la pared que se rompe y como es la sala
	and 002h		;13d0   ; sala que quema
	jr z,L_13DC		;13d2
	ld a,(0c1b1h)		;13d4   ; que banda se pinta, 0 a 2
	cp 001h		;13d7   ; su banda es la de en medio
	jp z,L_144E		;13d9   ; en la de en medio, la que quema
L_13DC:
	ld a,(0c1b2h)		;13dc   ; que fila de la banda
	and a			;13df
	jr z,L_13E9		;13e0   ; la primera fila
	cp 004h		;13e2
	jr z,L_1403		;13e4   ; la ultima
	jp L_1432		;13e6   ; una fila de dentro
L_13E9:
	ld a,(ix-020h)		;13e9   ; la tira de arriba
	and a			;13ec   ; encima hay hueco: borde de arriba
	jp z,L_141D		;13ed
	ld a,(0c29bh)		;13f0   ; la pared que se rompe y como es la sala
	and 002h		;13f3
	jp z,L_1432		;13f5
	ld a,(0c1b1h)		;13f8   ; que banda se pinta, 0 a 2
	cp 002h		;13fb   ; la pared que quema pone borde en las de al lado
	jp nz,L_1432		;13fd
	jp L_141D		;1400
L_1403:
	ld a,(ix+020h)		;1403   ; la tira de abajo
	and a			;1406   ; debajo hay hueco: borde de abajo
	jp z,L_142D		;1407
	ld a,(0c29bh)		;140a   ; la pared que se rompe y como es la sala
	and 002h		;140d
	jp z,L_1432		;140f
	ld a,(0c1b1h)		;1412   ; que banda se pinta, 0 a 2
	cp 000h		;1415
	jp nz,L_1432		;1417
	jp L_142D		;141a
L_141D:
	ld hl,DATA_c_lados_arriba		;141d   ; el borde de arriba
L_1420:
	ld a,(ix+000h)		;1420   ; que hay en la tira
	sub 002h		;1423   ; fuera el 0 y el 1
	call lee_tabla		;1425   ; lee el que toca
	add a,019h		;1428   ; los caracteres 19 en adelante
	jp pon_caracter		;142a
L_142D:
	ld hl,DATA_c_lados_abajo		;142d   ; el borde de abajo
	jr L_1420		;1430
L_1432:
	ld hl,DATA_c_lados		;1432   ; los lados
	ld b,019h		;1435   ; caracteres 19 en adelante
L_1437:
	ld a,(ix+000h)		;1437   ; cinco filas por lado
	sub 002h		;143a
	ld c,a			;143c
	sla a		;143d   ; por cuatro
	sla a		;143f
	add a,c			;1441   ; por cinco
	ld c,a			;1442
	ld a,(0c1b2h)		;1443   ; que fila de la banda
	add a,c			;1446   ; mas la fila
	call lee_tabla		;1447   ; lee el que toca
	add a,b			;144a
	jp pon_caracter		;144b
L_144E:
	ld hl,DATA_c_lados_quema		;144e   ; los lados de la pared que quema
	ld b,027h		;1451   ; caracteres 27 en adelante
	jr L_1437		;1453

; ----------------------------------------------------------------------
; DATOS c_lados: Los lados de la pared: cuatro clases por cinco filas
;   0x1455..0x1469  (20 bytes)
DATA_c_lados:
	defb 002h,000h,000h,004h,002h	; 1455
	defb 001h,005h,001h,005h,001h	; 145a
	defb 002h,004h,002h,004h,002h	; 145f
	defb 003h,003h,005h,005h,003h	; 1464

; ----------------------------------------------------------------------
; DATOS c_lados_arriba: Los lados con hueco encima
;   0x1469..0x146d  (4 bytes)
DATA_c_lados_arriba:
	defb 006h,007h,008h,009h	; 1469

; ----------------------------------------------------------------------
; DATOS c_lados_abajo: Los lados con hueco debajo
;   0x146d..0x1471  (4 bytes)
DATA_c_lados_abajo:
	defb 00ah,00bh,00ch,00dh	; 146d

; ----------------------------------------------------------------------
; DATOS c_lados_quema: Los lados de la pared que mata
;   0x1471..0x1485  (20 bytes)
DATA_c_lados_quema:
	defb 001h,004h,001h,004h,001h	; 1471
	defb 000h,005h,005h,000h,000h	; 1476
	defb 002h,004h,004h,002h,003h	; 147b
	defb 002h,005h,005h,002h,003h	; 1480

; ======================================================================
; CODIGO 0x1485..0x14c7  (66 bytes)
; ======================================================================


caracter_hueco:		; El fondo
	ld a,(0c1b2h)		;1485   ; que fila de la banda
	cp 003h		;1488
	ld a,(ix-020h)		;148a   ; las tres primeras miran arriba
	jr c,L_1492		;148d
	ld a,(ix+020h)		;148f   ; las dos ultimas, abajo
L_1492:
	cp 001h		;1492   ; pared entera al lado: sombra
	jp z,L_149A		;1494
	jp L_14A8		;1497
L_149A:
	ld hl,DATA_c_sombra		;149a   ; los 32 sitios de la sombra
	call sitio_de_banda		;149d   ; en cual de los 160
	call lee_tabla		;14a0   ; lee el que toca
	add a,00ch		;14a3   ; caracteres 0C en adelante
	jp pon_caracter		;14a5
L_14A8:
	ld hl,01000h		;14a8   ; las motas salen de los bytes del propio programa, desde 0x1000
	ld a,(0c1b1h)		;14ab   ; que banda se pinta, 0 a 2
	sla a		;14ae   ; cuatro bytes por banda
	sla a		;14b0
	call lee_tabla		;14b2   ; lee el que toca
	ld a,(0c1b3h)		;14b5   ; que caracter de la banda, 0 a 159
	call lee_tabla		;14b8   ; lee el que toca
	and 00fh		;14bb   ; un numero de 0 a 15
	cp 003h		;14bd   ; menos de 3: una mota
	jr c,L_14C2		;14bf
	xor a			;14c1   ; casi siempre, nada
L_14C2:
	add a,016h		;14c2   ; caracteres 16, 17 y 18
	jp pon_caracter		;14c4   ; y a la fila

; ----------------------------------------------------------------------
; DATOS c_sombra: La sombra junto a la pared, 160 sitios
;   0x14c7..0x1567  (160 bytes)
DATA_c_sombra:
	defb 004h,006h,005h,005h,006h,004h,006h,006h,004h,006h,005h,006h,005h,004h,006h,005h,004h,006h,006h,005h,004h,004h,006h,004h,005h,006h,005h,005h,006h,004h,005h,005h	; 14c7  ................................
	defb 00ah,00bh,000h,00ch,00ah,00bh,003h,00ah,00bh,000h,00ah,00ch,00ah,00bh,000h,00bh,00ah,00bh,00ah,001h,00bh,000h,00ah,00ah,000h,00bh,003h,001h,00ah,00bh,000h,00ah	; 14e7  ................................
	defb 00ch,00ah,001h,00ah,00ch,00ah,001h,00ch,00ah,001h,00ah,00ah,00ch,00ah,001h,00ch,00ah,001h,00bh,00ah,00ah,00ch,00ah,00ah,001h,00ah,001h,00bh,00ah,003h,001h,00bh	; 1507  ................................
	defb 00ah,003h,00bh,002h,00bh,00ah,002h,00bh,00ah,003h,00ch,00ah,001h,00ch,002h,00ah,00ch,002h,003h,00ch,00bh,00ah,00bh,00ch,002h,00ch,003h,00ch,00ah,002h,00ch,00ah	; 1527  ................................
	defb 007h,008h,009h,007h,007h,009h,009h,008h,007h,009h,007h,008h,009h,008h,009h,008h,009h,007h,007h,007h,008h,009h,008h,009h,008h,007h,009h,008h,009h,007h,008h,008h	; 1547  ................................

; ======================================================================
; CODIGO 0x1567..0x15ed  (134 bytes)
; ======================================================================


caracter_pared:		; La pared entera: igual que los lados, con otras tablas
	ld a,(0c29bh)		;1567   ; la pared que se rompe y como es la sala
	and 002h		;156a   ; sala que quema
	jr z,L_1576		;156c
	ld a,(0c1b1h)		;156e   ; que banda se pinta, 0 a 2
	cp 001h		;1571
	jp z,L_15E6		;1573   ; en la de en medio, la que quema
L_1576:
	ld a,(0c1b2h)		;1576   ; la primera fila
	and a			;1579
	jr z,L_1583		;157a
	cp 004h		;157c   ; la ultima
	jr z,L_159D		;157e
	jp L_15D7		;1580   ; una fila de dentro
L_1583:
	ld a,(ix-020h)		;1583   ; la tira de arriba
	and a			;1586
	jp z,L_15B7		;1587   ; encima hay hueco
	ld a,(0c29bh)		;158a   ; la pared que se rompe y como es la sala
	and 002h		;158d
	jp z,L_15D7		;158f
	ld a,(0c1b1h)		;1592   ; que banda se pinta, 0 a 2
	cp 002h		;1595
	jp nz,L_15D7		;1597
	jp L_15B7		;159a
L_159D:
	ld a,(ix+020h)		;159d   ; el caracter de al lado
	and a			;15a0
	jp z,L_15C5		;15a1   ; debajo hay hueco
	ld a,(0c29bh)		;15a4   ; la pared que se rompe y como es la sala
	and 002h		;15a7
	jp z,L_15D7		;15a9
	ld a,(0c1b1h)		;15ac   ; que banda se pinta, 0 a 2
	cp 000h		;15af
	jp nz,L_15D7		;15b1
	jp L_15C5		;15b4
L_15B7:
	ld hl,DATA_c_borde		;15b7   ; borde de arriba
	ld a,(0c1b3h)		;15ba   ; que caracter de la banda, 0 a 159
	and 01fh		;15bd   ; se repite cada 32
	call lee_tabla		;15bf   ; lee el que toca
	jp pon_caracter		;15c2
L_15C5:
	ld hl,DATA_c_borde		;15c5   ; borde de abajo
	ld a,(0c1b3h)		;15c8   ; que caracter de la banda, 0 a 159
	neg		;15cb   ; al reves
	and 01fh		;15cd   ; en orden contrario
	call lee_tabla		;15cf   ; lee el que toca
	add a,003h		;15d2   ; los tres dibujos de abajo
	jp pon_caracter		;15d4
L_15D7:
	ld hl,DATA_c_piedra		;15d7   ; piedra
	ld b,000h		;15da   ; caracteres 0 en adelante
L_15DC:
	call sitio_de_banda		;15dc
	call lee_tabla		;15df   ; lee el que toca
	add a,b			;15e2
	jp pon_caracter		;15e3
L_15E6:
	ld hl,DATA_c_quema		;15e6   ; la que quema
	ld b,027h		;15e9   ; caracteres 27 en adelante
	jr L_15DC		;15eb

; ----------------------------------------------------------------------
; DATOS c_piedra: La piedra, 160 sitios
;   0x15ed..0x168d  (160 bytes)
DATA_c_piedra:
	defb 004h,001h,005h,004h,000h,001h,004h,005h,001h,000h,002h,002h,004h,001h,004h,005h,004h,000h,002h,003h,002h,004h,005h,001h,000h,001h,004h,002h,001h,000h,000h,004h	; 15ed  ................................
	defb 002h,002h,000h,004h,002h,003h,002h,003h,002h,004h,000h,005h,002h,003h,002h,004h,005h,004h,005h,000h,005h,005h,004h,000h,002h,002h,003h,002h,003h,002h,004h,005h	; 160d  ................................
	defb 002h,000h,003h,002h,001h,000h,001h,000h,004h,002h,003h,002h,000h,000h,004h,002h,003h,005h,004h,002h,003h,003h,002h,002h,004h,001h,000h,005h,000h,004h,002h,003h	; 162d  ................................
	defb 001h,004h,001h,000h,001h,004h,004h,002h,005h,004h,001h,000h,004h,005h,005h,004h,000h,000h,005h,004h,000h,000h,000h,005h,002h,005h,004h,000h,002h,005h,004h,000h	; 164d  ................................
	defb 000h,002h,003h,002h,004h,000h,002h,005h,000h,002h,002h,004h,002h,003h,000h,005h,002h,002h,004h,005h,002h,002h,005h,004h,000h,002h,003h,002h,004h,000h,005h,002h	; 166d  ................................

; ----------------------------------------------------------------------
; DATOS c_borde: El borde de la piedra, 32 columnas; con 3 mas, el de abajo
;   0x168d..0x16ad  (32 bytes)
DATA_c_borde:
	defb 006h,007h,008h,007h,007h,008h,006h,007h,008h,006h,007h,008h,006h,007h,008h,006h,007h,006h,008h,006h,008h,007h,008h,007h,007h,006h,006h,007h,006h,008h,006h,007h	; 168d  ................................

; ----------------------------------------------------------------------
; DATOS c_quema: La pared que mata, 160 sitios
;   0x16ad..0x174d  (160 bytes)
DATA_c_quema:
	defb 004h,005h,003h,003h,004h,003h,004h,003h,002h,005h,002h,005h,003h,003h,004h,002h,003h,001h,002h,004h,002h,003h,004h,003h,002h,003h,005h,002h,005h,002h,005h,003h	; 16ad  ................................
	defb 003h,003h,004h,002h,003h,004h,003h,004h,003h,003h,004h,002h,003h,002h,002h,004h,002h,004h,003h,002h,004h,002h,002h,004h,003h,002h,002h,004h,002h,003h,004h,004h	; 16cd  ................................
	defb 002h,002h,004h,004h,003h,003h,002h,004h,002h,004h,003h,005h,004h,002h,003h,003h,005h,004h,003h,003h,002h,005h,002h,001h,002h,002h,004h,002h,003h,005h,002h,003h	; 16ed  ................................
	defb 005h,004h,002h,004h,005h,003h,004h,003h,005h,001h,001h,003h,002h,005h,003h,004h,002h,003h,002h,005h,003h,003h,003h,004h,005h,003h,005h,003h,004h,003h,003h,002h	; 170d  ................................
	defb 003h,002h,004h,002h,004h,002h,003h,003h,003h,004h,002h,004h,003h,003h,002h,003h,002h,005h,004h,002h,004h,004h,002h,003h,002h,004h,003h,002h,005h,003h,002h,005h	; 172d  ................................

; ======================================================================
; CODIGO 0x174d..0x17c9  (124 bytes)
; ======================================================================


sitio_de_banda:		; Un sitio de la tabla de 160, corrido ocho por banda
	ld a,(0c1b3h)		;174d   ; que caracter de la banda, 0 a 159
	ld c,a			;1750   ; en que caracter
	ld a,(0c1b1h)		;1751   ; que banda se pinta, 0 a 2
	sla a		;1754   ; ocho por banda
	sla a		;1756
	sla a		;1758
	add a,c			;175a   ; los corre
	and 01fh		;175b   ; solo se corre la columna
	ld c,a			;175d
	ld a,(0c1b3h)		;175e   ; que caracter de la banda, 0 a 159
	and 0e0h		;1761   ; la fila, sin tocar
	or c			;1763   ; juntas
	ret			;1764
tira_de_capa:		; Diez medios bytes a 32 caracteres, tres por cada medio byte
	push bc			;1765
	push hl			;1766
	push ix		;1767
	push hl			;1769
	pop ix		;176a   ; IX, la capa
	ld b,001h		;176c   ; desde la segunda columna
	inc de			;176e   ; la primera se rellena al final
	push de			;176f
L_1770:
	ld a,(ix+000h)		;1770   ; el medio byte
	sla a		;1773   ; por tres
	add a,(ix+000h)		;1775   ; el medio byte
	ld hl,DATA_t_medio_byte		;1778   ; los trozos
	call lee_tabla		;177b   ; que tres trozos
	inc hl			;177e
	cp 001h		;177f   ; si el primero es pared, mira al vecino de la izquierda
	call z,borde_izquierdo		;1781   ; el lado, si acaba ahi
	add a,c			;1784
	ld (de),a			;1785   ; mas el de base
	inc de			;1786
	inc b			;1787
	ld a,(hl)			;1788   ; el del centro va tal cual
	inc hl			;1789
	add a,c			;178a
	ld (de),a			;178b   ; a la tira
	inc de			;178c
	inc b			;178d
	ld a,(hl)			;178e
	cp 001h		;178f   ; si el tercero es pared, mira al de la derecha
	call z,borde_derecho		;1791   ; el lado, si acaba ahi
	add a,c			;1794
	ld (de),a			;1795   ; a la tira
	inc de			;1796
	inc b			;1797
	inc ix		;1798   ; el medio byte siguiente
	ld a,b			;179a
	cp 01fh		;179b   ; treinta
	jr c,L_1770		;179d
	dec de			;179f   ; la ultima se repite
	ld a,(de)			;17a0
	inc de			;17a1
	ld (de),a			;17a2   ; columna 31
	inc de			;17a3
	pop hl			;17a4
	ld a,(hl)			;17a5   ; y la primera
	dec hl			;17a6
	ld (hl),a			;17a7   ; columna 0
	pop ix		;17a8
	pop hl			;17aa
	pop bc			;17ab
	ret			;17ac
borde_izquierdo:		; Pared entera si sigue por la izquierda; si no, un lado
	bit 0,(ix-001h)		;17ad   ; el ultimo bit del medio byte de la izquierda
	ret nz			;17b1
	ld a,b			;17b2   ; en la punta, entera
	cp 001h		;17b3   ; es la columna 1?
	ld a,001h		;17b5
	ret z			;17b7
	ld a,005h		;17b8   ; 5: el lado izquierdo
	ret			;17ba
borde_derecho:		; Lo mismo por la derecha
	bit 3,(ix+001h)		;17bb   ; el de la derecha
	ret nz			;17bf   ; sigue la pared
	ld a,b			;17c0
	cp 01eh		;17c1   ; es la columna 30?
	ld a,001h		;17c3
	ret z			;17c5
	ld a,004h		;17c6   ; 4: el lado derecho
	ret			;17c8

; ----------------------------------------------------------------------
; DATOS t_medio_byte: Los tres trozos de cada medio byte de pared: 0 hueco, 1
;   pared, 2 a 5 lados
;   0x17c9..0x17f9  (48 bytes)
DATA_t_medio_byte:
	defb 000h,000h,000h	; 17c9
	defb 000h,000h,005h	; 17cc
	defb 000h,003h,000h	; 17cf
	defb 000h,003h,001h	; 17d2
	defb 003h,002h,000h	; 17d5
	defb 003h,002h,005h	; 17d8
	defb 003h,004h,000h	; 17db
	defb 003h,001h,001h	; 17de
	defb 002h,000h,000h	; 17e1
	defb 002h,000h,005h	; 17e4
	defb 002h,003h,000h	; 17e7
	defb 002h,003h,001h	; 17ea
	defb 001h,002h,000h	; 17ed
	defb 001h,002h,005h	; 17f0
	defb 001h,004h,000h	; 17f3
	defb 001h,001h,001h	; 17f6

; ======================================================================
; CODIGO 0x17f9..0x1908  (271 bytes)
; ======================================================================


pide_banda:
	ld a,0ffh		;17f9
	ld (0c1abh),a		;17fb   ; pedido: repintar la banda de en medio
	ret			;17fe
repinta_banda:		; La banda de en medio otra vez, para la pared que se cierra
	ld a,(0c25dh)		;17ff   ; la cuenta de la muerte
	and a			;1802   ; si el heroe esta muriendo
	jr z,L_180B		;1803
	call mascaras_pared		;1805   ; tambien su mascara
	call pinta_heroe_ya		;1808
L_180B:
	call borde_negro		;180b
	call prepara_tiras		;180e
	ld iy,018c0h		;1811
	ld a,001h		;1815
	ld (0c1b1h),a		;1817   ; que banda se pinta, 0 a 2
	ld ix,0c0f0h		;181a   ; la tira de la banda de en medio
	call pinta_banda		;181e
	ret			;1821
mueve_agua:		; Pide mover el agua cada cuatro cuadros
	ld a,(0c2c0h)		;1822   ; FF = abajo hay agua
	and a			;1825
	ret z			;1826
	ld a,(0c03dh)		;1827   ; el contador de cuadros
	neg		;182a
	and 003h		;182c
	cp 003h		;182e
	jp z,pide_agua		;1830
	ret			;1833
pide_agua:
	ld a,0ffh		;1834
	ld (0c1ach),a		;1836   ; pedido: mover el agua
	ret			;1839
pinta_agua:		; La fila de abajo, con el agua corrida
	ld iy,01a00h		;183a
	ld hl,0c2b1h		;183e   ; la capa del suelo, 40 columnas
	ld c,0f0h		;1841
pinta_borde:		; Una fila de borde: cuatro variantes que van cambiando de columna en columna
	ld de,0c050h		;1843   ; la memoria intermedia
	call tira_de_capa		;1846   ; 32 caracteres
	ld a,c			;1849   ; la de arriba no tiene agua
	cp 0f0h		;184a   ; es la fila de abajo?
	ld c,003h		;184c   ; fase fija
	jr nz,L_1860		;184e
	ld a,(0c2c0h)		;1850   ; FF = abajo hay agua
	and a			;1853   ; en esta sala no hay
	jr z,L_1860		;1854
	ld a,(0c03dh)		;1856   ; el contador de cuadros
	neg		;1859   ; hacia el otro lado
	srl a		;185b   ; cada cuatro cuadros
	srl a		;185d
	ld c,a			;185f
L_1860:
	push hl			;1860
	ld hl,0c050h		;1861   ; la memoria intermedia
	ld b,020h		;1864   ; 32 columnas
L_1866:
	bit 2,(hl)		;1866   ; los lados
	jr z,L_1870		;1868
	ld a,(hl)			;186a   ; cuentan como pared entera
	and 0f8h		;186b   ; el lado
	or 001h		;186d   ; pasa a pared entera
	ld (hl),a			;186f
L_1870:
	ld a,b			;1870   ; cada ocho columnas cambia de sentido
	and 007h		;1871   ; cada ocho
	jr z,L_187C		;1873
	bit 3,b		;1875   ; una vez sube y otra baja
	jr nz,L_187B		;1877
	inc c			;1879   ; una variante mas
	inc c			;187a
L_187B:
	dec c			;187b   ; una menos
L_187C:
	ld a,c			;187c
	bit 2,a		;187d   ; de 4 a 7
	jr z,L_1882		;187f
	cpl			;1881   ; 0 1 2 3 3 2 1 0
L_1882:
	and 003h		;1882   ; de 0 a 3
	sla a		;1884   ; cuatro caracteres por variante
	sla a		;1886
	add a,(hl)			;1888   ; mas el caracter
	ld (hl),a			;1889
	inc hl			;188a
	djnz L_1866		;188b
	pop hl			;188d
fila_a_vram:		; La fila de la memoria intermedia a IY; IY pasa a la siguiente
	push iy		;188e
	pop de			;1890   ; donde va
	ld c,020h		;1891   ; 32 caracteres
	call a_vram		;1893   ; a la VRAM
	push de			;1896
	pop iy		;1897   ; la fila siguiente
	ret			;1899
pinta_pared:		; La pared que se rompe: dos columnas de cinco caracteres
	ld a,(0c29bh)		;189a   ; la pared que se rompe y como es la sala
	srl a		;189d   ; la columna
	srl a		;189f
	sla a		;18a1
	ld b,a			;18a3   ; por dos
	sla a		;18a4
	add a,b			;18a6   ; por seis
	add a,008h		;18a7   ; seis puntos por columna, mas ocho
	bit 1,b		;18a9   ; las columnas impares
	jr z,L_18AF		;18ab
	sub 002h		;18ad   ; y encajada a cuatro
L_18AF:
	ld (0c1b4h),a		;18af   ; la X en puntos de la pared que se rompe
	srl a		;18b2   ; a caracteres
	srl a		;18b4
	srl a		;18b6
	ld hl,018c0h		;18b8   ; la primera fila de la banda de en medio
	call lee_tabla		;18bb   ; lee el que toca
	ex de,hl			;18be   ; la fila 6 de la pantalla
	ld b,005h		;18bf   ; la columna izquierda rota?
	call mira_hecho		;18c1   ; mira si ya esta hecho
	ld c,001h		;18c4   ; rota: uno
	jr nz,L_18CA		;18c6
	ld c,000h		;18c8   ; entera: cero
L_18CA:
	ld b,004h		;18ca   ; la derecha?
	call mira_hecho		;18cc   ; mira si ya esta hecho
	ld a,001h		;18cf   ; rota: uno
	jr nz,L_18D4		;18d1
	xor a			;18d3   ; entera: cero
L_18D4:
	add a,c			;18d4   ; cuantas rotas
	jr z,L_18E1		;18d5
	dec a			;18d7
	jr z,L_18DC		;18d8
	jr L_18F1		;18da
L_18DC:
	ld hl,DATA_c_pared_media		;18dc   ; una
	jr L_18E4		;18df
L_18E1:
	ld hl,DATA_c_pared_entera		;18e1   ; ninguna
L_18E4:
	call elige_mitad		;18e4   ; mitad izquierda
	call pinta_columna		;18e7   ; y derecha
	ld bc,00005h		;18ea   ; las otras cinco
	add hl,bc			;18ed
	jp pinta_columna		;18ee
L_18F1:
	ld hl,DATA_c_pared_rota		;18f1   ; las dos: fondo
	call pinta_columna		;18f4   ; la izquierda
	ld hl,01935h		;18f7   ; la derecha
	jp pinta_columna		;18fa
elige_mitad:		; Dos juegos, segun si empieza en mitad de un caracter
	ld a,(0c1b4h)		;18fd   ; la X en puntos de la pared que se rompe
	bit 2,a		;1900   ; cae en mitad de un caracter
	ret nz			;1902
	ld a,00ah		;1903   ; el otro juego
	jp lee_tabla		;1905   ; lee el que toca

; ----------------------------------------------------------------------
; DATOS c_pared_entera: La pared que se rompe, entera: dos columnas de cinco,
;   y otras dos para el otro encaje
;   0x1908..0x191c  (20 bytes)
DATA_c_pared_entera:
	defb 0b7h,0b6h,0b7h,0b6h,0b7h	; 1908
	defb 0b8h,0b9h,0b8h,0b9h,0b8h	; 190d
	defb 0bbh,0bah,0bbh,0bah,0bbh	; 1912
	defb 0bch,0bdh,0bch,0bdh,0bch	; 1917

; ----------------------------------------------------------------------
; DATOS c_pared_media: Con una de las dos columnas rota
;   0x191c..0x1930  (20 bytes)
DATA_c_pared_media:
	defb 02eh,02dh,02eh,02dh,02eh	; 191c
	defb 02fh,030h,02fh,030h,02fh	; 1921
	defb 032h,031h,032h,031h,032h	; 1926
	defb 033h,034h,033h,034h,033h	; 192b

; ----------------------------------------------------------------------
; DATOS c_pared_rota: Rota del todo
;   0x1930..0x193a  (10 bytes)
DATA_c_pared_rota:
	defb 012h,017h,016h,018h,035h	; 1930
	defb 012h,016h,018h,016h,036h	; 1935

; ======================================================================
; CODIGO 0x193a..0x1989  (79 bytes)
; ======================================================================


pinta_columna:		; Cinco caracteres hacia abajo
	push hl			;193a
	push de			;193b
	ld b,005h		;193c
L_193E:
	push bc			;193e
	ld a,(hl)			;193f
	inc hl			;1940
	ld (0c050h),a		;1941   ; la memoria intermedia
	ld c,001h		;1944
	call a_vram		;1946   ; a la VRAM
	ex de,hl			;1949
	ld bc,0001fh		;194a   ; la fila siguiente
	add hl,bc			;194d
	ex de,hl			;194e
	pop bc			;194f
	djnz L_193E		;1950
	pop de			;1952
	pop hl			;1953
	inc de			;1954   ; la columna siguiente
	ret			;1955
descomprime_a_vram:		; Descomprime HL y lo copia a la VRAM; quedan listos para el siguiente
	call descomprime		;1956   ; a la memoria intermedia
	jp a_vram		;1959   ; a la VRAM
pinta_olas:		; Los 16 caracteres del agua o de la lava
	push bc			;195c
	ld c,(hl)			;195d
	inc hl			;195e
	call dibuja_ola		;195f
	ld c,020h		;1962
	call a_vram		;1964   ; a la VRAM
	pop bc			;1967
	djnz pinta_olas		;1968
	ret			;196a
dibuja_ola:		; Cuatro caracteres: un mismo dibujo con unas filas quitadas
	push de			;196b
	push hl			;196c
	ld de,0c050h		;196d   ; cuatro bytes base
	ld hl,DATA_g_ola		;1970
	ld b,004h		;1973
L_1975:
	push bc			;1975
	ld b,008h		;1976
L_1978:
	ld a,(hl)			;1978   ; el byte
	rlc c		;1979   ; esta fila se ve?
	jr c,L_197E		;197b
	xor a			;197d   ; no
L_197E:
	ld (de),a			;197e
	inc de			;197f
	djnz L_1978		;1980
	inc hl			;1982
	pop bc			;1983
	djnz L_1975		;1984
	pop hl			;1986
	pop de			;1987
	ret			;1988

; ----------------------------------------------------------------------
; DATOS t_olas_arriba: Que filas se ven en cada variante del borde de arriba
;   0x1989..0x198d  (4 bytes)
DATA_t_olas_arriba:
	defb 001h,003h,007h,00fh	; 1989

; ----------------------------------------------------------------------
; DATOS t_olas_abajo: Y en las del agua
;   0x198d..0x1991  (4 bytes)
DATA_t_olas_abajo:
	defb 0e0h,0f0h,0f8h,0fch	; 198d

; ----------------------------------------------------------------------
; DATOS r_piedra_1: Comprimido: los primeros caracteres de las dos bandas
;   0x1991..0x1a54  (195 bytes)
DATA_r_piedra_1:
	defb 0e0h,020h,063h,0f7h,0dfh,0fdh,0bch,0efh,07bh,000h,040h,0d9h,0fdh,0ffh,0f9h,0edh	; 1991  . c.....{.@.....
	defb 0dfh,0fbh,06eh,0fbh,0b7h,0ffh,0fdh,0d8h,008h,0f7h,09dh,0feh,0b7h,0cfh,085h,000h	; 19a1  ..n.............
	defb 000h,0beh,0fbh,0dfh,0e7h,0efh,0bch,0fbh,06fh,06fh,0f6h,01dh,0dfh,07bh,0f2h,0dbh	; 19b1  ........oo...{..
	defb 0beh,0ffh,07fh,07fh,01ch,00ch,00ch,098h,0c1h,0fbh,0f9h,079h,004h,006h,0ddh,0b7h	; 19c1  ...........y....
	defb 0feh,0dfh,08fh,043h,021h,034h,0deh,0fbh,0ffh,0beh,0ebh,0f1h,020h,006h,08fh,0dbh	; 19d1  ...C!4...... ...
	defb 0f7h,0bah,0dfh,0d6h,073h,030h,010h,084h,0efh,0c7h,010h,010h,030h,030h,03ch,07fh	; 19e1  ....s0......00<.
	defb 0ffh,0d0h,095h,055h,04ah,032h,02ah,024h,02ch,014h,01ch,008h,00ch,008h,008h,010h	; 19f1  ...UJ2*$,.......
	defb 01ch,014h,01ch,034h,024h,02ch,0eah,0a2h,056h,055h,038h,011h,012h,002h,024h,01ah	; 1a01  ...4$,..VU8...$.
	defb 008h,011h,0fdh,0d5h,06ch,054h,02ch,006h,082h,015h,0efh,076h,034h,02eh,04ch,0bah	; 1a11  ....lT,....v4.L.
	defb 0e0h,004h,0bfh,0dbh,07ah,060h,040h,002h,042h,004h,002h,005h,066h,004h,02ah,06ch	; 1a21  ....z`@.B...f.*l
	defb 0c5h,0bdh,041h,0c0h,0b2h,058h,034h,034h,054h,0eeh,004h,042h,002h,040h,060h,07ah	; 1a31  ..A..X44T..B.@`z
	defb 0dbh,0bfh,00bh,000h,08dh,004h,000h,000h,010h,000h,000h,040h,000h,000h,020h,001h	; 1a41  ...........@.. .
	defb 000h,000h,000h	; 1a51

; ----------------------------------------------------------------------
; DATOS r_piedra_2: Comprimido: los siguientes
;   0x1a54..0x1b48  (244 bytes)
DATA_r_piedra_2:
	defb 0f0h,0e8h,0e0h,0b0h,0e0h,0c1h,0e0h,0f0h,074h,027h,00eh,007h,003h,04fh,00dh,007h	; 1a54  ........t'...O..
	defb 017h,07eh,0feh,0d3h,0f6h,0fch,0beh,06bh,0feh,07fh,0ddh,06fh,03fh,0f7h,0ceh,07fh	; 1a64  .~.....k...o?...
	defb 077h,0f8h,0ech,0fch,0b8h,0f1h,0f8h,078h,0f4h,01dh,00fh,00bh,00fh,01fh,037h,03fh	; 1a74  w......x......7?
	defb 01eh,084h,0c0h,0e2h,0c0h,0e8h,0f0h,0d1h,070h,001h,003h,016h,007h,04fh,00dh,00fh	; 1a84  ........p....O..
	defb 017h,0c4h,070h,0d0h,0f8h,0bfh,0ffh,0b7h,0deh,085h,00fh,017h,07eh,0bfh,0f7h,0fbh	; 1a94  ..p.........~...
	defb 0dfh,0b1h,0f0h,0f0h,0c0h,0e2h,0e0h,0c0h,080h,04eh,00fh,00fh,007h,006h,08bh,007h	; 1aa4  .........N......
	defb 003h,0bfh,0eeh,0fbh,07fh,0bah,0f0h,0e8h,0c0h,0beh,0efh,0efh,0f7h,03eh,017h,00fh	; 1ab4  .............>..
	defb 043h,0b0h,004h,00bh,01bh,00eh,006h,01bh,00dh,00dh,0d0h,0b0h,060h,0b0h,0f8h,078h	; 1ac4  C...........`..x
	defb 0b0h,090h,08eh,0ffh,059h,051h,087h,0bch,0ffh,07ch,03ch,078h,0e2h,0f6h,077h,0f3h	; 1ad4  ....YQ...|<x..w.
	defb 0ddh,00dh,03ch,0f8h,0f0h,0ach,084h,0beh,0e8h,0cch,01eh,03fh,079h,037h,006h,03ch	; 1ae4  ..<........?y7.<
	defb 01fh,01fh,0d0h,00eh,00eh,004h,000h,002h,005h,001h,003h,007h,007h,003h,000h,004h	; 1af4  ................
	defb 003h,007h,00fh,080h,086h,037h,07bh,07dh,03ch,008h,062h,0f0h,0eeh,0deh,01eh,0ech	; 1b04  .....7{}<.b.....
	defb 0e3h,0e7h,0ceh,0efh,0eeh,04dh,001h,02eh,05eh,01eh,03ch,078h,078h,033h,007h,047h	; 1b14  .....M..^.<xx3.G
	defb 033h,070h,0f6h,000h,060h,070h,0b0h,0d0h,0c0h,080h,020h,000h,0e0h,0e0h,0e0h,0c0h	; 1b24  3p..`p.... .....
	defb 030h,070h,0e0h,000h,000h,002h,014h,001h,08ch,01dh,03bh,000h,000h,000h,0d2h,0e4h	; 1b34  0p........;.....
	defb 070h,086h,0efh,000h	; 1b44

; ======================================================================
; CODIGO 0x1b48..0x1c07  (191 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== GRAFICOS Y COLORES =====
; ----------------------------------------------------------------------
carga_graficos:		; Descomprime todos los caracteres y sus colores. Los sprites van aparte
	ld de,00000h		;1b48   ; el primer tercio
	ld hl,DATA_r_piedra_1		;1b4b
	call descomprime_a_vram		;1b4e   ; a la VRAM
	call descomprime_a_vram		;1b51   ; a la VRAM
	ld de,00800h		;1b54   ; el segundo, iguales
	ld hl,DATA_r_piedra_1		;1b57
	call descomprime_a_vram		;1b5a   ; a la VRAM
	call descomprime_a_vram		;1b5d   ; a la VRAM
	ld de,005b0h		;1b60   ; el minero y el rotulo
	ld hl,DATA_r_pared_rompe		;1b63
	call descomprime_a_vram		;1b66   ; a la VRAM
	ld hl,DATA_r_game_over		;1b69
	call descomprime_a_vram		;1b6c   ; a la VRAM
	ld de,00db0h		;1b6f
	ld hl,DATA_r_pared_rompe		;1b72
	call descomprime_a_vram		;1b75   ; a la VRAM
	ld hl,DATA_r_game_over		;1b78
	call descomprime_a_vram		;1b7b   ; a la VRAM
	ld hl,DATA_r_minero		;1b7e
	call descomprime_a_vram		;1b81   ; a la VRAM
	call espejo		;1b84   ; el minero, del reves
	call a_vram		;1b87   ; a la VRAM
	ld de,00700h		;1b8a
	ld hl,DATA_t_olas_arriba		;1b8d
	ld b,004h		;1b90
	call pinta_olas		;1b92
	ld de,00f00h		;1b95
	ld hl,DATA_t_olas_arriba		;1b98
	ld b,004h		;1b9b
	call pinta_olas		;1b9d
	ld de,025b0h		;1ba0
	ld hl,DATA_r_color_pared		;1ba3
	call descomprime_a_vram		;1ba6   ; a la VRAM
	ld hl,DATA_r_color_game_over		;1ba9
	call descomprime_a_vram		;1bac   ; a la VRAM
	ld de,02db0h		;1baf
	ld hl,DATA_r_color_pared		;1bb2
	call descomprime_a_vram		;1bb5   ; a la VRAM
	ld hl,DATA_r_color_game_over		;1bb8
	call descomprime_a_vram		;1bbb   ; a la VRAM
	ld hl,DATA_r_color_minero		;1bbe
	call descomprime		;1bc1   ; a la memoria intermedia
	ld de,0c060h		;1bc4   ; los colores del minero
	ld bc,00710h		;1bc7
	call repite_bloque		;1bca   ; ocho veces los mismos 16
	ld c,080h		;1bcd
	ld de,02e80h		;1bcf
	call a_vram		;1bd2   ; a la VRAM
	ld hl,DATA_r_marcador_1		;1bd5   ; el marcador: cifras, iconos y letras
	ld de,01000h		;1bd8
	call descomprime_a_vram		;1bdb   ; a la VRAM
	call descomprime_a_vram		;1bde   ; a la VRAM
	call descomprime_a_vram		;1be1   ; a la VRAM
	ld hl,DATA_r_color_marcador_1		;1be4   ; sus colores
	ld de,03000h		;1be7
	call descomprime_a_vram		;1bea   ; a la VRAM
	call descomprime_a_vram		;1bed   ; a la VRAM
	call descomprime_a_vram		;1bf0   ; a la VRAM
	ld hl,DATA_r_panel		;1bf3   ; el panel, filas 17 a 23
	ld de,01a20h		;1bf6   ; direccion de la VRAM
	call descomprime_a_vram		;1bf9   ; a la VRAM
	ld hl,DATA_t_olas_abajo		;1bfc   ; el agua, en el ultimo tercio
	ld de,01780h		;1bff
	ld b,004h		;1c02
	jp pinta_olas		;1c04

; ----------------------------------------------------------------------
; DATOS r_pared_rompe: Comprimido: la pared que se rompe, ocho caracteres
;   0x1c07..0x1c49  (66 bytes)
DATA_r_pared_rompe:
	defb 0c0h,007h,00fh,00fh,004h,001h,007h,00fh,00fh,00fh,00fh,007h,008h,01eh,01dh,01bh	; 1c07  ................
	defb 00bh,0c6h,0dfh,09fh,03fh,03fh,09fh,0deh,0c0h,0f6h,0f6h,0eeh,00eh,0ech,0f3h,0f7h	; 1c17  ....??..........
	defb 0e1h,03fh,07fh,07fh,078h,027h,00fh,03fh,07fh,07eh,07eh,03ch,041h,0f1h,0ech,0deh	; 1c27  .?..x'.?.~~<A...
	defb 05eh,030h,0f8h,0f8h,0f8h,0f8h,0f8h,0f0h,000h,0b0h,0b0h,070h,070h,060h,098h,0b8h	; 1c37  ^0.........pp`..
	defb 008h,000h	; 1c47

; ----------------------------------------------------------------------
; DATOS r_color_pared: Comprimido: su color
;   0x1c49..0x1c4c  (3 bytes)
DATA_r_color_pared:
	defb 040h,0e0h,000h	; 1c49

; ======================================================================
; CODIGO 0x1c4c..0x1ce5  (153 bytes)
; ======================================================================


prepara_parpadeo:		; 48 bytes de rojo oscuro y 48 de rojo
	ld de,0c1b5h		;1c4c   ; los 48 bytes rojos del parpadeo
	ld c,030h		;1c4f
	ld a,060h		;1c51
	call rellena		;1c53
	ld a,080h		;1c56
	jp rellena		;1c58
pide_parpadeo:
	ld a,0ffh		;1c5b
	ld (0c1adh),a		;1c5d   ; pedido: parpadeo de la pared que mata
	ret			;1c60
parpadea:		; Seis caracteres de la pared que mata cambian de color en los dos tercios
	ld a,(0c038h)		;1c61   ; de que color esta la pared que mata
	and a			;1c64
	ld hl,0c1b5h		;1c65   ; los 48 bytes rojos del parpadeo
	jr z,L_1C6D		;1c68   ; oscuro
	ld hl,0c1e5h		;1c6a   ; claro
L_1C6D:
	ld de,02138h		;1c6d   ; direccion de la VRAM
	call copia_48		;1c70
	ld de,02938h		;1c73
	jp copia_48		;1c76
pide_colores:		; Elige los colores de la sala y los pide
	call color_pared		;1c79
	call elige_colores		;1c7c
	jp pide_tarea_colores		;1c7f
pide_tarea_colores:
	ld a,0ffh		;1c82
	ld (0c1aeh),a		;1c84   ; pedido: los colores de la sala
	ret			;1c87
pinta_colores:
	call colores_fondo		;1c88
	call colores_borde		;1c8b
	call colores_techo		;1c8e
	jp colores_suelo		;1c91
elige_colores:		; Cuatro juegos de colores, uno por nivel y vuelta; con la lampara apagada, casi todo negro
	ld a,(0c280h)		;1c94   ; el nivel, de 0 a 19
	and 003h		;1c97   ; cuatro juegos
	sla a		;1c99
	ld hl,DATA_t_paletas		;1c9b
	call lee_tabla		;1c9e   ; lee el que toca
	ld e,a			;1ca1
	inc hl			;1ca2
	ld d,(hl)			;1ca3
	ex de,hl			;1ca4
	ld (0c218h),hl		;1ca5   ; los colores del nivel
	ld a,(0c215h)		;1ca8   ; FF = la lampara esta apagada
	and a			;1cab
	jr z,L_1CC5		;1cac   ; encendida
	ld hl,DATA_col_oscuras		;1cae   ; a oscuras
	ld a,(0c039h)		;1cb1   ; la cuenta de la dinamita; 0 = no hay
	cp 002h		;1cb4
	jr c,L_1CC5		;1cb6   ; no hay explosion
	ld a,(0c03bh)		;1cb8   ; en que sala esta la dinamita
	ld c,a			;1cbb
	ld a,(0c281h)		;1cbc   ; la sala
	cp c			;1cbf
	jr nz,L_1CC5		;1cc0
	ld hl,DATA_col_explosion		;1cc2   ; la explosion alumbra la sala
L_1CC5:
	ld (0c216h),hl		;1cc5   ; los colores de la sala
	push hl			;1cc8
	pop ix		;1cc9
	ld a,(ix+008h)		;1ccb
	ld (0c21ah),a		;1cce   ; el color de la pared
	ld a,(0c29bh)		;1cd1   ; la pared que se rompe y como es la sala
	bit 1,a		;1cd4
	jr nz,L_1CDE		;1cd6
	ld a,(ix+008h)		;1cd8
	ld (0c21bh),a		;1cdb   ; si quema, lo pone el parpadeo
L_1CDE:
	ld a,(ix+008h)		;1cde
	ld (0c21ch),a		;1ce1   ; el color de la pared de abajo
	ret			;1ce4

; ----------------------------------------------------------------------
; DATOS t_paletas: Los cuatro juegos de colores: niveles 1, 2, 3, 4 y vuelta a
;   empezar
;   0x1ce5..0x1ced  (8 bytes)
DATA_t_paletas:
	defw 01ea2h,01ddah,02032h,01f6ah	; 1ce5  -> DATA_col_1 DATA_col_2 DATA_col_3 DATA_col_4

; ======================================================================
; CODIGO 0x1ced..0x1d02  (21 bytes)
; ======================================================================


colores_fondo:		; Paredes y fondo de los dos tercios
	ld hl,(0c216h)		;1ced   ; los colores de la sala
	ld a,(0c215h)		;1cf0   ; FF = la lampara esta apagada
	and a			;1cf3
	ld ix,DATA_g_fondo		;1cf4
	jp z,pinta_grupos		;1cf8   ; con luz
	ld ix,DATA_g_fondo_oscuras		;1cfb   ; a oscuras, casi todo igual
	jp pinta_grupos		;1cff

; ----------------------------------------------------------------------
; DATOS g_fondo_oscuras: A oscuras: 39 caracteres con el grupo 1
;   0x1d02..0x1d07  (5 bytes)
DATA_g_fondo_oscuras:
	defb 000h,020h,027h,001h,000h	; 1d02

; ----------------------------------------------------------------------
; DATOS g_fondo: Que grupo de colores lleva cada caracter de pared y fondo
;   0x1d07..0x1d36  (47 bytes)
DATA_g_fondo:
	defb 000h,020h	; 1d07
	defb 001h,001h	; 1d09
	defb 001h,004h	; 1d0b
	defb 001h,005h	; 1d0d
	defb 001h,009h	; 1d0f
	defb 001h,00ah	; 1d11
	defb 001h,00bh	; 1d13
	defb 001h,00fh	; 1d15
	defb 002h,010h	; 1d17
	defb 001h,011h	; 1d19
	defb 001h,012h	; 1d1b
	defb 001h,013h	; 1d1d
	defb 004h,014h	; 1d1f
	defb 003h,015h	; 1d21
	defb 003h,018h	; 1d23
	defb 001h,00ch	; 1d25
	defb 001h,00eh	; 1d27
	defb 001h,016h	; 1d29
	defb 002h,017h	; 1d2b
	defb 002h,00dh	; 1d2d
	defb 002h,017h	; 1d2f
	defb 004h,00eh	; 1d31
	defb 004h,016h	; 1d33
	defb 000h	; 1d35

; ======================================================================
; CODIGO 0x1d36..0x1d67  (49 bytes)
; ======================================================================


colores_borde:		; Los bordes, segun queme o no
	ld hl,(0c216h)		;1d36   ; los colores de la sala
	ld a,(0c29bh)		;1d39   ; la pared que se rompe y como es la sala
	bit 1,a		;1d3c
	jr nz,L_1D4A		;1d3e
	ld ix,DATA_g_borde		;1d40   ; quema
	call pinta_grupos		;1d44
	jp pinta_grupos		;1d47
L_1D4A:
	ld a,(0c038h)		;1d4a   ; de que color esta la pared que mata
	and a			;1d4d
	ld hl,DATA_col_quema_1		;1d4e
	jr z,L_1D56		;1d51
	ld hl,DATA_col_quema_2		;1d53   ; el otro rojo
L_1D56:
	ld ix,DATA_g_borde_quema		;1d56
	call pinta_grupos		;1d5a
	ld ix,01d76h		;1d5d
	call pinta_grupos		;1d61
	jp pinta_grupos		;1d64

; ----------------------------------------------------------------------
; DATOS g_borde: La pared que se rompe y los bordes, si no queman
;   0x1d67..0x1d71  (10 bytes)
DATA_g_borde:
	defb 0b0h,025h,008h,003h,000h	; 1d67
	defb 068h,021h,00ah,003h,000h	; 1d6c

; ----------------------------------------------------------------------
; DATOS g_borde_quema: Lo mismo si queman
;   0x1d71..0x1d80  (15 bytes)
DATA_g_borde_quema:
	defb 038h,021h,006h,000h,000h	; 1d71
	defb 0b0h,025h,008h,001h,000h	; 1d76
	defb 068h,021h,00ah,001h,000h	; 1d7b

; ======================================================================
; CODIGO 0x1d80..0x1d8a  (10 bytes)
; ======================================================================


colores_techo:		; La fila de arriba
	ld hl,(0c216h)		;1d80   ; los colores de la sala
	ld ix,DATA_g_techo		;1d83
	jp pinta_grupos		;1d87

; ----------------------------------------------------------------------
; DATOS g_techo: Los 16 caracteres de la fila de arriba
;   0x1d8a..0x1d8f  (5 bytes)
DATA_g_techo:
	defb 000h,027h,010h,000h,000h	; 1d8a

; ======================================================================
; CODIGO 0x1d8f..0x1dc6  (55 bytes)
; ======================================================================


colores_suelo:		; La fila de abajo: pared, agua o lava
	ld a,(0c281h)		;1d8f   ; la sala
	cp 00ah		;1d92   ; desde la sala 10
	jr nc,L_1DA7		;1d94
	ld c,a			;1d96
	ld a,(0c29ch)		;1d97   ; o en la del minero
	cp c			;1d9a
	jr z,L_1DA7		;1d9b
	ld hl,(0c216h)		;1d9d   ; los colores de la sala
	ld ix,DATA_g_suelo		;1da0
	jp pinta_grupos		;1da4
L_1DA7:
	ld hl,(0c218h)		;1da7   ; los colores del nivel, que el agua se ve a oscuras
	ld ix,01dcbh		;1daa
	ld a,(0c215h)		;1dae   ; FF = la lampara esta apagada
	and a			;1db1
	jr z,L_1DC3		;1db2
	ld ix,01dd5h		;1db4   ; lampara apagada
	ld a,(0c039h)		;1db8   ; la cuenta de la dinamita; 0 = no hay
	cp 002h		;1dbb
	jr c,L_1DC3		;1dbd
	ld ix,01dd0h		;1dbf   ; y dinamita estallando
L_1DC3:
	jp pinta_grupos		;1dc3

; ----------------------------------------------------------------------
; DATOS g_suelo: Los de la fila de abajo: pared, agua, agua con la explosion y
;   agua a oscuras
;   0x1dc6..0x1dda  (20 bytes)
DATA_g_suelo:
	defb 080h,037h,010h,002h,000h	; 1dc6
	defb 080h,037h,010h,006h,000h	; 1dcb
	defb 080h,037h,010h,007h,000h	; 1dd0
	defb 080h,037h,010h,008h,000h	; 1dd5

; ----------------------------------------------------------------------
; DATOS col_2: Colores de los niveles 2, 6, 10, 14 y 18: 25 grupos de ocho
;   0x1dda..0x1ea2  (200 bytes)
DATA_col_2:
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,030h,020h	; 1dda  ......0 
	defb 0c1h,0c1h,0c1h,0cfh,0cfh,0cfh,0cfh,0cfh	; 1de2  ........
	defb 0c0h,0c0h,020h,030h,0f0h,0f0h,0f0h,0f0h	; 1dea  .. 0....
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 1df2  ........
	defb 0c1h,0c1h,0c1h,0c1h,0c3h,0c3h,0c9h,0c3h	; 1dfa  ........
	defb 0c3h,0c3h,0c3h,0c3h,0c3h,0c1h,0c1h,0c1h	; 1e02  ........
	defb 0c4h,0c4h,024h,034h,0f4h,0f4h,0f4h,0f4h	; 1e0a  ..$4....
	defb 0e4h,0e4h,0e4h,0e4h,0f4h,0f4h,0f4h,0f4h	; 1e12  ........
	defb 014h,014h,0e4h,0e4h,0f4h,0f4h,0f4h,0f4h	; 1e1a  ........
	defb 0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h,0c1h	; 1e22  ........
	defb 0c1h,0c9h,0c1h,0c9h,0c9h,0c9h,0c1h,0c9h	; 1e2a  ........
	defb 0c3h,0c1h,0c9h,0c1h,0c3h,0c3h,0c3h,0c1h	; 1e32  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 1e3a  ........
	defb 0c0h,0c0h,0c3h,0c0h,0c0h,0c0h,0c9h,0c0h	; 1e42  ........
	defb 0a0h,0a0h,0a0h,090h,090h,090h,0c0h,0c0h	; 1e4a  ........
	defb 0a9h,0a9h,0a9h,0a9h,0a9h,0a9h,0a9h,0c9h	; 1e52  ........
	defb 0a9h,0a9h,0a9h,0c9h,0c9h,0c9h,0c0h,0c0h	; 1e5a  ........
	defb 0c9h,0c9h,0c9h,0c9h,0a9h,0a9h,0a9h,0a0h	; 1e62  ........
	defb 0c9h,0c9h,0c9h,0c9h,0c9h,0c9h,0a9h,0a9h	; 1e6a  ........
	defb 0c9h,0a9h,0a9h,0a9h,0a9h,0a9h,0a9h,0a9h	; 1e72  ........
	defb 0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h	; 1e7a  ........
	defb 0a4h,0a4h,0a0h,0a0h,0a0h,0a0h,030h,030h	; 1e82  ......00
	defb 0c0h,0c0h,090h,090h,090h,0e0h,0c0h,080h	; 1e8a  ........
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h,0c0h	; 1e92  ........
	defb 0d0h,0d0h,0d0h,0a0h,0a0h,0a4h,0a4h,0a4h	; 1e9a  ........

; ----------------------------------------------------------------------
; DATOS col_1: Colores de los niveles 1, 5, 9, 13 y 17
;   0x1ea2..0x1f6a  (200 bytes)
DATA_col_1:
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0b0h,0b0h	; 1ea2  ........
	defb 0a1h,0a1h,0a1h,0afh,0afh,0afh,0afh,0afh	; 1eaa  ........
	defb 0a0h,0a0h,0b0h,0b0h,0f0h,0f0h,0f0h,0f0h	; 1eb2  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 1eba  ........
	defb 0a1h,0a1h,0a1h,0a1h,0a3h,0a3h,0a9h,0a3h	; 1ec2  ........
	defb 0a3h,0a3h,0a3h,0a3h,0a3h,0a1h,0a1h,0a1h	; 1eca  ........
	defb 0a4h,0a4h,0b4h,0b4h,0f4h,0f4h,0f4h,0f4h	; 1ed2  ........
	defb 0e4h,0e4h,0e4h,0e4h,0f4h,0f4h,0f4h,0f4h	; 1eda  ........
	defb 014h,014h,0e4h,0e4h,0f4h,0f4h,0f4h,0f4h	; 1ee2  ........
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h,0a1h	; 1eea  ........
	defb 0a1h,0a9h,0a1h,0a9h,0a9h,0a9h,0a1h,0a9h	; 1ef2  ........
	defb 0a3h,0a1h,0a9h,0a1h,0a3h,0a3h,0a3h,0a1h	; 1efa  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 1f02  ........
	defb 0a0h,0a0h,0a3h,0a0h,0a0h,0a0h,0a9h,0a0h	; 1f0a  ........
	defb 0c0h,0c0h,0c0h,030h,030h,030h,0a0h,0a0h	; 1f12  ...000..
	defb 0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0a3h	; 1f1a  ........
	defb 0c3h,0c3h,0c3h,0a3h,0a3h,0a3h,0a0h,0a0h	; 1f22  ........
	defb 0a3h,0a3h,0a3h,0a3h,0a3h,0c3h,0c3h,0c0h	; 1f2a  ........
	defb 0a3h,0a3h,0a3h,0a3h,0a3h,0a3h,0c3h,0c3h	; 1f32  ........
	defb 0a3h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h,0c3h	; 1f3a  ........
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; 1f42          
	defb 0c4h,0c4h,0c0h,0c0h,0c0h,0c0h,030h,030h	; 1f4a  ......00
	defb 0a0h,0a0h,030h,030h,030h,0e0h,0a0h,080h	; 1f52  ..000...
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; 1f5a  ........
	defb 030h,030h,0c0h,0c0h,0c0h,0c0h,0c4h,0c4h	; 1f62  00......

; ----------------------------------------------------------------------
; DATOS col_4: Colores de los niveles 4, 8, 12, 16 y 20
;   0x1f6a..0x2032  (200 bytes)
DATA_col_4:
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,0e0h	; 1f6a  ........
	defb 0e1h,0e1h,0e1h,0efh,0efh,0efh,0efh,0efh	; 1f72  ........
	defb 0e0h,0e0h,0e0h,0e0h,0f0h,0f0h,0f0h,0f0h	; 1f7a  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 1f82  ........
	defb 0e1h,0e1h,0e1h,0e1h,0e3h,0e3h,0e9h,0e3h	; 1f8a  ........
	defb 0e3h,0e3h,0e3h,0e3h,0e3h,0e1h,0e1h,0e1h	; 1f92  ........
	defb 0e4h,0e4h,0e4h,0e4h,0f4h,0f4h,0f4h,0f4h	; 1f9a  ........
	defb 0e4h,0e4h,0e4h,0e4h,0f4h,0f4h,0f4h,0f4h	; 1fa2  ........
	defb 014h,014h,0e4h,0e4h,0f4h,0f4h,0f4h,0f4h	; 1faa  ........
	defb 0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h,0e1h	; 1fb2  ........
	defb 0e1h,0e9h,0e1h,0e9h,0e9h,0e9h,0e1h,0e9h	; 1fba  ........
	defb 0e3h,0e1h,0e9h,0e1h,0e3h,0e3h,0e3h,0e1h	; 1fc2  ........
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 1fca  ........
	defb 0e0h,0e0h,0e3h,0e0h,0e0h,0e0h,0e9h,0e0h	; 1fd2  ........
	defb 020h,020h,020h,090h,090h,090h,0e0h,0e0h	; 1fda     .....
	defb 029h,029h,029h,029h,029h,029h,029h,0e9h	; 1fe2  ))))))).
	defb 029h,029h,029h,0e9h,0e9h,0e9h,0e0h,0e0h	; 1fea  ))).....
	defb 0e9h,0e9h,0e9h,0e9h,029h,029h,029h,020h	; 1ff2  ....))) 
	defb 0e9h,0e9h,0e9h,0e9h,0e9h,0e9h,029h,029h	; 1ffa  ......))
	defb 0e9h,029h,029h,029h,029h,029h,029h,029h	; 2002  .)))))))
	defb 020h,020h,020h,020h,020h,020h,020h,020h	; 200a          
	defb 024h,024h,020h,020h,020h,020h,030h,030h	; 2012  $$    00
	defb 0e0h,0e0h,090h,090h,090h,0e0h,0e0h,080h	; 201a  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 2022  ........
	defb 030h,030h,020h,020h,020h,024h,024h,024h	; 202a  00   $$$

; ----------------------------------------------------------------------
; DATOS col_3: Colores de los niveles 3, 7, 11, 15 y 19
;   0x2032..0x20fa  (200 bytes)
DATA_col_3:
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,050h,040h	; 2032  ......P@
	defb 041h,041h,041h,04fh,04fh,04fh,04fh,04fh	; 203a  AAAOOOOO
	defb 040h,040h,040h,050h,0f0h,0f0h,0f0h,0f0h	; 2042  @@@P....
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 204a  ........
	defb 041h,041h,041h,041h,043h,043h,049h,043h	; 2052  AAAACCIC
	defb 043h,043h,043h,043h,043h,041h,041h,041h	; 205a  CCCCCAAA
	defb 04dh,04dh,04dh,05dh,0fdh,0fdh,0fdh,0fdh	; 2062  MMM]....
	defb 0edh,0edh,0edh,0edh,0fdh,0fdh,0fdh,0fdh	; 206a  ........
	defb 01dh,01dh,0edh,0edh,0fdh,0fdh,0fdh,0fdh	; 2072  ........
	defb 041h,041h,041h,041h,041h,041h,041h,041h	; 207a  AAAAAAAA
	defb 041h,049h,041h,049h,049h,049h,041h,049h	; 2082  AIAIIIAI
	defb 043h,041h,049h,041h,043h,043h,043h,041h	; 208a  CAIACCCA
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 2092  ........
	defb 040h,040h,043h,040h,040h,040h,049h,040h	; 209a  @@C@@@I@
	defb 0e0h,0e0h,0e0h,0f0h,0f0h,0f0h,040h,040h	; 20a2  ......@@
	defb 0efh,0efh,0efh,0efh,0efh,0efh,0efh,04fh	; 20aa  .......O
	defb 0efh,0efh,0efh,04fh,04fh,04fh,040h,040h	; 20b2  ...OOO@@
	defb 04fh,04fh,04fh,04fh,0efh,0efh,0efh,0e0h	; 20ba  OOOO....
	defb 04fh,04fh,04fh,04fh,04fh,04fh,0efh,0efh	; 20c2  OOOOOO..
	defb 04fh,0efh,0efh,0efh,0efh,0efh,0efh,0efh	; 20ca  O.......
	defb 0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h,0d0h	; 20d2  ........
	defb 0edh,0edh,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 20da  ........
	defb 040h,040h,0f0h,0f0h,0f0h,0e0h,040h,080h	; 20e2  @@....@.
	defb 040h,040h,040h,040h,040h,040h,040h,040h	; 20ea  @@@@@@@@
	defb 0d0h,0d0h,0d0h,0e0h,0e0h,0e0h,0edh,0edh	; 20f2  ........

; ----------------------------------------------------------------------
; DATOS col_explosion: La sala a oscuras, alumbrada por la dinamita
;   0x20fa..0x211a  (32 bytes)
DATA_col_explosion:
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,0e0h	; 20fa  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 2102  ........
	defb 0e0h,0e0h,0e0h,0e0h,0f0h,0f0h,0f0h,0f0h	; 210a  ........
	defb 0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h	; 2112  ........

; ----------------------------------------------------------------------
; DATOS col_oscuras: La sala con la lampara apagada
;   0x211a..0x213a  (32 bytes)
DATA_col_oscuras:
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0e0h,0e0h	; 211a  ........
	defb 010h,010h,010h,010h,010h,010h,010h,010h	; 2122  ........
	defb 010h,010h,0e0h,0e0h,0f0h,0f0h,0f0h,0f0h	; 212a  ........
	defb 010h,010h,010h,010h,010h,010h,010h,010h	; 2132  ........

; ----------------------------------------------------------------------
; DATOS col_quema_1: La pared que mata, rojo oscuro
;   0x213a..0x214a  (16 bytes)
DATA_col_quema_1:
	defb 060h,060h,060h,060h,060h,060h,060h,060h	; 213a  ````````
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 2142  ........

; ----------------------------------------------------------------------
; DATOS col_quema_2: La pared que mata, rojo
;   0x214a..0x215a  (16 bytes)
DATA_col_quema_2:
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 214a  ........
	defb 080h,080h,080h,080h,080h,080h,080h,080h	; 2152  ........

; ======================================================================
; CODIGO 0x215a..0x219c  (66 bytes)
; ======================================================================


pinta_grupos:		; Lee una direccion de color y parejas (cuantos caracteres, que grupo de ocho bytes) hasta un cero, en los dos tercios
	ld e,(ix+000h)		;215a   ; el siguiente byte de la lista
	inc ix		;215d
	ld d,(ix+000h)		;215f   ; el siguiente byte de la lista
	inc ix		;2162
L_2164:
	ld a,(ix+000h)		;2164   ; el siguiente byte de la lista
	inc ix		;2167
	and a			;2169
	ret z			;216a   ; fin de la lista
	ld b,a			;216b   ; cuantos
	ld a,(ix+000h)		;216c   ; el siguiente byte de la lista
	inc ix		;216f
	push hl			;2171
	sla a		;2172
	sla a		;2174   ; ocho bytes por grupo
	sla a		;2176
	call lee_tabla		;2178   ; lee el que toca
	push bc			;217b
	push de			;217c
L_217D:
	push hl			;217d   ; uno
	call copia_8		;217e   ; ocho bytes
	pop hl			;2181
	djnz L_217D		;2182
	ld (0c21dh),de		;2184   ; por donde va
	pop de			;2188
	pop bc			;2189
	ld a,d			;218a
	add a,008h		;218b   ; el segundo tercio, 0x800 mas alla
	ld d,a			;218d
L_218E:
	push hl			;218e   ; otra vez
	call copia_8		;218f   ; ocho bytes, en el segundo tercio
	pop hl			;2192
	djnz L_218E		;2193
	ld de,(0c21dh)		;2195   ; donde sigue la tabla de colores
	pop hl			;2199
	jr L_2164		;219a   ; la pareja siguiente

; ----------------------------------------------------------------------
; DATOS r_letras_rojas: Comprimido: 120 bytes de color B1
;   0x219c..0x219f  (3 bytes)
DATA_r_letras_rojas:
	defb 078h,0b1h,000h	; 219c

; ----------------------------------------------------------------------
; DATOS r_letras_blancas: Comprimido: 120 bytes de color F1
;   0x219f..0x21a2  (3 bytes)
DATA_r_letras_blancas:
	defb 078h,0f1h,000h	; 219f

; ======================================================================
; CODIGO 0x21a2..0x21b0  (14 bytes)
; ======================================================================


rotulo_rojo:		; El pie, en rojo para la demostracion
	ld hl,DATA_r_letras_rojas		;21a2
	jr L_21AA		;21a5
rotulo_blanco:		; El pie, en blanco para la partida
	ld hl,DATA_r_letras_blancas		;21a7
L_21AA:
	ld de,03010h		;21aa   ; los colores de las letras
	jp descomprime_a_vram		;21ad   ; a la VRAM

; ----------------------------------------------------------------------
; DATOS r_game_over: Comprimido: el rotulo "GAME OVER", 18 caracteres
;   0x21b0..0x2243  (147 bytes)
DATA_r_game_over:
	defb 0c8h,0ffh,080h,080h,080h,080h,080h,080h,080h,0ffh,000h,000h,000h,078h,0cch,0c0h	; 21b0  .............x..
	defb 0c0h,0ffh,000h,000h,000h,063h,0f3h,0f3h,09bh,0ffh,000h,000h,000h,01bh,0bbh,0fbh	; 21c0  .....c..........
	defb 05bh,0ffh,000h,000h,000h,0e1h,003h,003h,003h,0ffh,000h,000h,000h,0e6h,036h,036h	; 21d0  [.............66
	defb 036h,0ffh,000h,000h,000h,06fh,06ch,06ch,06ch,0ffh,000h,000h,000h,0beh,033h,033h	; 21e0  6....olll.....33
	defb 033h,0ffh,001h,001h,001h,001h,001h,001h,001h,0c8h,080h,080h,080h,080h,080h,080h	; 21f0  3...............
	defb 080h,0ffh,0ddh,0cdh,0cdh,079h,000h,000h,000h,0ffh,0fbh,09bh,09bh,09bh,000h,000h	; 2200  .....y..........
	defb 000h,0ffh,01bh,01bh,01bh,01bh,000h,000h,000h,0ffh,0c3h,003h,003h,0e1h,000h,000h	; 2210  ................
	defb 000h,0ffh,036h,033h,033h,0e1h,000h,000h,000h,0ffh,06fh,0cch,0cch,08fh,000h,000h	; 2220  ..633.....o.....
	defb 000h,0ffh,03eh,033h,033h,033h,000h,000h,000h,0ffh,001h,001h,001h,001h,001h,001h	; 2230  ..>333..........
	defb 001h,0ffh,000h	; 2240

; ----------------------------------------------------------------------
; DATOS r_color_game_over: Comprimido: su color
;   0x2243..0x2248  (5 bytes)
DATA_r_color_game_over:
	defb 048h,0f1h,048h,0f1h,000h	; 2243

; ----------------------------------------------------------------------
; DATOS r_game_over_1: Comprimido: la fila de arriba del rotulo
;   0x2248..0x2253  (11 bytes)
DATA_r_game_over_1:
	defb 089h,0beh,0bfh,0c0h,0c1h,0c2h,0c3h,0c4h,0c5h,0c6h,000h	; 2248  ...........

; ----------------------------------------------------------------------
; DATOS r_game_over_2: Comprimido: la de abajo
;   0x2253..0x225e  (11 bytes)
DATA_r_game_over_2:
	defb 089h,0c7h,0c8h,0c9h,0cah,0cbh,0cch,0cdh,0ceh,0cfh,000h	; 2253  ...........

; ======================================================================
; CODIGO 0x225e..0x22bc  (94 bytes)
; ======================================================================


pinta_activision:		; "ACTIVISION" en la ultima fila
	ld hl,DATA_r_activision		;225e
	ld de,01ae0h		;2261   ; direccion de la VRAM
	jp descomprime_a_vram		;2264   ; a la VRAM
pinta_game_over:		; Las dos filas del rotulo final
	ld hl,DATA_r_game_over_1		;2267
	ld de,0190ch		;226a   ; direccion de la VRAM
	call descomprime_a_vram		;226d   ; a la VRAM
	ld hl,DATA_r_game_over_2		;2270
	ld de,0192ch		;2273   ; direccion de la VRAM
	jp descomprime_a_vram		;2276   ; a la VRAM
pinta_minero:		; Cuatro caracteres, al lado que diga la columna de la pared
	ld a,(0c29bh)		;2279   ; la pared que se rompe y como es la sala
	srl a		;227c
	srl a		;227e
	cp 014h		;2280   ; columna menor que 20: a la izquierda
	jr c,L_228A		;2282
	ld c,0d0h		;2284   ; mirando a la izquierda
	ld a,018h		;2286
	jr L_228E		;2288
L_228A:
	ld c,0d8h		;228a   ; mirando a la derecha
	ld a,006h		;228c
L_228E:
	ld hl,01920h		;228e
	call lee_tabla		;2291   ; lee el que toca
	ld a,(0c172h)		;2294   ; FF = la partida esta parada
	and a			;2297   ; en juego
	jr z,L_229E		;2298
	ld a,004h		;229a   ; salvado: con los brazos en alto
	add a,c			;229c
	ld c,a			;229d
L_229E:
	ex de,hl			;229e
	call pinta_dos_caracteres		;229f
	ld hl,0001eh		;22a2
	add hl,de			;22a5   ; la fila de abajo
	ex de,hl			;22a6
	call pinta_dos_caracteres		;22a7
	ret			;22aa
pinta_dos_caracteres:		; C y C + 2
	ld hl,0c050h		;22ab   ; la memoria intermedia
	ld (hl),c			;22ae
	inc hl			;22af
	inc c			;22b0
	inc c			;22b1
	ld (hl),c			;22b2
	dec c			;22b3
	push bc			;22b4
	ld c,002h		;22b5
	call a_vram		;22b7   ; a la VRAM
	pop bc			;22ba
	ret			;22bb

; ----------------------------------------------------------------------
; DATOS r_minero: Comprimido: el minero, sentado y con los brazos en alto
;   0x22bc..0x22fc  (64 bytes)
DATA_r_minero:
	defb 003h,000h,085h,00ch,007h,00fh,007h,007h,088h,003h,001h,00dh,01bh,03ch,033h,071h	; 22bc  .............<3q
	defb 00eh,005h,000h,003h,080h,088h,080h,040h,060h,060h,060h,0e8h,0c3h,03bh,003h,000h	; 22cc  .......@```..;..
	defb 085h,003h,001h,003h,001h,019h,088h,008h,005h,009h,01dh,03fh,032h,071h,00eh,004h	; 22dc  ...........?2q..
	defb 000h,084h,0c0h,0e0h,0e0h,0e0h,088h,0e0h,0a0h,0a0h,0a0h,020h,0e8h,0c3h,03bh,000h	; 22ec  ........... ..;.

; ----------------------------------------------------------------------
; DATOS r_color_minero: Comprimido: sus colores
;   0x22fc..0x2309  (13 bytes)
DATA_r_color_minero:
	defb 004h,0a0h,002h,070h,003h,0a0h,003h,030h,003h,0e0h,001h,040h,000h	; 22fc  ...p...0...@.

; ----------------------------------------------------------------------
; DATOS m_1: Mensaje: "H.E.R.O.(TM)"
;   0x2309..0x2329  (32 bytes)
DATA_m_1:
	defb 03eh,03eh,03eh,03eh,03eh,03eh,03eh,03eh,03eh,03eh,03eh,03eh,02bh,03fh,028h,03fh	; 2309  >>>>>>>>>>>>+?(?
	defb 035h,03fh,032h,03fh,040h,041h,03eh,03eh,03eh,03eh,03eh,03eh,03eh,03eh,03eh,03eh	; 2319  5?2?@A>>>>>>>>>>

; ----------------------------------------------------------------------
; DATOS m_2: Mensaje: "DESIGNED BY JOHN VAN RYZIN"
;   0x2329..0x2349  (32 bytes)
DATA_m_2:
	defb 03eh,03eh,03eh,027h,028h,036h,02ch,02ah,031h,028h,027h,03eh,025h,03ch,03eh,02dh	; 2329  >>>'(6,*1('>%<>-
	defb 032h,02bh,031h,03eh,039h,024h,031h,03eh,035h,03ch,03dh,02ch,031h,03eh,03eh,03eh	; 2339  2+1>9$1>5<=,1>>>

; ----------------------------------------------------------------------
; DATOS m_3: Mensaje: "ADAPTED BY THE SOFTWORKS"
;   0x2349..0x2369  (32 bytes)
DATA_m_3:
	defb 03eh,03eh,03eh,03eh,024h,027h,024h,033h,037h,028h,027h,03eh,025h,03ch,03eh,037h	; 2349  >>>>$'$37('>%<>7
	defb 02bh,028h,03eh,036h,032h,029h,037h,03ah,032h,035h,02eh,036h,03eh,03eh,03eh,03eh	; 2359  +(>62)7:25.6>>>>

; ----------------------------------------------------------------------
; DATOS m_4: Mensaje: "COPYRIGHT 1984 ACTIVISION"
;   0x2369..0x2389  (32 bytes)
DATA_m_4:
	defb 03eh,03eh,03eh,03eh,026h,032h,033h,03ch,035h,02ch,02ah,02bh,037h,03eh,042h,043h	; 2369  >>>>&23<5,*+7>BC
	defb 044h,045h,03eh,01dh,01dh,01dh,01dh,01eh,01fh,020h,021h,022h,03eh,03eh,03eh,03eh	; 2379  DE>...... !">>>>

; ----------------------------------------------------------------------
; DATOS r_linea_vacia: Comprimido: 32 huecos
;   0x2389..0x238c  (3 bytes)
DATA_r_linea_vacia:
	defb 020h,03eh,000h	; 2389

; ----------------------------------------------------------------------
; DATOS t_mensajes: Los cuatro mensajes
;   0x238c..0x2394  (8 bytes)
DATA_t_mensajes:
	defw 02309h,02329h,02349h,02369h	; 238c  -> DATA_m_1 DATA_m_2 DATA_m_3 DATA_m_4

; ======================================================================
; CODIGO 0x2394..0x2b7a  (2022 bytes)
; ======================================================================


mensajes:		; Los cuatro mensajes de la demostracion, letra a letra
	ld a,(0c001h)		;2394   ; 0 = partida; FF = demostracion
	and a			;2397
	ret z			;2398   ; en la partida no hay mensajes
	ld a,(0c036h)		;2399   ; la espera antes de atender los mandos
	and a			;239c
	ret nz			;239d   ; la pantalla de FIN no los lleva
	ld hl,0c006h		;239e   ; por donde va el mensaje
	inc (hl)			;23a1
	ld a,(hl)			;23a2   ; el paso
	cp 0ffh		;23a3
	jr c,L_23B4		;23a5   ; hasta 255
	ld (hl),000h		;23a7   ; y vuelta
	ld hl,0c005h		;23a9   ; que mensaje toca
	inc (hl)			;23ac
	ld a,(hl)			;23ad   ; cuatro mensajes
	cp 004h		;23ae
	jr c,L_23B4		;23b0
	ld (hl),000h		;23b2   ; el primero otra vez
L_23B4:
	ld a,(0c006h)		;23b4   ; por donde va el mensaje
	cp 001h		;23b7   ; al empezar
	jp z,borra_mensaje		;23b9   ; borra la linea
	sub 00ah		;23bc   ; diez cuadros de espera
	ret c			;23be
	srl a		;23bf   ; una letra cada dos cuadros
	ret c			;23c1
	cp 020h		;23c2   ; 32 letras
	ret nc			;23c4   ; ya estan todas
	ld c,a			;23c5
	ld hl,DATA_t_mensajes		;23c6   ; los cuatro textos
	ld a,(0c005h)		;23c9   ; que mensaje toca
	sla a		;23cc   ; el mensaje
	call lee_tabla		;23ce   ; lee el que toca
	ld e,a			;23d1
	inc hl			;23d2
	ld d,(hl)			;23d3
	ex de,hl			;23d4
	ld a,c			;23d5
	call lee_tabla		;23d6   ; la letra
	ld (0c050h),a		;23d9   ; la memoria intermedia
	ld hl,01ae0h		;23dc   ; la ultima fila de la pantalla
	ld a,c			;23df   ; su sitio en la fila 23
	call lee_tabla		;23e0   ; lee el que toca
	ex de,hl			;23e3
	ld c,001h		;23e4
	jp a_vram		;23e6   ; a la VRAM
borra_mensaje:		; La linea en blanco
	ld hl,DATA_r_linea_vacia		;23e9
	ld de,01ae0h		;23ec   ; direccion de la VRAM
	call descomprime_a_vram		;23ef   ; a la VRAM
	jp rotulo_rojo		;23f2
sube_sprites:		; 57 bytes: 14 sprites y el fin de lista
	ld a,0d0h		;23f5
	ld (0c257h),a		;23f7   ; el fin de la lista de sprites
	ld hl,0c21fh		;23fa   ; los sprites: Y, X, dibujo y color
	ld de,01c00h		;23fd
	ld bc,00039h		;2400
	jp copia_vram		;2403

; ----------------------------------------------------------------------
; ===== EL HEROE =====
; ----------------------------------------------------------------------
hunde_heroe:		; Le borra filas de abajo arriba conforme se hunde
	ld a,(0c18ch)		;2406   ; la altura del heroe
	sub 089h		;2409   ; por debajo de 0x89
	neg		;240b
	jp m,L_241B		;240d
	cp 010h		;2410
	ret nc			;2412   ; ya no queda nada
	ld hl,03840h		;2413
	call lee_tabla		;2416   ; el dibujo del cuerpo
	jr L_2424		;2419
L_241B:
	add a,010h		;241b   ; las piernas
	ret m			;241d
	ld hl,03800h		;241e
	call lee_tabla		;2421   ; lee el que toca
L_2424:
	ld de,00000h		;2424   ; las dos mitades de una fila
	push hl			;2427
	call pon_dos_bytes		;2428
	pop hl			;242b
	ld bc,00020h		;242c   ; el otro color
	add hl,bc			;242f
	ld de,00000h		;2430
	jp pon_dos_bytes		;2433
hacia_donde_mira:		; 0 derecha, 7 izquierda; en la balsa, hacia donde vaya ella
	ld a,(0c258h)		;2436   ; FF = va en la balsa
	and a			;2439
	ld a,(0c04ah)		;243a   ; hacia donde mira: 0 derecha, 7 izquierda
	ret z			;243d
	ld a,(0c187h)		;243e   ; la velocidad de la balsa
	and a			;2441
	ld a,000h		;2442   ; a la derecha
	ret p			;2444
	ld a,007h		;2445   ; a la izquierda
	ret			;2447
baja_de_la_balsa:
	ld a,(0c193h)		;2448   ; la velocidad horizontal del heroe
	and a			;244b
	jr nz,L_2454		;244c
	call hacia_donde_mira		;244e   ; hacia donde mira
	ld (0c04ah),a		;2451   ; hacia donde mira: 0 derecha, 7 izquierda
L_2454:
	xor a			;2454   ; ya no va en ella
	ld (0c258h),a		;2455   ; FF = va en la balsa
	push ix		;2458
	ld ix,0c186h		;245a   ; la balsa se queda parada
	call para_movil		;245e   ; quieto
	pop ix		;2461
	ret			;2463
sube_a_la_balsa:		; Solo si esta bajando
	ld a,(0c258h)		;2464   ; FF = va en la balsa
	and a			;2467
	ret nz			;2468
	ld a,(0c18dh)		;2469   ; la velocidad vertical del heroe
	and a			;246c   ; sube: no
	ret m			;246d
	ld a,0ffh		;246e
	ld (0c258h),a		;2470   ; FF = va en la balsa
	ld a,076h		;2473   ; la altura de la balsa
	ld (0c18ch),a		;2475   ; la altura del heroe
	ld ix,0c186h		;2478   ; la balsa
	jp arranca_movil		;247c   ; la balsa echa a andar
helice_quieta:
	xor a			;247f
	ld (0c259h),a		;2480   ; el paso de la helice
	ret			;2483
mueve_helice:		; Gira en el aire y al andar
	ld a,(0c172h)		;2484   ; FF = la partida esta parada
	and a			;2487   ; en juego
	jr z,L_2498		;2488
	ld a,(0c173h)		;248a   ; FF = todo listo, a falta de una tecla
	and a			;248d
	jr nz,L_249F		;248e   ; esperando la primera tecla
	ld a,(0c16ah)		;2490   ; FF = el heroe esta entrando
	and a			;2493   ; parada
	jr z,helice_quieta		;2494
	jr L_249F		;2496
L_2498:
	ld a,(0c26bh)		;2498   ; FF = el heroe va por el aire
	and a			;249b   ; el ruido de la helice
	call nz,suena_helice		;249c
L_249F:
	ld a,(0c26bh)		;249f   ; FF = el heroe va por el aire
	and a			;24a2
	jr nz,L_24C1		;24a3
	call calla_helice		;24a5   ; en el suelo no suena
	ld a,(0c193h)		;24a8   ; la velocidad horizontal del heroe
	and a			;24ab
	jr z,L_24CC		;24ac   ; quieta si no anda
	ld a,(0c258h)		;24ae   ; FF = va en la balsa
	and a			;24b1   ; en la balsa, parada
	ld a,000h		;24b2
	jr nz,L_24CC		;24b4   ; a cero
	ld a,(0c03dh)		;24b6   ; el contador de cuadros
	and 007h		;24b9   ; al andar, un paso cada ocho cuadros
	cp 001h		;24bb
	jr nz,L_24CF		;24bd
	jr L_24C8		;24bf
L_24C1:
	ld a,(0c03dh)		;24c1   ; en el aire, uno cada dos
	and 001h		;24c4
	jr nz,L_24CF		;24c6
L_24C8:
	ld a,(0c259h)		;24c8   ; el paso de la helice
	inc a			;24cb   ; un paso
L_24CC:
	ld (0c259h),a		;24cc   ; el paso de la helice
L_24CF:
	ld a,(0c25dh)		;24cf   ; la cuenta de la muerte
	ld hl,0c16ah		;24d2   ; FF = el heroe esta entrando
	or (hl)			;24d5
	ret nz			;24d6   ; entrando o muriendo no se toca
	call dibujo_helice		;24d7   ; los dos bytes
	ld hl,03808h		;24da   ; la fila 8 del dibujo 1
	push de			;24dd
	push hl			;24de
	call pon_dos_bytes		;24df   ; una fila de los dos primeros
	pop hl			;24e2
	pop de			;24e3
	ld bc,00020h		;24e4   ; y del dibujo 2
	add hl,bc			;24e7
	jp pon_dos_bytes		;24e8   ; y otra del segundo color
dibujo_helice:		; DE = las aspas, cuatro pasos por lado
	ld hl,DATA_g_aspas		;24eb   ; las ocho posturas
	call hacia_donde_mira		;24ee   ; hacia donde mira
	and a			;24f1
	jr z,L_24F8		;24f2
	ld de,00008h		;24f4   ; mirando a la izquierda, los otros cuatro
	add hl,de			;24f7
L_24F8:
	ld a,(0c259h)		;24f8   ; el paso de la helice
	and 003h		;24fb   ; cuatro pasos
	sla a		;24fd   ; dos bytes
	call lee_tabla		;24ff   ; lee el que toca
	ld e,(hl)			;2502   ; E, la mitad derecha
	inc hl			;2503
	ld d,(hl)			;2504   ; y D, la izquierda
	ret			;2505
mueve_piernas:		; Cinco dibujos, uno cada cuatro cuadros
	ld hl,0c26bh		;2506   ; FF = el heroe va por el aire
	ld c,(hl)			;2509
	ld a,(0c25bh)		;250a   ; FF = no hay suelo bajo los pies
	ld (hl),a			;250d
	ld a,(0c172h)		;250e   ; FF = la partida esta parada
	and a			;2511
	jr nz,L_253A		;2512   ; parado
	ld a,(0c25bh)		;2514   ; FF = no hay suelo bajo los pies
	cp c			;2517   ; acaba de despegar o de tocar suelo
	call nz,dibuja_postura		;2518
	ld a,(0c193h)		;251b   ; la velocidad horizontal del heroe
	and a			;251e
	jr z,L_253A		;251f
	ld a,(0c258h)		;2521   ; FF = va en la balsa
	ld hl,0c26bh		;2524   ; FF = el heroe va por el aire
	or (hl)			;2527
	jr nz,L_253A		;2528   ; en el aire o en la balsa no anda
	ld a,(0c25ah)		;252a   ; el paso de las piernas
	and 003h		;252d   ; cada cuatro cuadros
	call z,dibuja_piernas		;252f
	ld a,(0c25ah)		;2532   ; el paso de las piernas
	inc a			;2535
	cp 014h		;2536   ; cinco por cuatro
	jr c,L_253B		;2538
L_253A:
	xor a			;253a
L_253B:
	ld (0c25ah),a		;253b   ; el paso de las piernas
	ret			;253e
dibuja_piernas:
	call hacia_donde_mira		;253f   ; hacia donde mira
	ld b,a			;2542
	ld a,(0c25ah)		;2543   ; el paso de las piernas
	srl a		;2546
	srl a		;2548
	ld hl,DATA_d_anda_izq		;254a   ; a la izquierda
	inc b			;254d
	djnz L_2553		;254e
	ld hl,DATA_d_anda_der		;2550   ; mirando a la derecha
L_2553:
	jp pon_dibujo		;2553   ; a los sprites
apunta_hecho:		; Marca en 0xC282 lo hecho en la sala: B = 5 y 4 la pared, 3 y 2 los bichos, 1 la lampara
	push af			;2556
	ld a,b			;2557   ; la lampara
	cp 001h		;2558
	jr nz,L_2563		;255a
	ld a,(0c281h)		;255c   ; la sala
	cp 00bh		;255f   ; desde la 11 ese puesto es de la balsa o del tentaculo: no se apunta
	jr nc,L_2579		;2561
L_2563:
	push bc			;2563
	push hl			;2564
	ld a,020h		;2565   ; el bit
L_2567:
	srl a		;2567
	djnz L_2567		;2569
	ld c,a			;256b
	ld hl,0c282h		;256c   ; lo de esta sala
	ld a,(0c281h)		;256f   ; la sala
	call lee_tabla		;2572   ; lee el que toca
	or c			;2575
	ld (hl),a			;2576
	pop hl			;2577
	pop bc			;2578
L_2579:
	pop af			;2579
	ret			;257a
mira_hecho:		; Z si aun no se ha hecho B en esta sala
	push bc			;257b
	push hl			;257c
	ld hl,0c282h		;257d   ; lo hecho en cada sala
	ld a,(0c281h)		;2580   ; la sala
	call lee_tabla		;2583   ; lee el que toca
L_2586:
	sla a		;2586   ; hasta el bit 5
	djnz L_2586		;2588
	bit 5,a		;258a
	pop hl			;258c
	pop bc			;258d
	ret			;258e
toca_al_heroe:		; Algo toca el cuerpo del heroe?
	ld a,(0c172h)		;258f   ; FF = la partida esta parada
	and a			;2592
	ret nz			;2593
	ld ix,0c243h		;2594   ; la Y del sprite del heroe
	call busca_choque		;2598   ; los tres bichos
	ret nc			;259b
	call apunta_hecho		;259c   ; se lleva por delante al que toca
	ld a,004h		;259f   ; sale en el mismo sitio
	ld (0c25fh),a		;25a1   ; donde vuelve a salir; 4 = en el sitio
	ld a,b			;25a4
	cp 001h		;25a5   ; aranya, murcielago, polilla o serpiente
	jp nz,muere		;25a7
	ld a,(0c2beh)		;25aa   ; FF = sala con balsa
	and a			;25ad   ; la balsa: se sube
	jp nz,sube_a_la_balsa		;25ae
	ld a,(0c2bfh)		;25b1   ; FF = sala con tentaculo
	and a			;25b4
	jr nz,L_25BA		;25b5
	jp apaga_lampara		;25b7   ; la lampara: se apaga
L_25BA:
	ld a,0ffh		;25ba   ; el tentaculo
	ld (0c25ch),a		;25bc   ; FF = el tentaculo o el agua lo hunde
	ld a,002h		;25bf   ; lo hunde
	ld (0c25fh),a		;25c1   ; volvera a salir en la banda de abajo
	xor a			;25c4
	jp muere		;25c5
muere_sin_energia:
	call calla_helice		;25c8
	call suena_muerte		;25cb
	ld a,069h		;25ce   ; 105 cuadros
	ld (0c25dh),a		;25d0   ; la cuenta de la muerte
	call dibuja_muerto		;25d3   ; el dibujo del heroe muerto
	jp para_partida		;25d6
muere:		; A = el bicho que lo ha matado, o 0
	ld (0c25eh),a		;25d9   ; que bicho lo ha matado
	ld a,069h		;25dc   ; 105 cuadros
	ld (0c25dh),a		;25de   ; la cuenta de la muerte
	call dibuja_muerto		;25e1   ; brazos en alto
	call para_partida		;25e4
	call calla_helice		;25e7
	call suena_muerte		;25ea
	ld a,(0c25ch)		;25ed   ; FF = el tentaculo o el agua lo hunde
	and a			;25f0
	ret z			;25f1   ; no se hunde
	push ix		;25f2
	ld ix,0c18ch		;25f4   ; la altura del heroe
	ld de,000a2h		;25f8   ; baja un cuarto de punto por cuadro
	call pon_topes		;25fb   ; sus topes
	ld a,002h		;25fe
	ld (ix+001h),a		;2600
	call arranca_movil		;2603   ; en marcha
	pop ix		;2606
	ret			;2608
quita_a_todos:
	ld b,003h		;2609
L_260B:
	ld a,b			;260b
	ld (0c25eh),a		;260c   ; que bicho lo ha matado
	push bc			;260f
	call quita_bicho		;2610
	pop bc			;2613
	djnz L_260B		;2614
	ret			;2616
quita_bicho:		; Esconde el bicho 0xC25E
	ld a,(0c25eh)		;2617   ; que bicho lo ha matado
	and a			;261a
	ret z			;261b
	cp 004h		;261c   ; el 4 no existe
	ret z			;261e
	sub 003h		;261f
	neg		;2621   ; al reves
	sla a		;2623
	sla a		;2625
	ld hl,0c26ch		;2627   ; cuatro bytes cada uno
	call lee_tabla		;262a   ; lee el que toca
	inc hl			;262d
	ld (hl),0e2h		;262e   ; Y = E2: fuera de la pantalla
	inc hl			;2630
	ld (hl),000h		;2631
	ret			;2633
una_vida_menos:		; Acarreo si no quedaba ninguna
	ld a,(0c031h)		;2634   ; las vidas de reserva
	and a			;2637
	jp z,sin_vidas		;2638
	dec a			;263b
	ld (0c031h),a		;263c   ; las vidas de reserva
	call pinta_vidas		;263f
	and a			;2642
	ret			;2643
sin_vidas:
	scf			;2644
	ret			;2645
fin_de_partida:		; GAME OVER y dos segundos quieto
	call calla		;2646
	ld a,078h		;2649
	ld (0c036h),a		;264b   ; 120 cuadros
	xor a			;264e
	ld (0c005h),a		;264f   ; que mensaje toca
	ld (0c006h),a		;2652   ; por donde va el mensaje
	cpl			;2655   ; de vuelta a la demostracion
	ld (0c001h),a		;2656   ; 0 = partida; FF = demostracion
	ld (0c172h),a		;2659   ; FF = la partida esta parada
	call pinta_game_over		;265c   ; el rotulo
	call apaga_laser		;265f
	call borra_heroe		;2662
	call quita_a_todos		;2665   ; sin bichos
	jp para_todo		;2668
vuelve_a_salir:		; Tras la muerte: otra vida en la misma sala, o el nivel entero si se acabo la energia
	call calla_muerte		;266b
	call una_vida_menos		;266e
	jp c,fin_de_partida		;2671   ; no quedaban
	ld a,(0c174h)		;2674   ; la energia
	and a			;2677   ; sin energia: el nivel desde el principio
	jp z,empieza_nivel		;2678
	ld a,(0c25fh)		;267b   ; donde vuelve a salir; 4 = en el sitio
	cp 004h		;267e
	jr z,L_269B		;2680
	ld c,a			;2682   ; la banda por cinco por ocho, mas 0x20
	sla a		;2683
	sla a		;2685
	add a,c			;2687
	sla a		;2688
	sla a		;268a
	sla a		;268c
	add a,020h		;268e
	ld (0c168h),a		;2690   ; la ultima altura buena del heroe
	ld a,0ffh		;2693
	ld (0c26bh),a		;2695   ; entra volando
	ld (0c25bh),a		;2698   ; FF = no hay suelo bajo los pies
L_269B:
	ld a,(0c26bh)		;269b   ; FF = el heroe va por el aire
	and a			;269e
	jr nz,L_26B0		;269f   ; con los pies en el suelo
	cpl			;26a1   ; sale ocho puntos mas arriba
	ld (0c26bh),a		;26a2   ; FF = el heroe va por el aire
	ld (0c25bh),a		;26a5   ; FF = no hay suelo bajo los pies
	ld a,(0c168h)		;26a8   ; la ultima altura buena del heroe
	sub 008h		;26ab
	ld (0c168h),a		;26ad   ; la ultima altura buena del heroe
L_26B0:
	ld a,001h		;26b0
	ld (0c25eh),a		;26b2   ; que bicho lo ha matado
	ld a,(0c25ch)		;26b5   ; FF = el tentaculo o el agua lo hunde
	ld c,a			;26b8
	ld a,(0c2bfh)		;26b9   ; FF = sala con tentaculo
	and c			;26bc
	call nz,quita_bicho		;26bd   ; y sin tentaculo
	xor a			;26c0
	ld (0c258h),a		;26c1   ; FF = va en la balsa
	ld (0c25ch),a		;26c4   ; FF = el tentaculo o el agua lo hunde
	jp mete_heroe		;26c7   ; entra por arriba
dinamita_y_bichos:		; La explosion contra los tres bichos
	ld ix,0c237h		;26ca   ; los sprites de la dinamita
	jr mata_bicho		;26ce
laser_y_bichos:		; El rayo contra los tres bichos
	ld a,(0c172h)		;26d0   ; FF = la partida esta parada
	and a			;26d3
	ret nz			;26d4
	ld a,(0c260h)		;26d5   ; FF = el laser esta encendido
	and a			;26d8
	ret z			;26d9   ; apagado
	ld ix,0c24fh		;26da   ; los sprites del laser
mata_bicho:		; 50 puntos y su rotulo; a la lampara la apaga
	call busca_choque		;26de
	ret nc			;26e1
	call apunta_hecho		;26e2   ; no volvera a estar
	ld a,b			;26e5
	cp 001h		;26e6
	jr z,apaga_lampara		;26e8   ; la lampara no da puntos: se queda a oscuras
	ld a,003h		;26ea   ; del 3 al 1, a 0 y 4
	sub b			;26ec
	sla a		;26ed
	sla a		;26ef
	ld hl,0c26ch		;26f1   ; las cosas de la sala: que, Y, X y cuenta
	call lee_tabla		;26f4   ; lee el que toca
	ld c,a			;26f7
	ld (hl),023h		;26f8   ; "50"
	inc hl			;26fa
	ld a,(iy+000h)		;26fb   ; su Y
	ld (hl),a			;26fe
	inc hl			;26ff
	ld a,(iy+001h)		;2700   ; su X
	ld (hl),a			;2703
	inc hl			;2704   ; 24 cuadros
	ld (hl),018h		;2705
	ld a,c			;2707   ; la serpiente
	cp 015h		;2708
	jr nz,L_2713		;270a
	ld a,(iy-003h)		;270c   ; el rotulo, donde la cabeza
	add a,00eh		;270f
	dec hl			;2711
	ld (hl),a			;2712
L_2713:
	ld de,00050h		;2713   ; 50 puntos
	jp suma_puntos		;2716   ; los puntos
apaga_lampara:
	ld a,(0c215h)		;2719   ; FF = la lampara esta apagada
	and a			;271c
	ret nz			;271d
	cpl			;271e
	ld (0c215h),a		;271f   ; FF = la lampara esta apagada
	jp pide_colores		;2722   ; los colores
busca_choque:		; El sprite IX contra los tres de los bichos; acarreo y B = cual
	ld iy,0c223h		;2725   ; los sprites que matan
	ld b,003h		;2729   ; tres
L_272B:
	call se_tocan		;272b
	ret c			;272e   ; ese
	ld de,00008h		;272f
	add iy,de		;2732   ; dos sprites cada uno
	djnz L_272B		;2734
	and a			;2736
	ret			;2737
se_tocan:		; Dos cajas, cada una con el tamano de su dibujo
	ld a,(0c21fh)		;2738   ; los sprites: Y, X, dibujo y color
	cp 0d0h		;273b
	ret z			;273d   ; pintando la sala, no
	ld a,(ix+000h)		;273e   ; la Y del sprite
	cp 0d0h		;2741
	jr c,L_2749		;2743
	cp 0e3h		;2745   ; escondido
	ccf			;2747
	ret nc			;2748
L_2749:
	ld a,(iy+000h)		;2749   ; su Y
	cp 0d0h		;274c
	jr c,L_2754		;274e
	cp 0e3h		;2750
	ccf			;2752
	ret nc			;2753
L_2754:
	ld hl,DATA_t_cajas		;2754   ; la caja del bicho
	ld a,(iy+002h)		;2757   ; su cuenta
	call lee_tabla		;275a   ; lee el que toca
	ex de,hl			;275d
	ld hl,DATA_t_cajas		;275e   ; la del otro
	ld a,(ix+002h)		;2761   ; el dibujo
	call lee_tabla		;2764   ; lee el que toca
	call distancia_menor		;2767   ; en vertical
	ret nc			;276a
	inc ix		;276b   ; y en horizontal
	inc iy		;276d
	call distancia_menor		;276f
	dec ix		;2772
	dec iy		;2774
	ret			;2776
distancia_menor:		; Acarreo si la distancia es menor que la suma de los dos medios lados
	ld a,(de)			;2777
	inc de			;2778
	add a,(hl)			;2779
	inc hl			;277a   ; negativo: este dibujo no choca con nada
	jp m,no_choca		;277b
	ld c,a			;277e
	ld a,(de)			;277f
	inc de			;2780
	add a,(iy+000h)		;2781   ; su centro
	sub (hl)			;2784
	inc hl			;2785
	sub (ix+000h)		;2786   ; menos el otro
	jp p,L_278E		;2789
	neg		;278c   ; sin signo
L_278E:
	sub c			;278e
	ret			;278f
no_choca:
	inc de			;2790
	inc hl			;2791
	and a			;2792
	ret			;2793
apaga_laser:
	xor a			;2794
	ld (0c260h),a		;2795   ; y su sonido
	jp calla_laser		;2798
enciende_rayo:
	ld a,0ffh		;279b
	ld (0c260h),a		;279d   ; FF = el laser esta encendido
	call prepara_laser		;27a0   ; desde la mano
	jp suena_laser		;27a3

; ----------------------------------------------------------------------
; ===== LOS SPRITES =====
; ----------------------------------------------------------------------
coloca_sprites:		; Heroe, bichos, laser y dinamita en la lista de sprites
	ld ix,0c23fh		;27a6   ; el sprite del cuerpo
	ld a,(0c18ch)		;27aa   ; la altura del heroe
	sub 018h		;27ad   ; 24 puntos mas arriba que la altura
	ld d,a			;27af
	ld a,(0c192h)		;27b0   ; la X
	ld e,a			;27b3
	ld c,002h		;27b4
	call pon_sprites		;27b6   ; el cuerpo: dos sprites
	ld a,010h		;27b9   ; las piernas, 16 mas abajo
	add a,d			;27bb
	ld d,a			;27bc
	call pon_sprites		;27bd
	ld ix,0c21fh		;27c0   ; los tres bichos
	ld iy,0c26ch		;27c4   ; las cosas de la sala: que, Y, X y cuenta
	ld b,003h		;27c8
L_27CA:
	push bc			;27ca   ; cada uno
	ld a,(iy+000h)		;27cb   ; su Y
	inc iy		;27ce
	ld hl,DATA_t_formas		;27d0   ; su fila en la tabla de formas
	call lee_tabla		;27d3   ; lee el que toca
	call coloca_objeto		;27d6   ; dos sprites
	pop bc			;27d9
	djnz L_27CA		;27da   ; los tres
	ld ix,0c24fh		;27dc   ; los sprites del laser
	ld a,(0c260h)		;27e0   ; FF = el laser esta encendido
	and a			;27e3   ; E2: escondido
	ld hl,000e2h		;27e4   ; fuera de la pantalla
	jr z,L_27F8		;27e7   ; laser apagado
	ld (0c23fh),hl		;27e9   ; disparando, la mitad del cuerpo se esconde para no pasar de cuatro sprites por linea
	ld a,(0c18ch)		;27ec   ; el cuerpo
	sub 018h		;27ef
	ld l,a			;27f1
	ld a,(0c192h)		;27f2   ; la X del heroe
	add a,002h		;27f5   ; dos puntos a la derecha
	ld h,a			;27f7
L_27F8:
	ld (0c27ch),hl		;27f8   ; donde sale el laser
	ld hl,DATA_t_forma_laser		;27fb   ; su forma
	ld iy,0c27ch		;27fe   ; donde sale el laser
	call hacia_donde_mira		;2802   ; la otra si mira a la izquierda
	call lee_tabla		;2805   ; lee el que toca
	call coloca_objeto		;2808
	ld ix,0c237h		;280b   ; los sprites de la dinamita
	ld hl,02ca5h		;280f   ; la dinamita
	ld a,(0c039h)		;2812   ; la cuenta de la dinamita; 0 = no hay
	and a			;2815
	jr z,L_2822		;2816
	ld hl,02cach		;2818   ; menos de 17 cuadros: el rotulo o la explosion
	cp 011h		;281b
	jr c,L_2822		;281d
	ld hl,DATA_t_forma_dinamita		;281f   ; la mecha
L_2822:
	ld iy,0c279h		;2822   ; la dinamita: Y, X y cuenta
	jp coloca_objeto		;2826   ; dos sprites
alcance_laser:		; Que trozo del rayo se ve: hasta la pared y con el hueco que corre
	ld a,(0c260h)		;2829   ; FF = el laser esta encendido
	and a			;282c
	ret z			;282d   ; apagado, nada
	xor a			;282e   ; por ahora no choca
	ld (0c263h),a		;282f   ; FF = el rayo choca con la pared
	ld de,00000h		;2832   ; ni se ve
	ld a,(0c250h)		;2835   ; la X del sprite del laser
	ld c,a			;2838
	ld a,(0c192h)		;2839   ; la X del heroe
	sub c			;283c   ; lo que se ha alejado de la mano
	jr nc,L_2841		;283d
	neg		;283f
L_2841:
	cp 040h		;2841   ; demasiado
	jr nc,L_2882		;2843
	ld a,(0c24fh)		;2845   ; la altura de la mano
	add a,00ch		;2848   ; doce puntos mas abajo que su sprite
	ld b,0ffh		;284a   ; FF: ademas apunta la pared que toca
	call mascara_de_fila		;284c   ; mira tambien si quema la pared
	ld a,(0c19eh)		;284f   ; el largo del disparo
	and a			;2852   ; al salir de la mano
	jr nz,L_286B		;2853
	call hacia_donde_mira		;2855   ; hacia donde mira
	and a			;2858   ; hacia la izquierda
	jr nz,L_2863		;2859
	ld d,000h		;285b   ; el lado de la mano
	ld a,e			;285d
	and 07ch		;285e   ; deja un trozo de la mitad derecha
	ld e,a			;2860
	jr L_286B		;2861
L_2863:
	ld e,000h		;2863   ; la mitad derecha, fuera
	ld a,d			;2865
	and 0feh		;2866   ; y un trozo de la izquierda
	ld d,a			;2868
	jr L_286B		;2869
L_286B:
	ld a,(0c19eh)		;286b   ; en el primer paso
	cp 006h		;286e   ; seis: el segundo paso
	jr nz,L_2882		;2870
	call hacia_donde_mira		;2872   ; hacia donde mira
	and a			;2875
	jr nz,L_287E		;2876
	ld a,d			;2878   ; se quita el otro
	and 00fh		;2879   ; media mitad menos
	ld d,a			;287b
	jr L_2882		;287c
L_287E:
	ld a,e			;287e
	and 0f0h		;287f   ; media mitad menos
	ld e,a			;2881
L_2882:
	ld (0c261h),de		;2882   ; los dos bytes del rayo
	ret			;2886
pinta_laser:		; Los dos bytes del rayo, en el dibujo 35
	ld de,(0c261h)		;2887   ; los dos bytes del rayo
	ld hl,039ach		;288b
	jp pon_dos_bytes		;288e
pinta_heroe:		; El dibujo del heroe, recortado contra la pared
	ld a,(0c16ah)		;2891   ; FF = el heroe esta entrando
	and a			;2894
	ret z			;2895   ; solo mientras entra
pinta_heroe_ya:		; Lo mismo, sin mirar si esta entrando
	ld a,(0c036h)		;2896   ; la espera antes de atender los mandos
	and a			;2899
	ret nz			;289a
	ld a,(0c25dh)		;289b   ; la cuenta de la muerte
	and a			;289e
	jr nz,L_28C9		;289f
	call hacia_donde_mira		;28a1   ; hacia donde mira
	and a			;28a4
	jr nz,L_28B8		;28a5
	ld hl,DATA_s_cuerpo_der		;28a7   ; cuerpo a la derecha
	call descomprime		;28aa   ; a la memoria intermedia
	ld hl,DATA_s_vuela_der		;28ad   ; las piernas
	ld de,0c0b0h		;28b0   ; la tira del techo
	call descomprime_en		;28b3
	jr L_28D1		;28b6
L_28B8:
	ld hl,DATA_s_cuerpo_izq		;28b8   ; a la izquierda
	call descomprime		;28bb   ; a la memoria intermedia
	ld hl,DATA_s_vuela_izq		;28be
	ld de,0c0b0h		;28c1   ; la tira del techo
	call descomprime_en		;28c4
	jr L_28D1		;28c7
L_28C9:
	ld hl,DATA_s_muerto		;28c9   ; muerto
	call descomprime		;28cc   ; a la memoria intermedia
	jr L_28DC		;28cf
L_28D1:
	call dibujo_helice		;28d1   ; la helice que toque
	ld a,d			;28d4
	ld (0c058h),a		;28d5   ; el hueco de la helice en el dibujo
	ld a,e			;28d8
	ld (0c068h),a		;28d9   ; la otra mitad de la helice
L_28DC:
	ld ix,0c050h		;28dc   ; el primer color
	ld a,(0c243h)		;28e0   ; la Y del sprite del heroe
	call recorta		;28e3
	ld ix,0c090h		;28e6   ; el segundo
	ld a,(0c24bh)		;28ea   ; la Y del ultimo sprite del heroe
	call recorta		;28ed
sube_heroe:		; Los cuatro dibujos del heroe
	ld de,03800h		;28f0
	ld c,080h		;28f3
	jp a_vram		;28f5   ; a la VRAM
borra_heroe:
	ld de,0c050h		;28f8   ; la memoria intermedia
	ld c,080h		;28fb
	xor a			;28fd
	call rellena		;28fe
	jr sube_heroe		;2901
recorta:		; Quita de 16 filas lo que quede detras de la pared
	ld c,a			;2903
	ld b,010h		;2904
L_2906:
	ld a,c			;2906
	cp 0d0h		;2907   ; por encima de la pantalla
	jr nc,L_2919		;2909
	cp 057h		;290b
	jr nc,L_2939		;290d
	cp 02eh		;290f   ; la banda de arriba
	jr c,L_2919		;2911
	ld de,(0c266h)		;2913   ; la mascara de la pared de en medio
	jr L_291D		;2917
L_2919:
	ld de,(0c264h)		;2919   ; la mascara de la pared de arriba
L_291D:
	ld a,(ix+000h)		;291d   ; fila del dibujo: mitad izquierda
	and d			;2920
	ld (ix+000h),a		;2921   ; fila del dibujo: mitad izquierda
	ld a,(ix+010h)		;2924   ; fila del dibujo: mitad derecha
	and e			;2927
	ld (ix+010h),a		;2928   ; fila del dibujo: mitad derecha
	ld a,(ix+020h)		;292b   ; fila del dibujo: mitad izquierda, segundo color
	and d			;292e
	ld (ix+020h),a		;292f   ; fila del dibujo: mitad izquierda, segundo color
	ld a,(ix+030h)		;2932   ; fila del dibujo: mitad derecha, segundo color
	and e			;2935
	ld (ix+030h),a		;2936   ; fila del dibujo: mitad derecha, segundo color
L_2939:
	inc ix		;2939   ; la siguiente
	inc c			;293b
	djnz L_2906		;293c
	ret			;293e
mascaras_pared:		; Las mascaras de la banda de arriba y de la de en medio en la X del heroe
	ld a,(0c192h)		;293f   ; la X del heroe
	ld c,a			;2942
	ld a,018h		;2943   ; la banda de arriba
	ld b,000h		;2945
	push bc			;2947
	call mascara_de_fila		;2948
	ld (0c264h),de		;294b   ; la mascara de la pared de arriba
	pop bc			;294f
	ld a,040h		;2950   ; la de en medio
	call mascara_de_fila		;2952
	ld (0c266h),de		;2955   ; la mascara de la pared de en medio
	ret			;2959
mascara_de_fila:		; Que puntos de los 16 desde C no son pared, a la altura A
	push af			;295a
	ld a,b			;295b
	ld (0c268h),a		;295c   ; FF = se mira para el laser
	ld a,00fh		;295f
	add a,c			;2961   ; desde el final
	ld c,a			;2962
	pop af			;2963
	call que_hay		;2964   ; mira que hay
	ld de,08000h		;2967   ; un bit de guarda
	jr L_296F		;296a   ; el primer punto
L_296C:
	call que_hay_antes		;296c   ; cuatro puntos a la izquierda
L_296F:
	push af			;296f
	jr nc,L_2980		;2970   ; no es pared
	ld a,(0c268h)		;2972   ; es para el laser?
	and a			;2975
	jr z,L_2980		;2976
	ld a,0ffh		;2978   ; el rayo choca
	ld (0c263h),a		;297a   ; FF = el rayo choca con la pared
	call quema_pared		;297d   ; y quema la pared
L_2980:
	pop af			;2980
	ccf			;2981   ; un uno si no es pared
	rr d		;2982   ; el punto
	rr e		;2984   ; a la mascara de 16 bits
	ld a,(0c171h)		;2986   ; cuantos quedan de esta columna
	inc a			;2989
	ld b,a			;298a
	jr L_2991		;298b   ; el primer punto ya esta
L_298D:
	sra d		;298d   ; repite el mismo
	rr e		;298f
L_2991:
	jr c,L_2998		;2991
	dec c			;2993
	djnz L_298D		;2994   ; los puntos que caen en la misma columna
	jr L_296C		;2996   ; la columna siguiente
L_2998:
	ret			;2998   ; el bit de guarda ha salido: ya estan los 16
quema_pared:		; Un paso mas en la columna de la pared que toca el rayo
	push af			;2999
	push bc			;299a
	push de			;299b
	push hl			;299c
	ld a,(0c16bh)		;299d   ; solo en la banda de en medio
	and a			;29a0
	jr z,L_29C6		;29a1   ; no
	ld a,(0c29bh)		;29a3   ; la pared que se rompe y como es la sala
	srl a		;29a6
	srl a		;29a8   ; su columna
	ld c,a			;29aa
	ld a,(0c16fh)		;29ab   ; la columna de pared, 0 a 39
	cp c			;29ae
	jr z,L_29B5		;29af   ; es la columna de la pared
	inc c			;29b1   ; o la siguiente
	cp c			;29b2
	jr nz,L_29C6		;29b3   ; no es ninguna de las dos
L_29B5:
	ld b,004h		;29b5
	call mira_hecho		;29b7   ; la izquierda ya esta rota?
	jr z,L_29C2		;29ba
	ld hl,0c269h		;29bc   ; lo quemada que esta la columna izquierda
	inc (hl)			;29bf   ; un paso
	jr L_29C6		;29c0
L_29C2:
	ld hl,0c26ah		;29c2   ; pues la derecha
	inc (hl)			;29c5   ; un paso
L_29C6:
	pop hl			;29c6
	pop de			;29c7
	pop bc			;29c8
	pop af			;29c9
	ret			;29ca
coloca_objeto:		; De una cosa (Y, X y cuenta) y su forma, a dos sprites
	ld a,(iy+000h)		;29cb   ; su Y
	cp 0e2h		;29ce   ; esta escondida?
	jr nz,L_29E4		;29d0
	ld (ix+000h),0e2h		;29d2   ; escondida
	ld (ix+001h),000h		;29d6   ; su X
	ld (ix+004h),0e2h		;29da   ; la Y del segundo
	ld (ix+005h),000h		;29de   ; su X
	jr L_2A2B		;29e2
L_29E4:
	ld a,(hl)			;29e4   ; 0, quieta; si no, a que movil sigue en vertical
	inc hl			;29e5
	and a			;29e6   ; sigue a alguno?
	call nz,valor_de_movil		;29e7
	sub (iy+000h)		;29ea   ; su Y
	neg		;29ed
	ld (ix+000h),a		;29ef   ; la Y del primero
	ld (ix+004h),a		;29f2   ; la Y del segundo
	ld a,(hl)			;29f5
	and 07fh		;29f6   ; los siete bits bajos
	and a			;29f8
	call nz,valor_de_movil		;29f9
	bit 7,(hl)		;29fc   ; bit 7: por el otro lado
	inc hl			;29fe
	call nz,al_otro_lado		;29ff   ; en horizontal, y de que lado
	add a,(iy+001h)		;2a02   ; su X
	ld (ix+001h),a		;2a05   ; su X
	ld (ix+005h),a		;2a08   ; el dibujo
	ld a,(hl)			;2a0b
	inc hl			;2a0c
	ld (ix+002h),a		;2a0d   ; su dibujo
	add a,004h		;2a10   ; el segundo, el siguiente
	ld (ix+006h),a		;2a12   ; su dibujo
	call elige_color		;2a15
	call z,tapa_serpiente		;2a18   ; color 0: la mascara de la serpiente
	ld (ix+003h),a		;2a1b   ; su color
	call elige_color		;2a1e   ; el del segundo dibujo
	ld (ix+007h),a		;2a21   ; su color
	ld a,(iy+002h)		;2a24   ; su cuenta
	and a			;2a27
	call nz,gasta_cuenta		;2a28   ; con cuenta
L_2A2B:
	ld bc,00003h		;2a2b
	add iy,bc		;2a2e
	ld bc,00008h		;2a30
	add ix,bc		;2a33   ; la cosa siguiente
	ret			;2a35
gasta_cuenta:		; El rotulo dura lo que diga la cuenta
	dec a			;2a36
	ld (iy+002h),a		;2a37   ; su cuenta
	ret nz			;2a3a   ; aun no
	ld (iy+000h),0e2h		;2a3b   ; su Y
	ret			;2a3f
al_otro_lado:		; Mirando a la izquierda, por el otro lado
	neg		;2a40
	sub 004h		;2a42   ; cuatro puntos menos
	ret			;2a44
tapa_serpiente:		; Un sprite del color de la pared, quieto, que tapa a la serpiente metida
	ld a,(iy+001h)		;2a45   ; su X
	ld (ix+001h),a		;2a48   ; su X
	push hl			;2a4b
	ld hl,0c21ah		;2a4c   ; el color de su banda
	ld a,b			;2a4f
	dec a			;2a50
	call lee_tabla		;2a51   ; lee el que toca
	srl a		;2a54   ; el medio byte alto
	srl a		;2a56
	srl a		;2a58
	srl a		;2a5a
	pop hl			;2a5c
	ret			;2a5d
elige_color:		; A oscuras, los que tengan el bit 7 salen grises
	push hl			;2a5e
	ld h,(hl)			;2a5f
	bit 7,h		;2a60
	jr z,L_2A76		;2a62
	ld a,(0c215h)		;2a64   ; FF = la lampara esta apagada
	and a			;2a67   ; encendida
	jr z,L_2A76		;2a68
	bit 6,h		;2a6a   ; la lampara, siempre
	jr nz,L_2A74		;2a6c
	ld a,(0c039h)		;2a6e   ; la cuenta de la dinamita; 0 = no hay
	and a			;2a71   ; la explosion los alumbra
	jr nz,L_2A76		;2a72
L_2A74:
	ld h,00eh		;2a74   ; gris
L_2A76:
	ld a,h			;2a76
	and 00fh		;2a77
	pop hl			;2a79
	inc hl			;2a7a
	inc hl			;2a7b
	ret			;2a7c
valor_de_movil:		; El valor del movil A
	push hl			;2a7d
	ld hl,0c174h		;2a7e   ; la energia
	call lee_tabla		;2a81   ; lee el que toca
	pop hl			;2a84
	ret			;2a85
pon_sprites:		; Y X en C sprites seguidos
	push bc			;2a86
	ld b,c			;2a87
L_2A88:
	ld (ix+000h),d		;2a88   ; la Y del primero
	ld (ix+001h),e		;2a8b   ; su X
	inc ix		;2a8e
	inc ix		;2a90
	inc ix		;2a92
	inc ix		;2a94
	djnz L_2A88		;2a96
	pop bc			;2a98
	ret			;2a99
dibuja_muerto:
	ld hl,DATA_d_muerto		;2a9a
	xor a			;2a9d
	jp pon_dibujo		;2a9e   ; a los sprites
dibuja_postura:		; El cuerpo y las piernas segun hacia donde mire y lo que haga
	call hacia_donde_mira		;2aa1   ; hacia donde mira
	ld b,a			;2aa4
	ld hl,DATA_d_cuerpo_izq		;2aa5   ; a la izquierda
	inc b			;2aa8
	djnz L_2AAE		;2aa9
	ld hl,DATA_d_cuerpo_der		;2aab   ; a la derecha
L_2AAE:
	xor a			;2aae
	call pon_dibujo		;2aaf   ; a los sprites
	ld hl,DATA_d_vuela_izq		;2ab2   ; volando
	inc b			;2ab5
	djnz L_2ABB		;2ab6
	ld hl,DATA_d_vuela_der		;2ab8
L_2ABB:
	ld a,(0c26bh)		;2abb   ; FF = el heroe va por el aire
	and a			;2abe
	jr nz,L_2ADC		;2abf
	ld a,(0c258h)		;2ac1   ; FF = va en la balsa
	and a			;2ac4
	jr nz,L_2AD3		;2ac5
	ld a,(0c193h)		;2ac7   ; la velocidad horizontal del heroe
	and a			;2aca
	jr z,L_2AD3		;2acb
	call dibuja_piernas		;2acd   ; andando
	jp L_24CF		;2ad0
L_2AD3:
	ld hl,DATA_d_pie_izq		;2ad3   ; de pie
	inc b			;2ad6
	djnz L_2ADC		;2ad7
	ld hl,DATA_d_pie_der		;2ad9
L_2ADC:
	xor a			;2adc
	call pon_dibujo		;2add   ; a los sprites
	jp L_24CF		;2ae0
colores_heroe:		; Dibujo y color de los cuatro sprites del heroe
	ld ix,0c241h		;2ae3   ; el dibujo del cuerpo
	ld b,004h		;2ae7
L_2AE9:
	ld d,(hl)			;2ae9
	inc hl			;2aea
	ld e,(hl)			;2aeb
	inc hl			;2aec
	ld c,001h		;2aed
	call pon_sprites		;2aef
	djnz L_2AE9		;2af2
	ret			;2af4
espejo:		; Da la vuelta a los dibujos de 16x16 de la memoria intermedia
	push bc			;2af5
	push de			;2af6
	push hl			;2af7
	ld b,c			;2af8   ; cuantos bytes
	srl b		;2af9   ; de 32 en 32 bytes
	srl b		;2afb
	srl b		;2afd
	srl b		;2aff
	srl b		;2b01
	ld hl,0c050h		;2b03   ; la memoria intermedia
L_2B06:
	push bc			;2b06   ; un dibujo
	ex de,hl			;2b07
	ld hl,00010h		;2b08   ; la otra mitad
	add hl,de			;2b0b   ; la mitad derecha
	ld b,010h		;2b0c   ; 16 filas
L_2B0E:
	ld a,(de)			;2b0e   ; cambia una por otra
	ld c,(hl)			;2b0f   ; una de cada lado
	call dale_la_vuelta		;2b10   ; del reves
	ld (hl),a			;2b13   ; la izquierda, a la derecha
	inc hl			;2b14
	ld a,c			;2b15
	call dale_la_vuelta		;2b16
	ld (de),a			;2b19   ; y la derecha, a la izquierda
	inc de			;2b1a
	djnz L_2B0E		;2b1b
	pop bc			;2b1d
	djnz L_2B06		;2b1e
	pop hl			;2b20
	pop de			;2b21
	pop bc			;2b22
	ret			;2b23
pon_dibujo:		; El dibujo A de la lista HL a su sitio en la tabla de sprites
	push af			;2b24
	push bc			;2b25
	ld c,(hl)			;2b26   ; a que sprite
	inc hl			;2b27
	sla a		;2b28   ; dos bytes por direccion
	call lee_tabla		;2b2a   ; la direccion
	ld e,(hl)			;2b2d   ; la direccion del dibujo
	inc hl			;2b2e
	ld d,(hl)			;2b2f
	ld b,000h		;2b30
	sla c		;2b32   ; por ocho
	rl b		;2b34   ; en 16 bits
	sla c		;2b36
	rl b		;2b38
	sla c		;2b3a
	rl b		;2b3c
	ld hl,03800h		;2b3e   ; la tabla de sprites
	add hl,bc			;2b41   ; su sitio en la VRAM
	ex de,hl			;2b42
	call descomprime_a_vram		;2b43   ; a la VRAM
	pop bc			;2b46
	pop af			;2b47
	ret			;2b48
pon_dos_bytes:		; D en la columna izquierda del dibujo y E en la derecha
	ex de,hl			;2b49
	ld a,h			;2b4a   ; la mitad izquierda
	ld (0c050h),a		;2b4b   ; la memoria intermedia
	ld c,001h		;2b4e   ; un byte
	call a_vram		;2b50   ; a la VRAM
	ld a,l			;2b53   ; la mitad derecha
	ld (0c050h),a		;2b54   ; la memoria intermedia
	ld hl,0000fh		;2b57   ; 16 bytes mas alla
	add hl,de			;2b5a
	ex de,hl			;2b5b
	ld c,001h		;2b5c   ; un byte
	jp a_vram		;2b5e   ; a la VRAM
carga_sprites:		; Los colores del heroe y los diez dibujos fijos
	ld hl,DATA_t_sprites_heroe		;2b61
	call colores_heroe		;2b64
	ld hl,DATA_d_fijos		;2b67
	ld b,00ah		;2b6a   ; diez
	xor a			;2b6c
L_2B6D:
	push hl			;2b6d
	call pon_dibujo		;2b6e   ; a los sprites
	pop hl			;2b71
	inc hl			;2b72
	inc hl			;2b73
	inc hl			;2b74
	djnz L_2B6D		;2b75
	jp pinta_bichos		;2b77   ; y los de los bichos

; ----------------------------------------------------------------------
; DATOS d_fijos: Los diez dibujos fijos: a que numero de sprite y de donde
;   0x2b7a..0x2b98  (30 bytes)
DATA_d_fijos:
	defb 020h,093h,036h	; 2b7a
	defb 024h,0a2h,036h	; 2b7d
	defb 02ch,0d8h,036h	; 2b80
	defb 038h,0f7h,036h	; 2b83
	defb 03ch,009h,037h	; 2b86
	defb 048h,01ch,037h	; 2b89
	defb 04ch,030h,037h	; 2b8c
	defb 044h,041h,037h	; 2b8f
	defb 054h,07dh,033h	; 2b92
	defb 058h,088h,033h	; 2b95

; ----------------------------------------------------------------------
; DATOS d_explosion: La explosion: numero de sprite y direcciones
;   0x2b98..0x2ba1  (9 bytes)
DATA_d_explosion:
	defb 050h	; 2b98
	defw 03778h,0378fh,037aeh,0378fh	; 2b99  -> DATA_s_explosion_1 DATA_s_explosion_2 DATA_s_explosion_3 DATA_s_explosion_2

; ----------------------------------------------------------------------
; DATOS d_mecha: La mecha: numero de sprite y direcciones
;   0x2ba1..0x2baa  (9 bytes)
DATA_d_mecha:
	defb 040h	; 2ba1
	defw 0374ch,03759h,03768h,03759h	; 2ba2  -> DATA_s_mecha_1 DATA_s_mecha_2 DATA_s_mecha_3 DATA_s_mecha_2

; ----------------------------------------------------------------------
; DATOS d_aranya: La aranya: numero de sprite y direcciones
;   0x2baa..0x2baf  (5 bytes)
DATA_d_aranya:
	defb 010h	; 2baa
	defw 035c9h,035dfh	; 2bab  -> DATA_s_aranya_1 DATA_s_aranya_2

; ----------------------------------------------------------------------
; DATOS d_murcielago: El murcielago: numero de sprite y direcciones
;   0x2baf..0x2bb4  (5 bytes)
DATA_d_murcielago:
	defb 018h	; 2baf
	defw 035f4h,0360ah	; 2bb0  -> DATA_s_murcielago_1 DATA_s_murcielago_2

; ----------------------------------------------------------------------
; DATOS d_polilla: Las alas de la polilla: numero de sprite y direcciones
;   0x2bb4..0x2bbd  (9 bytes)
DATA_d_polilla:
	defb 01ch	; 2bb4
	defw 03623h,03645h,03667h,03679h	; 2bb5  -> DATA_s_polilla_1 DATA_s_polilla_2 DATA_s_polilla_3 DATA_s_polilla_4

; ----------------------------------------------------------------------
; DATOS d_serpiente: La serpiente: numero de sprite y direcciones
;   0x2bbd..0x2bc2  (5 bytes)
DATA_d_serpiente:
	defb 028h	; 2bbd
	defw 036b5h,036c7h	; 2bbe  -> DATA_s_serpiente_1 DATA_s_serpiente_2

; ----------------------------------------------------------------------
; DATOS d_cuerpo_der: El cuerpo, a la derecha: numero de sprite y direcciones
;   0x2bc2..0x2bc5  (3 bytes)
DATA_d_cuerpo_der:
	defb 000h	; 2bc2
	defw 03405h	; 2bc3  -> DATA_s_cuerpo_der

; ----------------------------------------------------------------------
; DATOS d_cuerpo_izq: A la izquierda: numero de sprite y direcciones
;   0x2bc5..0x2bc8  (3 bytes)
DATA_d_cuerpo_izq:
	defb 000h	; 2bc5
	defw 03428h	; 2bc6  -> DATA_s_cuerpo_izq

; ----------------------------------------------------------------------
; DATOS d_muerto: El heroe muerto: numero de sprite y direcciones
;   0x2bc8..0x2bcb  (3 bytes)
DATA_d_muerto:
	defb 000h	; 2bc8
	defw 0357bh	; 2bc9  -> DATA_s_muerto

; ----------------------------------------------------------------------
; DATOS d_vuela_der: Las piernas volando, a la derecha: numero de sprite y
;   direcciones
;   0x2bcb..0x2bce  (3 bytes)
DATA_d_vuela_der:
	defb 00ch	; 2bcb
	defw 0344bh	; 2bcc  -> DATA_s_vuela_der

; ----------------------------------------------------------------------
; DATOS d_vuela_izq: A la izquierda: numero de sprite y direcciones
;   0x2bce..0x2bd1  (3 bytes)
DATA_d_vuela_izq:
	defb 00ch	; 2bce
	defw 0345eh	; 2bcf  -> DATA_s_vuela_izq

; ----------------------------------------------------------------------
; DATOS d_pie_der: Las piernas quietas, a la derecha: numero de sprite y
;   direcciones
;   0x2bd1..0x2bd4  (3 bytes)
DATA_d_pie_der:
	defb 00ch	; 2bd1
	defw 03471h	; 2bd2  -> DATA_s_pie_der

; ----------------------------------------------------------------------
; DATOS d_pie_izq: A la izquierda: numero de sprite y direcciones
;   0x2bd4..0x2bd7  (3 bytes)
DATA_d_pie_izq:
	defb 00ch	; 2bd4
	defw 0347eh	; 2bd5  -> DATA_s_pie_izq

; ----------------------------------------------------------------------
; DATOS d_anda_der: Andando a la derecha, cinco dibujos: numero de sprite y
;   direcciones
;   0x2bd7..0x2be2  (11 bytes)
DATA_d_anda_der:
	defb 00ch	; 2bd7
	defw 034eeh,0348dh,034a7h,034bfh,034d9h	; 2bd8

; ----------------------------------------------------------------------
; DATOS d_anda_izq: A la izquierda: numero de sprite y direcciones
;   0x2be2..0x2bed  (11 bytes)
DATA_d_anda_izq:
	defb 00ch	; 2be2
	defw 03563h,03505h,03520h,03536h,0354eh	; 2be3

; ----------------------------------------------------------------------
; DATOS d_tentaculo: El tentaculo: numero de sprite y direcciones
;   0x2bed..0x2bf8  (11 bytes)
DATA_d_tentaculo:
	defb 058h	; 2bed
	defw 03388h,03399h,033aeh,033c7h,033e3h	; 2bee

; ----------------------------------------------------------------------
; DATOS t_cajas: La caja de cada dibujo: medio alto, centro, medio ancho y
;   centro; EC no choca con nada
;   0x2bf8..0x2c58  (96 bytes)
DATA_t_cajas:
	defb 00bh,014h,005h,008h	; 2bf8
	defb 00bh,014h,005h,008h	; 2bfc
	defb 00bh,014h,005h,008h	; 2c00
	defb 00bh,014h,005h,008h	; 2c04
	defb 000h,000h,000h,000h	; 2c08
	defb 006h,006h,005h,005h	; 2c0c
	defb 000h,000h,000h,000h	; 2c10
	defb 005h,007h,005h,006h	; 2c14
	defb 006h,007h,005h,006h	; 2c18
	defb 000h,000h,000h,000h	; 2c1c
	defb 004h,004h,006h,006h	; 2c20
	defb 000h,000h,000h,000h	; 2c24
	defb 004h,004h,003h,007h	; 2c28
	defb 001h,00ch,008h,008h	; 2c2c
	defb 000h,000h,000h,000h	; 2c30
	defb 0ech,000h,0ech,000h	; 2c34
	defb 0ech,000h,0ech,000h	; 2c38
	defb 014h,0f9h,018h,008h	; 2c3c
	defb 0ech,000h,0ech,000h	; 2c40
	defb 0ech,000h,0ech,000h	; 2c44
	defb 014h,0f9h,018h,008h	; 2c48
	defb 003h,000h,006h,008h	; 2c4c
	defb 003h,000h,006h,008h	; 2c50
	defb 006h,00bh,006h,008h	; 2c54

; ----------------------------------------------------------------------
; DATOS t_formas: Como se pinta cada cosa: movil vertical, movil horizontal,
;   dibujo y cuatro colores. Aranya, murcielago, polilla, serpiente, lampara,
;   50, balsa y tentaculo
;   0x2c58..0x2c90  (56 bytes)
DATA_t_formas:
	defb 000h,000h,010h,082h,082h,089h,089h	; 2c58
	defb 006h,000h,018h,089h,089h,000h,000h	; 2c5f
	defb 006h,00ch,01ch,08fh,08fh,089h,089h	; 2c66
	defb 000h,006h,024h,000h,000h,082h,082h	; 2c6d
	defb 000h,000h,02ch,0c0h,0c0h,0cfh,0cfh	; 2c74
	defb 000h,000h,038h,00bh,00bh,001h,001h	; 2c7b
	defb 000h,012h,054h,00bh,00bh,000h,000h	; 2c82
	defb 000h,030h,058h,007h,007h,000h,000h	; 2c89

; ----------------------------------------------------------------------
; DATOS t_forma_laser: El rayo, a la derecha y a la izquierda
;   0x2c90..0x2c9e  (14 bytes)
DATA_t_forma_laser:
	defb 000h,02ah,034h,008h,008h,000h,000h	; 2c90
	defb 000h,0aah,034h,008h,008h,000h,000h	; 2c97

; ----------------------------------------------------------------------
; DATOS t_forma_dinamita: La mecha, el rotulo 75 y la explosion
;   0x2c9e..0x2cb3  (21 bytes)
DATA_t_forma_dinamita:
	defb 000h,000h,040h,00bh,00bh,008h,008h	; 2c9e
	defb 000h,000h,048h,00bh,00bh,001h,001h	; 2ca5
	defb 000h,000h,050h,00bh,00bh,000h,000h	; 2cac

; ======================================================================
; CODIGO 0x2cb3..0x2e1d  (362 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA SALA =====
; ----------------------------------------------------------------------
coloca_cosas:		; De los tres primeros bytes de la sala, tres cosas: arriba la lampara, las otras dos bichos
	xor a			;2cb3   ; ninguna clase de bicho aun
	ld (0c27fh),a		;2cb4   ; que clases de bicho hay en la sala
	ld de,0c292h		;2cb7   ; los bytes de la sala
	ld hl,0c26ch		;2cba   ; las cosas de la sala: que, Y, X y cuenta
	ld b,003h		;2cbd   ; tres cosas, de abajo arriba
	ld c,063h		;2cbf   ; abajo, en 0x63
L_2CC1:
	push bc			;2cc1   ; la 3, la 2 y la 1
	ld a,b			;2cc2
	cp 001h		;2cc3
	ld a,004h		;2cc5   ; la de arriba siempre es la lampara
	jr z,L_2CCF		;2cc7
	ld a,(de)			;2cc9
	and 003h		;2cca   ; aranya, murcielago, polilla o serpiente
	call apunta_clase		;2ccc   ; apunta que hay de esa clase
L_2CCF:
	ld b,a			;2ccf   ; por siete: su fila en la tabla de formas
	sla a		;2cd0   ; por ocho
	sla a		;2cd2
	sla a		;2cd4
	sub b			;2cd6   ; menos una
	ld (hl),a			;2cd7   ; la columna
	ld a,(de)			;2cd8   ; el mismo byte
	srl a		;2cd9   ; menos de 4 o mas de 35: no hay
	srl a		;2cdb   ; la columna, de 0 a 39
	cp 004h		;2cdd   ; a la izquierda del todo
	jr c,L_2D11		;2cdf
	cp 024h		;2ce1   ; a la derecha del todo
	jr nc,L_2D11		;2ce3
	sla a		;2ce5   ; seis puntos por columna, mas ocho
	ld b,a			;2ce7
	sla a		;2ce8   ; por cuatro
	add a,b			;2cea   ; por seis
	add a,008h		;2ceb
	bit 1,b		;2ced   ; con las columnas impares
	jr z,L_2CF3		;2cef
	sub 002h		;2cf1   ; dos puntos menos
L_2CF3:
	ld b,a			;2cf3
	push bc			;2cf4
	push de			;2cf5
	push hl			;2cf6
	ld a,(hl)			;2cf7
	cp 015h		;2cf8   ; la serpiente se mira 12 puntos mas alla
	jr nz,L_2D00		;2cfa
	ld a,00ch		;2cfc   ; mira 12 puntos a la derecha
	add a,b			;2cfe
	ld b,a			;2cff
L_2D00:
	ld a,c			;2d00
	ld c,b			;2d01   ; C la X y A la Y
	call que_hay		;2d02   ; mira que hay
	pop hl			;2d05   ; si cae en la pared, no hay
	pop de			;2d06
	pop bc			;2d07
	jr c,L_2D11		;2d08   ; dentro de la pared: no sale
	inc hl			;2d0a
	ld (hl),c			;2d0b   ; la Y
	inc hl			;2d0c
	ld (hl),b			;2d0d   ; la X
	inc hl			;2d0e
	jr L_2D18		;2d0f
L_2D11:
	inc hl			;2d11
	ld (hl),0e2h		;2d12   ; escondida
	inc hl			;2d14
	ld (hl),000h		;2d15   ; sin X
	inc hl			;2d17
L_2D18:
	ld (hl),000h		;2d18   ; sin cuenta
	inc hl			;2d1a
	pop bc			;2d1b   ; la Y de esta
	ld a,c			;2d1c
	sub 028h		;2d1d   ; la siguiente, 40 puntos mas arriba
	ld c,a			;2d1f
	inc de			;2d20   ; el byte siguiente
	djnz L_2CC1		;2d21
	ld hl,000e2h		;2d23   ; sin dinamita
	ld (0c279h),hl		;2d26   ; la dinamita: Y, X y cuenta
	xor a			;2d29   ; apagado todo
	ld (0c27bh),a		;2d2a   ; la cuenta del rotulo de la dinamita
	ld (0c215h),a		;2d2d   ; con luz
	ld a,(0c2beh)		;2d30   ; FF = sala con balsa
	and a			;2d33
	jr z,L_2D42		;2d34
	ld hl,0c274h		;2d36   ; la balsa
	ld (hl),02ah		;2d39   ; forma 6: la balsa
	inc hl			;2d3b
	ld (hl),07eh		;2d3c   ; a la altura 7E
	inc hl			;2d3e
	ld (hl),000h		;2d3f
	ret			;2d41
L_2D42:
	ld a,(0c2bfh)		;2d42   ; FF = sala con tentaculo
	and a			;2d45
	jr z,L_2D64		;2d46
	ld a,(0c27fh)		;2d48   ; el tentaculo
	set 4,a		;2d4b   ; hay que animarlo
	ld (0c27fh),a		;2d4d   ; que clases de bicho hay en la sala
	ld hl,0c274h		;2d50   ; la cosa de arriba
	ld (hl),031h		;2d53   ; forma 7: el tentaculo
	inc hl			;2d55
	ld (hl),071h		;2d56   ; a la altura 71
	inc hl			;2d58
	ld (hl),000h		;2d59
	ld hl,0c26dh		;2d5b   ; la Y de la cosa de abajo
	ld a,(hl)			;2d5e   ; lo de abajo, dos puntos mas arriba
	sub 002h		;2d5f   ; dos puntos
	ld (hl),a			;2d61
	jr L_2D75		;2d62
L_2D64:
	ld hl,0c26ch		;2d64   ; las cosas de la sala: que, Y, X y cuenta
	ld a,(hl)			;2d67
	cp 007h		;2d68   ; murcielago
	jr z,L_2D70		;2d6a
	cp 00eh		;2d6c   ; o polilla
	jr nz,L_2D75		;2d6e
L_2D70:
	inc hl			;2d70
	ld a,(hl)			;2d71   ; tres puntos mas abajo
	add a,003h		;2d72   ; baja tres puntos
	ld (hl),a			;2d74
L_2D75:
	ld hl,0c274h		;2d75   ; la cosa de arriba
	ld a,(hl)			;2d78
	cp 01ch		;2d79   ; la fila 4: la lampara
	jr nz,L_2D82		;2d7b
	inc hl			;2d7d
	ld a,(hl)			;2d7e   ; la lampara, dos mas arriba
	sub 002h		;2d7f   ; sube dos
	ld (hl),a			;2d81
L_2D82:
	ld b,001h		;2d82   ; ya se habia apagado?
	call mira_hecho		;2d84   ; mira si ya esta hecho
	ret z			;2d87
	ld a,0ffh		;2d88   ; ya estaba apagada
	ld (0c215h),a		;2d8a   ; FF = la lampara esta apagada
	ret			;2d8d
apunta_clase:		; El bit A de 0xC27F
	push af			;2d8e
	push bc			;2d8f
	inc a			;2d90   ; cuantas vueltas
	ld b,a			;2d91
	xor a			;2d92
	scf			;2d93   ; un uno
L_2D94:
	rl a		;2d94   ; lo lleva a su bit
	djnz L_2D94		;2d96
	ld b,a			;2d98
	ld a,(0c27fh)		;2d99   ; que clases de bicho hay en la sala
	or b			;2d9c   ; con las que ya hubiera
	ld (0c27fh),a		;2d9d   ; que clases de bicho hay en la sala
	pop bc			;2da0
	pop af			;2da1
	ret			;2da2
lee_sala:		; Los ocho bytes de la sala, uno de cada plano de 256
	ld ix,0c292h		;2da3   ; los bytes de la sala
	ld a,(0c281h)		;2da7   ; las salas 11 en adelante
	cp 00bh		;2daa
	jr c,L_2DB8		;2dac
	ld (ix+005h),0ffh		;2dae   ; ni techo abierto ni nada
	ld (ix+008h),0ffh		;2db2   ; el techo, otra mitad
	jr L_2DC0		;2db6
L_2DB8:
	ld (ix+005h),0c0h		;2db8   ; la primera: abierta en medio del techo
	ld (ix+008h),0feh		;2dbc   ; el techo, otra mitad
L_2DC0:
	ld hl,DATA_t_ultima_sala		;2dc0   ; la del minero
	ld a,(0c280h)		;2dc3   ; el nivel, de 0 a 19
	call lee_tabla		;2dc6   ; lee el que toca
	ld (ix+00ah),a		;2dc9   ; la ultima sala del nivel
	ld hl,DATA_t_primera_sala		;2dcc   ; la primera
	ld a,(0c280h)		;2dcf   ; el nivel, de 0 a 19
	call lee_tabla		;2dd2   ; los ocho planos
	ld hl,DATA_salas_0		;2dd5   ; los planos
	call lee_tabla		;2dd8   ; lee el que toca
	ld a,(0c281h)		;2ddb   ; la sala
	call lee_tabla		;2dde   ; lee el que toca
	ld de,00100h		;2de1   ; 256 salas
	ld b,008h		;2de4   ; ocho
L_2DE6:
	ld a,(hl)			;2de6   ; el byte
	ld (ix+000h),a		;2de7   ; el quinto: su suelo
	inc ix		;2dea
	ld a,004h		;2dec
	cp b			;2dee
	call z,techo_de_la_sala		;2def
	ld a,002h		;2df2   ; el septimo: la otra mitad
	cp b			;2df4
	call z,techo_de_la_sala		;2df5
	add hl,de			;2df8   ; el plano siguiente
	djnz L_2DE6		;2df9
	ld a,(0c281h)		;2dfb   ; la primera sala
	and a			;2dfe
	ret nz			;2dff   ; en las demas, la del byte
	ld hl,0c29bh		;2e00   ; la pared que se rompe y como es la sala
	ld a,(hl)			;2e03   ; su pared, siempre en la columna 15
	and 003h		;2e04
	or 03ch		;2e06   ; 0x3C: columna 15
	ld (hl),a			;2e08
	ret			;2e09
techo_de_la_sala:		; El techo es el suelo de la sala de antes
	ld a,(0c281h)		;2e0a   ; la sala
	and a			;2e0d
	jr z,L_2E1A		;2e0e   ; en la primera no
	cp 00bh		;2e10   ; desde la 11 no se comunican por arriba
	jr nc,L_2E1A		;2e12   ; desde la 11 tampoco
	dec hl			;2e14   ; el byte de la sala anterior
	ld a,(hl)			;2e15
	inc hl			;2e16
	ld (ix+000h),a		;2e17   ; lo de abajo
L_2E1A:
	inc ix		;2e1a
	ret			;2e1c

; ----------------------------------------------------------------------
; DATOS t_cierre: Los ocho pasos de la pared que se cierra
;   0x2e1d..0x2e25  (8 bytes)
DATA_t_cierre:
	defb 00fh,01fh,03fh,07fh,0ffh,07fh,03fh,01fh	; 2e1d  ..?...?.

; ======================================================================
; CODIGO 0x2e25..0x30da  (693 bytes)
; ======================================================================


cierra_pared:		; La pared que se abre y se cierra, ocho pasos de ocho cuadros
	ld a,(0c2bch)		;2e25   ; FF = en esta sala la pared se cierra
	and a			;2e28
	ret z			;2e29
	ld a,(0c172h)		;2e2a   ; FF = la partida esta parada
	and a			;2e2d
	ld a,(0c2bbh)		;2e2e   ; el paso de la pared que se cierra
	jr z,L_2E39		;2e31
	and a			;2e33
	jr nz,L_2E39		;2e34
	ld (0c2bch),a		;2e36   ; sin partida en marcha se queda abierta, y ya no se mueve
L_2E39:
	inc a			;2e39
	and 03fh		;2e3a
	ld (0c2bbh),a		;2e3c   ; el paso de la pared que se cierra
	and 007h		;2e3f
	ret nz			;2e41   ; cada ocho cuadros
	ld a,(0c2bbh)		;2e42   ; el paso de la pared que se cierra
	srl a		;2e45   ; el paso
	srl a		;2e47
	srl a		;2e49
	and 007h		;2e4b
	ld hl,DATA_t_cierre		;2e4d   ; 0F 1F 3F 7F FF 7F 3F 1F
	call lee_tabla		;2e50   ; lee el que toca
	ld (0c298h),a		;2e53   ; la pared de en medio, mitad derecha
	ld hl,0c295h		;2e56   ; la pared de en medio, mitad izquierda
	ld de,0c2a7h		;2e59   ; la capa de nuevo
	call abre_capa		;2e5c
	call mitad_reflejada		;2e5f
	call pide_banda		;2e62   ; pide pintarla
	call choca_heroe		;2e65   ; ha pillado al heroe?
	ret nc			;2e68
	ld a,(0c2bbh)		;2e69   ; el paso de la pared que se cierra
	and a			;2e6c
	ret z			;2e6d
	cp 020h		;2e6e   ; si se estaba cerrando
	ret nc			;2e70
	neg		;2e71   ; se vuelve a abrir
	add a,040h		;2e73
	ld (0c2bbh),a		;2e75   ; el paso de la pared que se cierra
	ret			;2e78
abre_capa:		; De dos bytes, cinco medios bytes; el borde siempre es pared
	push de			;2e79
	ld a,00fh		;2e7a   ; el borde
	ld (de),a			;2e7c
	inc de			;2e7d
	call dos_medios		;2e7e
	inc hl			;2e81
	inc hl			;2e82
	ld a,(hl)			;2e83
	call dale_la_vuelta		;2e84   ; el otro byte va del reves
	ld hl,0c2bdh		;2e87   ; un byte dado la vuelta
	ld (hl),a			;2e8a
	call dos_medios		;2e8b
	pop de			;2e8e
	ret			;2e8f
dale_la_vuelta:		; Los ocho bits de A, al reves
	push bc			;2e90
	ld c,a			;2e91
	ld b,008h		;2e92
L_2E94:
	srl c		;2e94
	rl a		;2e96
	djnz L_2E94		;2e98
	pop bc			;2e9a
	ret			;2e9b
dos_medios:		; Un byte en dos medios
	xor a			;2e9c
	rld		;2e9d   ; el medio alto
	ld (de),a			;2e9f
	inc de			;2ea0
	rld		;2ea1   ; el medio bajo
	ld (de),a			;2ea3
	inc de			;2ea4
	rld		;2ea5   ; lo deja como estaba
	inc hl			;2ea7
	ret			;2ea8
mitad_reflejada:		; La mitad derecha es la izquierda en un espejo
	push de			;2ea9
	ld hl,00009h		;2eaa   ; el ultimo
	add hl,de			;2ead   ; cinco
	ex de,hl			;2eae
	ld b,005h		;2eaf
L_2EB1:
	ld c,(hl)			;2eb1
	inc hl			;2eb2
	push bc			;2eb3
	ld b,004h		;2eb4
	xor a			;2eb6
L_2EB7:
	srl c		;2eb7   ; del reves
	rl a		;2eb9
	djnz L_2EB7		;2ebb
	pop bc			;2ebd
	ld (de),a			;2ebe
	dec de			;2ebf
	djnz L_2EB1		;2ec0
	pop de			;2ec2
	ret			;2ec3
mitad_maciza:		; La mitad derecha, toda pared: el techo de la primera sala
	push de			;2ec4
	ld hl,00009h		;2ec5
	add hl,de			;2ec8
	ex de,hl			;2ec9
	ld b,005h		;2eca
	ld a,00fh		;2ecc
L_2ECE:
	ld (de),a			;2ece
	dec de			;2ecf
	djnz L_2ECE		;2ed0
	pop de			;2ed2
	ret			;2ed3
mitad_repetida:		; La mitad derecha es igual que la izquierda
	push de			;2ed4
	ld hl,00005h		;2ed5
	add hl,de			;2ed8
	ex de,hl			;2ed9
	ld b,005h		;2eda
L_2EDC:
	ld a,(hl)			;2edc
	inc hl			;2edd
	ld (de),a			;2ede
	inc de			;2edf
	djnz L_2EDC		;2ee0
	pop de			;2ee2
	ret			;2ee3
cierra_izquierda:
	ld a,00fh		;2ee4
	ld (de),a			;2ee6
	ret			;2ee7
cierra_derecha:
	ld hl,00009h		;2ee8
	add hl,de			;2eeb
	ld (hl),00fh		;2eec
	ret			;2eee
abre_lado:		; Quita el borde: desde la sala 10 se pasa de lado
	ld a,(0c281h)		;2eef   ; la sala
	cp 00ah		;2ef2
	jr nc,L_2EFA		;2ef4
	cp (ix+00ah)		;2ef6   ; la ultima sala del nivel
	ret z			;2ef9
L_2EFA:
	ld a,(ix+009h)		;2efa   ; la columna de la pared
	srl a		;2efd
	srl a		;2eff
	ret z			;2f01
	cp 004h		;2f02   ; 0: no hay
	jr c,L_2F09		;2f04
	cp 024h		;2f06
	ret c			;2f08
L_2F09:
	xor a			;2f09   ; abierto
	ld (de),a			;2f0a
	ret			;2f0b
cierra_lado:		; Con la columna en una punta, la pared va en el borde
	ld a,(ix+009h)		;2f0c   ; la pared que se rompe
	srl a		;2f0f
	srl a		;2f11
	ret z			;2f13
	cp 004h		;2f14   ; la izquierda
	jr c,cierra_izquierda		;2f16
	cp 024h		;2f18   ; la derecha
	jr nc,cierra_derecha		;2f1a
	ret			;2f1c
pon_pared:		; Mete o quita la pared que se rompe en la capa de en medio y la pinta
	ld de,0c2a7h		;2f1d   ; la capa de en medio, 40 columnas
	ld a,(0c29bh)		;2f20   ; en que columna
	srl a		;2f23   ; fuera de 4 a 35, no hay
	srl a		;2f25
	cp 004h		;2f27   ; en la punta de la izquierda
	ret c			;2f29
	cp 024h		;2f2a   ; en la de la derecha
	ret nc			;2f2c
	ld c,a			;2f2d   ; la de la izquierda
	ld b,005h		;2f2e   ; la mitad izquierda
	call mira_hecho		;2f30   ; mira si ya esta hecho
	jr z,L_2F3A		;2f33   ; entera
	ld b,004h		;2f35   ; y la de la derecha
	call mira_hecho		;2f37   ; mira si ya esta hecho
L_2F3A:
	push af			;2f3a   ; hasta que no esten rotas las dos, tapan
	call pon_columna		;2f3b   ; la primera columna
	inc c			;2f3e   ; la segunda columna
	pop af			;2f3f
	call pon_columna		;2f40   ; con el mismo resultado
	jp pinta_pared		;2f43   ; y la dibuja
pon_columna:		; Una columna: Z la pone, NZ la quita
	push bc			;2f46
	push af			;2f47
	ld a,c			;2f48
	ld c,010h		;2f49   ; un uno antes del primer bit
	ld h,d			;2f4b   ; la capa
	ld l,e			;2f4c
	ld b,a			;2f4d
	srl a		;2f4e   ; entre cuatro: que medio byte
	srl a		;2f50   ; cuatro por byte
	call lee_tabla		;2f52   ; lee el que toca
	ld a,b			;2f55
	and 003h		;2f56   ; y que bit
	ld b,a			;2f58
	inc b			;2f59   ; uno mas
	ld a,c			;2f5a
L_2F5B:
	rr a		;2f5b   ; el bit
	djnz L_2F5B		;2f5d
	ld b,a			;2f5f   ; el bit de la columna
	cpl			;2f60   ; fuera
	and (hl)			;2f61   ; sin el
	ld c,a			;2f62
	pop af			;2f63
	jr nz,L_2F69		;2f64
	ld a,c			;2f66   ; o dentro
	or b			;2f67   ; con el
	ld c,a			;2f68
L_2F69:
	ld (hl),c			;2f69   ; a la capa
	pop bc			;2f6a
	ret			;2f6b
prepara_sala:		; Todo lo de la sala: capas, cosas y lo que tiene de especial
	call lee_sala		;2f6c   ; los ocho bytes
	ld ix,0c292h		;2f6f   ; los bytes de la sala
	xor a			;2f73   ; nada especial
	ld (0c2bch),a		;2f74   ; FF = en esta sala la pared se cierra
	ld (0c2beh),a		;2f77   ; FF = sala con balsa
	ld (0c2bfh),a		;2f7a   ; FF = sala con tentaculo
	ld (0c2bbh),a		;2f7d   ; el paso de la pared que se cierra
	cpl			;2f80   ; FF
	ld (0c2c0h),a		;2f81   ; FF = abajo hay agua
	ld a,(0c29ch)		;2f84   ; por ahora, con agua
	ld c,a			;2f87
	ld a,(0c281h)		;2f88   ; la sala
	cp c			;2f8b   ; es la del minero?
	jr z,L_2F96		;2f8c   ; la del minero lleva agua o lava
	cp 00ah		;2f8e   ; de la 10 en adelante?
	jr nc,L_2F96		;2f90   ; desde la 10, tambien
	xor a			;2f92
	ld (0c2c0h),a		;2f93   ; las demas, no
L_2F96:
	ld d,(ix+003h)		;2f96   ; la pared de en medio
	ld e,(ix+006h)		;2f99   ; la pared de en medio, otra mitad
	ld hl,0ff7fh		;2f9c   ; toda la banda cerrada menos el centro
	and a			;2f9f
	sbc hl,de		;2fa0   ; la capa de en medio es FF y 7F?
	jr nz,L_2FB4		;2fa2
	ld a,(ix+009h)		;2fa4   ; y que ademas quema
	bit 1,a		;2fa7   ; bit 1: quema
	jr z,L_2FB4		;2fa9
	ld (ix+006h),00fh		;2fab   ; empieza abierta
	ld a,0ffh		;2faf   ; la pared se mueve
	ld (0c2bch),a		;2fb1   ; FF = en esta sala la pared se cierra
L_2FB4:
	ld d,(ix+004h)		;2fb4   ; el suelo
	ld e,(ix+007h)		;2fb7   ; el suelo, otra mitad
	ld hl,0c000h		;2fba   ; el suelo todo agua
	and a			;2fbd
	sbc hl,de		;2fbe   ; el suelo es C0 y 00?
	jr nz,L_2FD5		;2fc0
	ld a,(0c281h)		;2fc2   ; la sala
	cp 00bh		;2fc5   ; salas 11 en adelante
	jr c,L_2FD5		;2fc7   ; desde la sala 11
	ld a,(0c280h)		;2fc9   ; el nivel, de 0 a 19
	cp 008h		;2fcc   ; niveles 9 en adelante
	jr c,L_2FD5		;2fce   ; y el nivel 9
	ld a,0ffh		;2fd0   ; hay balsa
	ld (0c2beh),a		;2fd2   ; FF = sala con balsa
L_2FD5:
	ld hl,0e000h		;2fd5   ; otro suelo
	and a			;2fd8
	sbc hl,de		;2fd9   ; el suelo es E0 y 00?
	jr nz,L_2FF0		;2fdb
	ld a,(0c281h)		;2fdd   ; la sala
	cp 00bh		;2fe0   ; salas 11 en adelante
	jr c,L_2FF0		;2fe2
	ld a,(0c280h)		;2fe4   ; el nivel, de 0 a 19
	cp 00ah		;2fe7   ; niveles 11 en adelante
	jr c,L_2FF0		;2fe9   ; y el nivel 11
	ld a,0ffh		;2feb   ; hay tentaculo
	ld (0c2bfh),a		;2fed   ; FF = sala con tentaculo
L_2FF0:
	call quita_muertos		;2ff0   ; los bichos que ya murieron
	ld de,0c29dh		;2ff3   ; la capa del techo, 40 columnas
	ld hl,0c297h		;2ff6   ; la capa del techo
	call abre_capa		;2ff9   ; cinco medios bytes
	ld a,(0c281h)		;2ffc   ; la sala
	and a			;2fff   ; en la primera sala
	jr nz,L_3007		;3000
	call mitad_maciza		;3002   ; a la derecha, todo pared
	jr L_300A		;3005
L_3007:
	call mitad_reflejada		;3007   ; a la derecha, un espejo
L_300A:
	ld de,0c2a7h		;300a   ; la capa de en medio, 40 columnas
	ld hl,0c295h		;300d   ; la de en medio
	call abre_capa		;3010   ; cinco medios bytes
	ld a,(0c281h)		;3013   ; la sala
	cp 00ah		;3016
	jr c,L_301C		;3018   ; desde la sala 10 no hay borde
	xor a			;301a   ; el borde, abierto
	ld (de),a			;301b
L_301C:
	call abre_lado		;301c   ; el borde, si se puede pasar
	ld a,(ix+009h)		;301f   ; la pared que se rompe
	rr a		;3022   ; bit 0: las dos mitades iguales o en espejo
	jr nc,L_302B		;3024
	call mitad_repetida		;3026   ; iguales
	jr L_302E		;3029
L_302B:
	call mitad_reflejada		;302b   ; en espejo
L_302E:
	call cierra_lado		;302e   ; el borde, si lleva la pared que se rompe
	ld de,0c2b1h		;3031   ; la capa del suelo, 40 columnas
	ld hl,0c296h		;3034   ; la del suelo
	call abre_capa		;3037   ; cinco medios bytes
	call mitad_reflejada		;303a   ; en espejo
	jp coloca_cosas		;303d   ; y las cosas
rompe_pared:		; La dinamita contra la pared: 75 puntos si rompe algo
	call pared_rota		;3040
	jr nz,explosion_sin_puntos		;3043   ; ya estaba rota
	xor a			;3045
	ld (0c2c1h),a		;3046   ; cuantas columnas ha roto la dinamita
	ld a,(0c29bh)		;3049   ; su columna
	srl a		;304c
	srl a		;304e
	cp 004h		;3050
	jr c,explosion_sin_puntos		;3052
	cp 024h		;3054
	jr nc,explosion_sin_puntos		;3056
	sla a		;3058   ; seis puntos por columna
	ld c,a			;305a
	sla a		;305b
	add a,c			;305d   ; el centro de la izquierda
	add a,003h		;305e
	ld c,a			;3060
	call rompe_columna		;3061
	ld a,006h		;3064   ; la derecha, seis mas alla
	add a,c			;3066
	ld c,a			;3067
	call rompe_columna		;3068
	ld a,(0c2c1h)		;306b   ; cuantas columnas ha roto la dinamita
	and a			;306e   ; ha roto algo?
	jr z,explosion_sin_puntos		;306f
	call pon_pared		;3071   ; la quita
	call ha_roto_algo		;3074   ; menos destello
	call pared_rota		;3077
	jr z,explosion_sin_puntos		;307a   ; falta la otra mitad
	ld a,(0c25dh)		;307c   ; la cuenta de la muerte
	and a			;307f
	jr nz,explosion_sin_puntos		;3080   ; el heroe ha muerto: sin puntos
	ld a,018h		;3082   ; "75"
	ld (0c27bh),a		;3084   ; la cuenta del rotulo de la dinamita
	ld de,00075h		;3087   ; 75 puntos
	jp suma_puntos		;308a   ; los puntos
pared_rota:		; NZ si estan rotas las dos columnas
	ld b,005h		;308d
	call mira_hecho		;308f   ; mira si ya esta hecho
	ret z			;3092
	dec b			;3093
	jp mira_hecho		;3094   ; mira si ya esta hecho
rompe_columna:		; La rompe si la dinamita esta a menos de 22 puntos
	ld a,(0c27ah)		;3097   ; la X de la dinamita
	sub c			;309a
	jp p,L_30A0		;309b
	neg		;309e   ; sin signo
L_30A0:
	cp 016h		;30a0   ; 22 puntos
	ret nc			;30a2
	ld hl,0c2c1h		;30a3   ; cuantas columnas ha roto la dinamita
	inc (hl)			;30a6
	ld b,005h		;30a7   ; la izquierda
	call mira_hecho		;30a9   ; mira si ya esta hecho
	jp z,apunta_hecho		;30ac
	dec b			;30af   ; o la derecha
	call mira_hecho		;30b0   ; mira si ya esta hecho
	jp z,apunta_hecho		;30b3
	ret			;30b6
explosion_sin_puntos:		; La cuenta de la explosion
	ld a,00ch		;30b7
	ld (0c27bh),a		;30b9   ; la cuenta del rotulo de la dinamita
	ret			;30bc
quita_muertos:		; A los bichos ya matados les borra la columna
	ld b,003h		;30bd
	call mira_hecho		;30bf   ; mira si ya esta hecho
	jr z,L_30CC		;30c2
	ld a,(ix+000h)		;30c4   ; lo de abajo
	and 003h		;30c7   ; sin columna no hay bicho
	ld (ix+000h),a		;30c9   ; lo de abajo
L_30CC:
	dec b			;30cc
	call mira_hecho		;30cd   ; mira si ya esta hecho
	ret z			;30d0
	ld a,(ix+001h)		;30d1   ; lo de en medio
	and 003h		;30d4   ; el de en medio
	ld (ix+001h),a		;30d6   ; lo de en medio
	ret			;30d9

; ----------------------------------------------------------------------
; DATOS r_marcador_1: Comprimido: cifras, LEVEL, POWER, PRO y los iconos
;   0x30da..0x319d  (195 bytes)
DATA_r_marcador_1:
	defb 010h,000h,001h,03ch,006h,066h,001h,03ch,082h,018h,038h,005h,018h,002h,03ch,0bfh	; 30da  ...<.f.<..8...<.
	defb 046h,006h,006h,03ch,060h,060h,07eh,03ch,046h,006h,00ch,00ch,006h,046h,03ch,00ch	; 30ea  F..<``~<F....F<.
	defb 01ch,02ch,04ch,07eh,00ch,00ch,00ch,07eh,060h,060h,07ch,006h,006h,046h,07ch,03ch	; 30fa  .,L~...~``|..F|<
	defb 062h,060h,07ch,066h,066h,066h,03ch,07eh,042h,006h,00ch,018h,018h,018h,018h,03ch	; 310a  b`|fff<~B......<
	defb 066h,066h,03ch,03ch,066h,066h,03ch,03ch,066h,066h,066h,03eh,006h,046h,03ch,001h	; 311a  ff<<ff<<fff>.F<.
	defb 0ffh,004h,0e7h,083h,0ffh,0e7h,0ffh,0a0h,0c7h,0c7h,0c6h,0c7h,0c7h,0c6h,0f7h,0f7h	; 312a  ................
	defb 0b6h,0b6h,036h,036h,036h,01ch,09ch,088h,0f6h,0f6h,0c6h,0e6h,0e6h,0c6h,0f7h,0f7h	; 313a  ..666...........
	defb 030h,030h,030h,000h,000h,030h,0b0h,0b0h,085h,0eeh,0aah,0eah,08ah,08eh,003h,000h	; 314a  000..0..........
	defb 085h,085h,0a5h,0fdh,0cdh,085h,003h,000h,085h,0dch,014h,098h,014h,0d4h,003h,000h	; 315a  ................
	defb 098h,0e7h,0f7h,0d6h,0d6h,0f7h,0e7h,0c6h,0c6h,08eh,0dbh,0dbh,0dbh,09bh,09bh,0dbh	; 316a  ................
	defb 0ceh,070h,020h,02ch,02ch,028h,034h,014h,014h,002h,008h,083h,018h,010h,010h,003h	; 317a  .p ,,(4.........
	defb 000h,088h,000h,000h,008h,01ch,00ch,008h,008h,01ch,005h,01ch,013h,000h,005h,0ffh	; 318a  ................
	defb 003h,000h,000h	; 319a

; ----------------------------------------------------------------------
; DATOS r_marcador_2: Comprimido: ACTIVISION y el principio del abecedario
;   0x319d..0x3234  (151 bytes)
DATA_r_marcador_2:
	defb 007h,0ffh,001h,000h,0a7h,0ffh,0feh,0fch,0f9h,0f0h,0e7h,0cfh,000h,0bfh,084h,0b5h	; 319d  ................
	defb 0a5h,0a5h,0a5h,0b5h,000h,0c3h,046h,04ch,05ah,072h,062h,042h,000h,0f8h,000h,0ebh	; 31ad  ......FLZrbB....
	defb 08ah,0eah,02ah,0ebh,000h,000h,000h,0a4h,0b4h,0bch,0ach,0a4h,00ah,000h,0e7h,018h	; 31bd  ..*.............
	defb 03ch,066h,066h,07eh,066h,000h,000h,07ch,066h,07ch,066h,066h,07ch,000h,000h,03ch	; 31cd  <ff~f..|f|ff|..<
	defb 066h,060h,060h,066h,03ch,000h,000h,078h,06ch,066h,066h,06ch,078h,000h,000h,07eh	; 31dd  f``f<..xlfflx..~
	defb 060h,07ch,060h,060h,07eh,000h,000h,07eh,060h,07ch,060h,060h,060h,000h,000h,03eh	; 31ed  `|``~..~`|```..>
	defb 060h,060h,06eh,066h,03eh,000h,000h,066h,066h,07eh,066h,066h,066h,000h,000h,07eh	; 31fd  ``nf>..ff~fff..~
	defb 018h,018h,018h,018h,07eh,000h,000h,006h,006h,006h,006h,066h,03ch,000h,000h,066h	; 320d  ....~......f<..f
	defb 06ch,078h,078h,06ch,066h,000h,000h,060h,060h,060h,060h,060h,070h,000h,000h,063h	; 321d  lxxlf..`````p..c
	defb 077h,07fh,06bh,063h,063h,000h,000h	; 322d

; ----------------------------------------------------------------------
; DATOS r_marcador_3: Comprimido: el resto del abecedario
;   0x3234..0x32d8  (164 bytes)
DATA_r_marcador_3:
	defb 0e7h,000h,066h,076h,07eh,07eh,06eh,066h,000h,000h,03ch,066h,066h,066h,066h,03ch	; 3234  ..fv~~nf..<ffff<
	defb 000h,000h,07ch,066h,066h,07ch,060h,060h,000h,000h,03ch,066h,066h,066h,06ch,036h	; 3244  ..|ff|``..<fffl6
	defb 000h,000h,07ch,066h,066h,07ch,06ch,066h,000h,000h,03ch,060h,03ch,006h,006h,03ch	; 3254  ..|ff|lf..<`<..<
	defb 000h,000h,07eh,018h,018h,018h,018h,018h,000h,000h,066h,066h,066h,066h,066h,07eh	; 3264  ..~.......fffff~
	defb 000h,000h,066h,066h,066h,066h,03ch,018h,000h,000h,063h,063h,06bh,07fh,077h,063h	; 3274  ..ffff<...cck.wc
	defb 000h,000h,066h,066h,03ch,03ch,066h,066h,000h,000h,066h,066h,03ch,018h,018h,018h	; 3284  ..ff<<ff..ff<...
	defb 000h,000h,07eh,00ch,018h,030h,060h,07eh,00eh,000h,0b2h,018h,018h,000h,074h,026h	; 3294  ..~..0`~......t&
	defb 027h,025h,024h,000h,000h,000h,040h,0c0h,0c0h,040h,040h,000h,000h,000h,000h,018h	; 32a4  '%$...@..@@.....
	defb 038h,018h,018h,018h,07eh,000h,000h,03ch,066h,03eh,006h,00ch,038h,000h,000h,03ch	; 32b4  8...~..<f>..8..<
	defb 066h,03ch,066h,066h,03ch,000h,000h,00ch,01ch,03ch,06ch,07eh,00ch,005h,000h,008h	; 32c4  f<ff<....<l~....
	defb 0ffh,004h,000h,000h	; 32d4

; ----------------------------------------------------------------------
; DATOS r_color_marcador_1: Comprimido: los colores de esos caracteres
;   0x32d8..0x3301  (41 bytes)
DATA_r_color_marcador_1:
	defb 010h,001h,078h,0f1h,018h,0f1h,010h,0b1h,002h,0a1h,002h,081h,004h,051h,005h,0f1h	; 32d8  ..x..........Q..
	defb 003h,001h,002h,001h,005h,0a1h,001h,061h,005h,061h,003h,001h,005h,0a6h,003h,001h	; 32e8  .......a.a......
	defb 005h,0a6h,003h,001h,005h,0a6h,003h,001h,000h	; 32f8  .........

; ----------------------------------------------------------------------
; DATOS r_color_marcador_2: Comprimido: los siguientes
;   0x3301..0x3319  (24 bytes)
DATA_r_color_marcador_2:
	defb 090h,061h,061h,0b1h,0a1h,0c1h,0c1h,041h,011h,06fh,06fh,0bfh,0afh,0cfh,0cfh,04fh	; 3301  .aa....A.oo....O
	defb 011h,020h,0f1h,008h,00eh,068h,0f1h,000h	; 3311  . ...h..

; ----------------------------------------------------------------------
; DATOS r_color_marcador_3: Comprimido: y los del abecedario
;   0x3319..0x3320  (7 bytes)
DATA_r_color_marcador_3:
	defb 068h,0f1h,040h,0f1h,010h,0e1h,000h	; 3319

; ----------------------------------------------------------------------
; DATOS r_panel: Comprimido: las siete filas del panel
;   0x3320..0x3352  (50 bytes)
DATA_r_panel:
	defb 007h,046h,012h,000h,007h,046h,007h,023h,001h,000h,083h,011h,012h,013h,00dh,000h	; 3320  .F...F.#........
	defb 001h,000h,00eh,023h,012h,000h,00eh,023h,012h,000h,00eh,023h,001h,000h,084h,00dh	; 3330  ...#...#...#....
	defb 00eh,00fh,010h,00ch,000h,001h,000h,007h,023h,007h,047h,012h,000h,007h,047h,020h	; 3340  ........#.G...G 
	defb 000h,000h	; 3350

; ----------------------------------------------------------------------
; DATOS r_activision: Comprimido: la ultima fila, con "ACTIVISION"
;   0x3352..0x335f  (13 bytes)
DATA_r_activision:
	defb 00ch,000h,004h,01dh,085h,01eh,01fh,020h,021h,022h,00bh,000h,000h	; 3352  ....... !"...

; ----------------------------------------------------------------------
; DATOS g_ola: Las olas: cuatro caracteres; los dos bytes ultimos no se usan
;   0x335f..0x3365  (6 bytes)
DATA_g_ola:
	defb 000h,0ffh,0f0h,00fh	; 335f
	defb 0ffh,0ffh	; 3363

; ----------------------------------------------------------------------
; DATOS g_aspas: Las aspas de la helice, cuatro pasos a la derecha y cuatro a
;   la izquierda: los dos bytes de una fila
;   0x3365..0x3375  (16 bytes)
DATA_g_aspas:
	defw 03e00h,07f00h,03e00h,01c00h	; 3365
	defw 0007ch,000feh,0007ch,00038h	; 336d  -> 0x007c 0x00fe 0x007c interrupcion_z80

; ----------------------------------------------------------------------
; DATOS t_sprites_heroe: Dibujo y color de los cuatro sprites del heroe:
;   amarillo oscuro, rojo oscuro, azul y blanco
;   0x3375..0x337d  (8 bytes)
DATA_t_sprites_heroe:
	defb 000h,00ah	; 3375
	defb 004h,006h	; 3377
	defb 008h,004h	; 3379
	defb 00ch,00fh	; 337b

; ----------------------------------------------------------------------
; DATOS s_balsa: Comprimido: la balsa
;   0x337d..0x3388  (11 bytes)
DATA_s_balsa:
	defb 082h,01fh,01fh,00eh,000h,082h,0f8h,0f8h,00eh,000h,000h	; 337d  ...........

; ----------------------------------------------------------------------
; DATOS s_tentaculo_1: Comprimido: el tentaculo, asomando
;   0x3388..0x3399  (17 bytes)
DATA_s_tentaculo_1:
	defb 00bh,000h,085h,003h,00fh,01ch,01ch,01ch,00bh,000h,085h,0e0h,0f8h,01ch,00ch,018h	; 3388  ................
	defb 000h	; 3398

; ----------------------------------------------------------------------
; DATOS s_tentaculo_2: Comprimido: el tentaculo
;   0x3399..0x33ae  (21 bytes)
DATA_s_tentaculo_2:
	defb 009h,000h,087h,003h,007h,00eh,01ch,01ch,01ch,01eh,009h,000h,087h,0e0h,0f8h,01ch	; 3399  ................
	defb 00ch,01ch,018h,070h,000h	; 33a9

; ----------------------------------------------------------------------
; DATOS s_tentaculo_3: Comprimido: el tentaculo
;   0x33ae..0x33c7  (25 bytes)
DATA_s_tentaculo_3:
	defb 006h,000h,087h,001h,007h,00eh,01ch,01ch,01ch,01eh,003h,00eh,006h,000h,087h,0f0h	; 33ae  ................
	defb 0f8h,018h,01ch,00ch,098h,070h,003h,000h,000h	; 33be  .....p...

; ----------------------------------------------------------------------
; DATOS s_tentaculo_4: Comprimido: el tentaculo
;   0x33c7..0x33e3  (28 bytes)
DATA_s_tentaculo_4:
	defb 005h,000h,088h,001h,007h,00eh,01ch,01dh,01dh,01ch,01eh,003h,00eh,005h,000h,08bh	; 33c7  ................
	defb 0e0h,0b0h,018h,088h,008h,018h,0f0h,000h,000h,000h,070h,000h	; 33d7  ..........p.

; ----------------------------------------------------------------------
; DATOS s_tentaculo_5: Comprimido: el tentaculo, fuera del todo
;   0x33e3..0x3405  (34 bytes)
DATA_s_tentaculo_5:
	defb 0a0h,000h,000h,000h,001h,007h,00eh,01dh,01dh,01dh,01ch,01eh,00eh,00eh,01eh,01ch	; 33e3  ................
	defb 03dh,000h,000h,000h,0e0h,010h,0c8h,028h,008h,018h,0e0h,000h,000h,000h,070h,0fch	; 33f3  =......(......p.
	defb 0feh,000h	; 3403

; ----------------------------------------------------------------------
; DATOS s_cuerpo_der: Comprimido: el cuerpo del heroe a la derecha, tres
;   dibujos
;   0x3405..0x3428  (35 bytes)
DATA_s_cuerpo_der:
	defb 008h,000h,008h,008h,018h,000h,008h,008h,00bh,000h,085h,078h,0c0h,0c0h,0f8h,070h	; 3405  ...........x...p
	defb 086h,01dh,01bh,01bh,01eh,006h,007h,00ah,000h,086h,0e0h,078h,078h,0f8h,018h,0e8h	; 3415  ...........xx...
	defb 00ah,000h,000h	; 3425

; ----------------------------------------------------------------------
; DATOS s_cuerpo_izq: Comprimido: a la izquierda
;   0x3428..0x344b  (35 bytes)
DATA_s_cuerpo_izq:
	defb 018h,000h,008h,010h,00bh,000h,085h,01eh,003h,003h,01fh,00eh,008h,000h,008h,010h	; 3428  ................
	defb 086h,007h,01eh,01eh,01fh,018h,017h,00ah,000h,086h,0b8h,0d8h,0d8h,078h,060h,0e0h	; 3438  .............x`.
	defb 00ah,000h,000h	; 3448

; ----------------------------------------------------------------------
; DATOS s_vuela_der: Comprimido: las piernas volando, a la derecha
;   0x344b..0x345e  (19 bytes)
DATA_s_vuela_der:
	defb 006h,000h,001h,001h,004h,000h,005h,001h,005h,000h,001h,010h,003h,0e0h,004h,0c0h	; 344b  ................
	defb 003h,080h,000h	; 345b

; ----------------------------------------------------------------------
; DATOS s_vuela_izq: Comprimido: a la izquierda
;   0x345e..0x3471  (19 bytes)
DATA_s_vuela_izq:
	defb 005h,000h,001h,008h,003h,007h,004h,003h,003h,001h,006h,000h,001h,080h,004h,000h	; 345e  ................
	defb 005h,080h,000h	; 346e

; ----------------------------------------------------------------------
; DATOS s_pie_der: Comprimido: las piernas quietas, a la derecha
;   0x3471..0x347e  (13 bytes)
DATA_s_pie_der:
	defb 006h,000h,001h,001h,00eh,000h,001h,010h,009h,0e0h,001h,0f0h,000h	; 3471  .............

; ----------------------------------------------------------------------
; DATOS s_pie_izq: Comprimido: a la izquierda
;   0x347e..0x348d  (15 bytes)
DATA_s_pie_izq:
	defb 005h,000h,001h,008h,009h,007h,001h,00fh,006h,000h,001h,080h,009h,000h,000h	; 347e  ...............

; ----------------------------------------------------------------------
; DATOS s_anda_der_2: Comprimido: andando a la derecha
;   0x348d..0x34a7  (26 bytes)
DATA_s_anda_der_2:
	defb 006h,000h,088h,001h,001h,001h,000h,000h,003h,003h,002h,007h,000h,08bh,010h,0e0h	; 348d  ................
	defb 0c0h,0e0h,0e0h,0f0h,0e0h,0c0h,0c0h,0c0h,0e0h,000h	; 349d  ..........

; ----------------------------------------------------------------------
; DATOS s_anda_der_3: Comprimido: andando a la derecha
;   0x34a7..0x34bf  (24 bytes)
DATA_s_anda_der_3:
	defb 006h,000h,006h,001h,084h,003h,003h,003h,001h,005h,000h,08bh,010h,0e0h,0e0h,0f0h	; 34a7  ................
	defb 0f8h,0b8h,018h,018h,01ch,000h,000h,000h	; 34b7  ........

; ----------------------------------------------------------------------
; DATOS s_anda_der_4: Comprimido: andando a la derecha. Da 30 bytes y no 32
;   como los demas, y el cero de 0x34D8 no lo lee nadie
;   0x34bf..0x34d9  (26 bytes)
DATA_s_anda_der_4:
	defb 006h,000h,089h,001h,001h,001h,003h,007h,00ch,018h,010h,010h,006h,000h,089h,010h	; 34bf  ................
	defb 0e0h,0e0h,0f0h,0b8h,018h,018h,01ch,002h,000h,000h	; 34cf  ..........

; ----------------------------------------------------------------------
; DATOS s_anda_der_5: Comprimido: andando a la derecha
;   0x34d9..0x34ee  (21 bytes)
DATA_s_anda_der_5:
	defb 006h,000h,086h,001h,001h,009h,01dh,027h,003h,009h,000h,086h,010h,0e0h,0f8h,0f8h	; 34d9  .......'........
	defb 098h,09ch,005h,000h,000h	; 34e9

; ----------------------------------------------------------------------
; DATOS s_anda_der_1: Comprimido: andando a la derecha
;   0x34ee..0x3505  (23 bytes)
DATA_s_anda_der_1:
	defb 006h,000h,005h,001h,083h,00fh,00eh,008h,007h,000h,08bh,010h,0e0h,0c0h,0e0h,0e0h	; 34ee  ................
	defb 0b0h,0b0h,030h,01ch,010h,000h,000h	; 34fe

; ----------------------------------------------------------------------
; DATOS s_anda_izq_2: Comprimido: andando a la izquierda
;   0x3505..0x3520  (27 bytes)
DATA_s_anda_izq_2:
	defb 005h,000h,08bh,008h,007h,003h,007h,007h,00fh,007h,003h,003h,003h,007h,006h,000h	; 3505  ................
	defb 003h,080h,087h,000h,000h,0c0h,0c0h,040h,000h,000h,000h	; 3515  .......@...

; ----------------------------------------------------------------------
; DATOS s_anda_izq_3: Comprimido: andando a la izquierda
;   0x3520..0x3536  (22 bytes)
DATA_s_anda_izq_3:
	defb 005h,000h,089h,008h,007h,007h,00fh,018h,01dh,018h,018h,038h,008h,000h,006h,080h	; 3520  ...........8....
	defb 084h,0c0h,0c0h,0c0h,080h,000h	; 3530

; ----------------------------------------------------------------------
; DATOS s_anda_izq_4: Comprimido: andando a la izquierda
;   0x3536..0x354e  (24 bytes)
DATA_s_anda_izq_4:
	defb 005h,000h,088h,008h,007h,007h,00fh,01dh,018h,018h,038h,009h,000h,003h,080h,087h	; 3536  ..........8.....
	defb 0c0h,0e0h,030h,018h,008h,008h,000h,000h	; 3546  ..0.....

; ----------------------------------------------------------------------
; DATOS s_anda_izq_5: Comprimido: andando a la izquierda
;   0x354e..0x3563  (21 bytes)
DATA_s_anda_izq_5:
	defb 005h,000h,086h,008h,007h,01fh,01fh,019h,039h,00bh,000h,086h,080h,080h,090h,0b8h	; 354e  ........9.......
	defb 0e4h,0c0h,004h,000h,000h	; 355e

; ----------------------------------------------------------------------
; DATOS s_anda_izq_1: Comprimido: andando a la izquierda
;   0x3563..0x357b  (24 bytes)
DATA_s_anda_izq_1:
	defb 005h,000h,08ah,008h,007h,003h,007h,007h,00dh,00dh,00ch,038h,008h,007h,000h,005h	; 3563  ...........8....
	defb 080h,085h,0f0h,070h,010h,000h,000h,000h	; 3573  ...p....

; ----------------------------------------------------------------------
; DATOS s_muerto: Comprimido: el heroe muerto, cuatro dibujos
;   0x357b..0x35c9  (78 bytes)
DATA_s_muerto:
	defb 008h,000h,001h,001h,00fh,000h,084h,0fch,020h,020h,030h,004h,010h,00bh,000h,085h	; 357b  ........  0.....
	defb 003h,004h,004h,007h,003h,00bh,000h,085h,080h,040h,040h,0c0h,080h,088h,003h,00fh	; 358b  .........@@.....
	defb 01dh,01ch,01dh,017h,010h,010h,008h,000h,088h,098h,0e8h,070h,070h,070h,0d0h,010h	; 359b  ...........ppp..
	defb 010h,00ah,000h,087h,002h,003h,002h,000h,007h,006h,016h,006h,006h,001h,00eh,089h	; 35ab  ................
	defb 000h,000h,080h,080h,080h,000h,0c0h,0c0h,0d0h,006h,0c0h,001h,0e0h,000h	; 35bb  ..............

; ----------------------------------------------------------------------
; DATOS s_aranya_1: Comprimido: la aranya y su hilo
;   0x35c9..0x35df  (22 bytes)
DATA_s_aranya_1:
	defb 006h,004h,020h,000h,086h,06eh,0b5h,0dfh,0ceh,0c0h,040h,00ah,000h,087h,0c0h,0a0h	; 35c9  .. ..n....@.....
	defb 060h,060h,060h,040h,000h,000h	; 35d9

; ----------------------------------------------------------------------
; DATOS s_aranya_2: Comprimido: la aranya y su hilo
;   0x35df..0x35f4  (21 bytes)
DATA_s_aranya_2:
	defb 007h,004h,020h,000h,086h,06eh,0b5h,0dfh,0ceh,0c0h,040h,00ah,000h,086h,0c0h,0a0h	; 35df  .. ..n....@.....
	defb 060h,060h,060h,040h,000h	; 35ef

; ----------------------------------------------------------------------
; DATOS s_murcielago_1: Comprimido: el murcielago
;   0x35f4..0x360a  (22 bytes)
DATA_s_murcielago_1:
	defb 089h,000h,000h,04dh,062h,078h,03dh,03fh,01fh,007h,009h,000h,086h,090h,030h,0f0h	; 35f4  ...Mbx=?......0.
	defb 0e0h,0e0h,0c0h,005h,000h,000h	; 3604

; ----------------------------------------------------------------------
; DATOS s_murcielago_2: Comprimido: el murcielago
;   0x360a..0x3623  (25 bytes)
DATA_s_murcielago_2:
	defb 004h,000h,089h,00dh,002h,007h,00fh,01fh,03ah,030h,010h,008h,007h,000h,089h,080h	; 360a  ........:0......
	defb 000h,000h,080h,0c0h,0e0h,060h,040h,080h,000h	; 361a  .....`@..

; ----------------------------------------------------------------------
; DATOS s_polilla_1: Comprimido: las alas de la polilla
;   0x3623..0x3645  (34 bytes)
DATA_s_polilla_1:
	defb 0a0h,000h,000h,080h,0e0h,039h,009h,000h,000h,000h,009h,039h,0e0h,080h,000h,000h	; 3623  .....9.....9....
	defb 000h,000h,000h,010h,070h,0c0h,000h,000h,000h,000h,000h,0c0h,070h,010h,000h,000h	; 3633  ....p.......p...
	defb 000h,000h	; 3643

; ----------------------------------------------------------------------
; DATOS s_polilla_2: Comprimido: las alas
;   0x3645..0x3667  (34 bytes)
DATA_s_polilla_2:
	defb 0a0h,000h,040h,030h,019h,009h,009h,000h,000h,000h,009h,009h,019h,030h,040h,000h	; 3645  ..@0.........0@.
	defb 000h,000h,020h,0c0h,080h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,020h,000h	; 3655  .. ........... .
	defb 000h,000h	; 3665

; ----------------------------------------------------------------------
; DATOS s_polilla_3: Comprimido: las alas
;   0x3667..0x3679  (18 bytes)
DATA_s_polilla_3:
	defb 08eh,000h,006h,00fh,00fh,009h,009h,000h,000h,000h,009h,009h,00fh,00fh,006h,012h	; 3667  ................
	defb 000h,000h	; 3677

; ----------------------------------------------------------------------
; DATOS s_polilla_4: Comprimido: las alas
;   0x3679..0x3693  (26 bytes)
DATA_s_polilla_4:
	defb 08eh,000h,010h,010h,019h,009h,009h,000h,000h,000h,009h,009h,019h,010h,010h,003h	; 3679  ................
	defb 000h,003h,080h,007h,000h,003h,080h,002h,000h,000h	; 3689  ..........

; ----------------------------------------------------------------------
; DATOS s_polilla: Comprimido: el cuerpo de la polilla
;   0x3693..0x36a2  (15 bytes)
DATA_s_polilla:
	defb 006h,000h,083h,01fh,03fh,01fh,00dh,000h,083h,080h,0c0h,080h,007h,000h,000h	; 3693  ....?..........

; ----------------------------------------------------------------------
; DATOS s_tapa: Comprimido: lo que tapa a la serpiente
;   0x36a2..0x36b5  (19 bytes)
DATA_s_tapa:
	defb 087h,003h,07fh,0ffh,0ffh,0ffh,07fh,003h,009h,000h,087h,0e0h,0f0h,0f0h,0e0h,0c0h	; 36a2  ................
	defb 0c0h,0e0h,000h	; 36b2

; ----------------------------------------------------------------------
; DATOS s_serpiente_1: Comprimido: la serpiente
;   0x36b5..0x36c7  (18 bytes)
DATA_s_serpiente_1:
	defb 086h,001h,003h,0ffh,0feh,0ffh,001h,00ah,000h,087h,0e0h,030h,0f0h,010h,000h,0a0h	; 36b5  ...........0....
	defb 0c0h,000h	; 36c5

; ----------------------------------------------------------------------
; DATOS s_serpiente_2: Comprimido: la serpiente
;   0x36c7..0x36d8  (17 bytes)
DATA_s_serpiente_2:
	defb 085h,001h,003h,0ffh,0ffh,0ffh,00bh,000h,087h,0e0h,030h,0f0h,010h,020h,0e0h,000h	; 36c7  ..........0.. ..
	defb 000h	; 36d7

; ----------------------------------------------------------------------
; DATOS s_lampara: Comprimido: la lampara, dos dibujos
;   0x36d8..0x36f7  (31 bytes)
DATA_s_lampara:
	defb 086h,001h,003h,007h,00fh,000h,00fh,00ah,000h,086h,0f0h,080h,0c0h,0e0h,000h,0e0h	; 36d8  ................
	defb 00eh,000h,084h,007h,000h,007h,003h,00ch,000h,084h,0c0h,000h,0c0h,080h,000h	; 36e8  ...............

; ----------------------------------------------------------------------
; DATOS s_50: Comprimido: las cifras del 50
;   0x36f7..0x3709  (18 bytes)
DATA_s_50:
	defb 004h,000h,086h,07ch,061h,07dh,00dh,00dh,078h,00ah,000h,001h,0e0h,004h,0b0h,001h	; 36f7  ...|a}..x.......
	defb 0e0h,000h	; 3707

; ----------------------------------------------------------------------
; DATOS s_50_fondo: Comprimido: su fondo
;   0x3709..0x371c  (19 bytes)
DATA_s_50_fondo:
	defb 003h,000h,001h,07fh,006h,0ffh,001h,07fh,008h,000h,001h,0f0h,006h,0f8h,001h,0f0h	; 3709  ................
	defb 005h,000h,000h	; 3719

; ----------------------------------------------------------------------
; DATOS s_75: Comprimido: las cifras del 75
;   0x371c..0x3730  (20 bytes)
DATA_s_75:
	defb 087h,000h,07dh,00dh,019h,030h,030h,031h,00ah,000h,086h,0f0h,000h,0e0h,030h,030h	; 371c  ..}..001......00
	defb 0e0h,003h,000h,000h	; 372c

; ----------------------------------------------------------------------
; DATOS s_75_fondo: Comprimido: su fondo
;   0x3730..0x3741  (17 bytes)
DATA_s_75_fondo:
	defb 001h,07fh,006h,0ffh,001h,07fh,008h,000h,001h,0f0h,006h,0f8h,001h,0f0h,008h,000h	; 3730  ................
	defb 000h	; 3740

; ----------------------------------------------------------------------
; DATOS s_dinamita: Comprimido: el cartucho
;   0x3741..0x374c  (11 bytes)
DATA_s_dinamita:
	defb 006h,000h,007h,003h,009h,000h,007h,0e0h,003h,000h,000h	; 3741  ...........

; ----------------------------------------------------------------------
; DATOS s_mecha_1: Comprimido: la chispa
;   0x374c..0x3759  (13 bytes)
DATA_s_mecha_1:
	defb 082h,000h,003h,010h,000h,084h,060h,0e0h,080h,080h,003h,000h,000h	; 374c  ......`......

; ----------------------------------------------------------------------
; DATOS s_mecha_2: Comprimido: la chispa
;   0x3759..0x3768  (15 bytes)
DATA_s_mecha_2:
	defb 083h,000h,000h,003h,00eh,000h,085h,080h,080h,0c0h,080h,080h,003h,000h,000h	; 3759  ...............

; ----------------------------------------------------------------------
; DATOS s_mecha_3: Comprimido: la chispa
;   0x3768..0x3778  (16 bytes)
DATA_s_mecha_3:
	defb 084h,000h,000h,003h,003h,00dh,000h,085h,060h,000h,080h,080h,080h,003h,000h,000h	; 3768  ........`.......

; ----------------------------------------------------------------------
; DATOS s_explosion_1: Comprimido: la explosion
;   0x3778..0x378f  (23 bytes)
DATA_s_explosion_1:
	defb 004h,000h,087h,001h,003h,003h,001h,003h,003h,001h,009h,000h,087h,0c0h,0e0h,0e0h	; 3778  ................
	defb 0c0h,0e0h,0e0h,0c0h,005h,000h,000h	; 3788

; ----------------------------------------------------------------------
; DATOS s_explosion_2: Comprimido: la explosion
;   0x378f..0x37ae  (31 bytes)
DATA_s_explosion_2:
	defb 08dh,000h,000h,009h,001h,003h,003h,021h,001h,00fh,007h,001h,001h,008h,005h,000h	; 378f  .......!........
	defb 08bh,088h,0c0h,0e0h,0e0h,0f4h,0c0h,0e0h,0f8h,0c0h,0e0h,0c8h,003h,000h,000h	; 379f  ...............

; ----------------------------------------------------------------------
; DATOS s_explosion_3: Comprimido: la explosion
;   0x37ae..0x37ce  (32 bytes)
DATA_s_explosion_3:
	defb 08dh,000h,000h,031h,00ch,00fh,007h,001h,037h,007h,00fh,00dh,030h,006h,004h,000h	; 37ae  ...1....7...0...
	defb 08ch,030h,006h,0d8h,0f8h,0f0h,0f6h,0c0h,0e0h,0f8h,0c6h,0c0h,018h,003h,000h,000h	; 37be  .0..............

; ----------------------------------------------------------------------
; DATOS t_primera_sala: La primera sala de cada nivel en los planos de 256
;   0x37ce..0x37e2  (20 bytes)
DATA_t_primera_sala:
	defb 000h,002h,006h,00ch,014h,01ch,026h,032h,040h,050h,060h,070h,080h,090h,0a0h,0b0h,0c0h,0d0h,0e0h,0f0h	; 37ce  ......&2@P`p........

; ----------------------------------------------------------------------
; DATOS t_ultima_sala: La ultima sala de cada nivel, la del minero
;   0x37e2..0x37f6  (20 bytes)
DATA_t_ultima_sala:
	defb 001h,003h,005h,007h,007h,009h,00bh,00dh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh,00fh	; 37e2  ....................

; ----------------------------------------------------------------------
; DATOS salas_0: Un byte por sala, las 256: lo de abajo: bits 0-1 que bicho,
;   2-7 su columna
;   0x37f6..0x38f6  (256 bytes)
DATA_salas_0:
	defb 093h,093h,093h,093h,050h,093h,093h,046h,093h,028h,093h,093h,093h,093h,04ch,018h	; 37f6  ....P..F.(....L.
	defb 040h,04ch,051h,093h,093h,093h,05eh,093h,07bh,093h,071h,093h,093h,01ah,050h,060h	; 3806  @LQ...^.{.q...P`
	defb 093h,03ch,018h,068h,093h,093h,093h,044h,093h,093h,013h,072h,019h,050h,068h,078h	; 3816  .<.h...D...r.Phx
	defb 048h,093h,093h,050h,050h,068h,01bh,093h,093h,093h,063h,093h,093h,036h,053h,093h	; 3826  H..PPh....c..6S.
	defb 093h,07ch,038h,03dh,093h,03ah,093h,018h,093h,02ah,04eh,03eh,053h,052h,093h,093h	; 3836  .|8=.:...*N>SR..
	defb 093h,019h,093h,01dh,093h,028h,081h,02eh,02eh,02eh,026h,03eh,053h,093h,02ah,093h	; 3846  .....(....&>S.*.
	defb 093h,038h,085h,050h,014h,015h,036h,041h,04dh,065h,093h,06dh,03ch,064h,020h,093h	; 3856  .8.P..6AMe.m<d .
	defb 093h,07dh,093h,029h,043h,028h,05ah,093h,036h,052h,05dh,057h,093h,064h,03ch,032h	; 3866  .}.)C(Z.6R]W.d<2
	defb 093h,06ch,093h,093h,093h,088h,093h,051h,06dh,093h,03dh,062h,04ch,05eh,065h,03eh	; 3876  .l.....Qm.=bL^e>
	defb 093h,093h,043h,093h,043h,032h,093h,093h,025h,093h,016h,05eh,044h,053h,042h,05ch	; 3886  ..C.C2..%..^DSB\
	defb 093h,093h,040h,093h,042h,093h,06bh,093h,093h,093h,02ah,053h,05bh,03ch,093h,031h	; 3896  ..@.B.k...*S[<.1
	defb 093h,093h,032h,04ch,07fh,036h,042h,060h,061h,061h,04dh,05ch,01eh,04ch,054h,093h	; 38a6  ..2L.6B`aaM\.LT.
	defb 093h,081h,021h,052h,04ah,093h,019h,093h,05eh,040h,013h,02eh,065h,053h,02ch,070h	; 38b6  ..!RJ...^@..eS,p
	defb 093h,019h,06bh,051h,013h,093h,026h,093h,093h,031h,093h,05eh,04ch,035h,046h,093h	; 38c6  ..kQ..&..1.^L5F.
	defb 093h,093h,03eh,076h,089h,093h,040h,031h,02eh,035h,074h,02eh,04ch,064h,093h,069h	; 38d6  ..>v..@1.5t.Ld.i
	defb 093h,080h,062h,028h,03ah,02eh,070h,06ah,062h,070h,04eh,04ch,070h,066h,06ah,093h	; 38e6  ..b(:.pjbpNLpfj.

; ----------------------------------------------------------------------
; DATOS salas_1: Un byte por sala, las 256: el bicho de en medio
;   0x38f6..0x39f6  (256 bytes)
DATA_salas_1:
	defb 093h,030h,093h,03ch,039h,06dh,093h,02ch,030h,069h,042h,02ah,093h,07ch,079h,06bh	; 38f6  .0.<9m.,0iB*.|yk
	defb 042h,06ch,084h,053h,093h,016h,04ch,04ch,016h,04ch,028h,04eh,093h,061h,049h,022h	; 3906  Bl.S..LL.L(N.aI"
	defb 056h,071h,081h,041h,01eh,034h,093h,034h,059h,02bh,022h,03ch,080h,017h,068h,04ch	; 3916  Vq.A.4.4Y+"<..hL
	defb 081h,04dh,093h,03ch,093h,01ah,093h,04ch,070h,05bh,01dh,093h,04ch,063h,028h,04ch	; 3926  .M.<...Lp[..Lc(L
	defb 093h,01dh,093h,093h,093h,093h,05ch,093h,041h,054h,080h,093h,070h,070h,084h,04ch	; 3936  ......\.AT..pp.L
	defb 093h,02eh,06ah,02eh,073h,06fh,042h,018h,093h,059h,011h,02eh,03dh,093h,02eh,03eh	; 3946  ..j.soB..Y..=..>
	defb 093h,093h,02ah,016h,072h,032h,04ch,093h,05ch,093h,03ch,05eh,07ch,05eh,079h,02eh	; 3956  ..*.r2L.\.<^|^y.
	defb 093h,024h,04ch,070h,046h,059h,093h,076h,028h,012h,010h,012h,053h,022h,02eh,042h	; 3966  .$LpFY.v(...S".B
	defb 093h,014h,032h,022h,056h,081h,089h,02ah,038h,012h,062h,03ch,012h,02eh,042h,03eh	; 3976  ..2"V..*8.b<..B>
	defb 093h,032h,05eh,049h,06dh,093h,078h,089h,032h,02ch,045h,02eh,035h,024h,06ch,059h	; 3986  .2^Im.x.2,E.5$lY
	defb 093h,032h,039h,03ah,021h,04dh,018h,019h,018h,093h,059h,022h,033h,06bh,03eh,04ch	; 3996  .29:!M....Y"3k>L
	defb 093h,089h,026h,054h,02dh,039h,070h,031h,093h,093h,06eh,020h,06eh,021h,02eh,038h	; 39a6  ..&T-9p1..n n!.8
	defb 093h,02eh,080h,052h,04ah,04dh,032h,066h,078h,093h,032h,078h,01eh,039h,018h,02eh	; 39b6  ...RJM2fx.2x.9..
	defb 093h,032h,088h,02eh,02eh,06ah,026h,04dh,093h,072h,056h,024h,020h,060h,088h,02ah	; 39c6  .2...j&M.rV$ `.*
	defb 093h,036h,06eh,021h,080h,04ch,093h,02eh,043h,058h,03fh,075h,015h,022h,028h,062h	; 39d6  .6n!.L..CX?u."(b
	defb 093h,036h,021h,073h,03ah,093h,012h,031h,031h,093h,088h,021h,01eh,025h,02eh,01ah	; 39e6  .6!s:..11..!.%..

; ----------------------------------------------------------------------
; DATOS salas_2: Un byte por sala, las 256: la lampara y, en el bit 0, por que
;   lado sigue el nivel
;   0x39f6..0x3af6  (256 bytes)
DATA_salas_2:
	defb 090h,090h,090h,090h,090h,090h,090h,050h,090h,068h,090h,090h,090h,050h,014h,024h	; 39f6  .......P.h...P.$
	defb 018h,050h,084h,090h,090h,051h,091h,080h,04ch,080h,050h,090h,090h,050h,084h,050h	; 3a06  .P...Q..L.P..P.P
	defb 060h,034h,070h,018h,068h,090h,090h,050h,018h,04ch,064h,080h,028h,01ch,050h,078h	; 3a16  `4p.h..P.Ld.(.Px
	defb 040h,090h,090h,050h,068h,050h,068h,078h,050h,018h,068h,030h,039h,091h,091h,091h	; 3a26  @..PhPhxP.h09...
	defb 090h,050h,080h,080h,080h,080h,080h,040h,018h,050h,080h,090h,090h,090h,090h,090h	; 3a36  .P.....@.P......
	defb 090h,050h,080h,04ch,04ch,01ch,028h,084h,088h,088h,081h,091h,091h,091h,091h,091h	; 3a46  .P.LL.(.........
	defb 090h,050h,068h,084h,050h,02ch,084h,068h,088h,088h,068h,090h,090h,090h,090h,090h	; 3a56  .Ph.P,.h..h.....
	defb 093h,050h,01ch,090h,070h,050h,088h,080h,090h,068h,069h,091h,091h,091h,091h,091h	; 3a66  .P..pP...hi.....
	defb 091h,050h,02ch,018h,028h,088h,088h,090h,050h,02dh,091h,091h,091h,091h,091h,091h	; 3a76  .P,.(...P-......
	defb 090h,051h,091h,050h,090h,050h,068h,084h,090h,088h,04ch,090h,090h,090h,090h,090h	; 3a86  .Q.P.Ph...L.....
	defb 090h,050h,068h,060h,020h,058h,080h,080h,080h,080h,051h,091h,091h,091h,091h,091h	; 3a96  .Ph` X....Q.....
	defb 090h,018h,090h,078h,068h,014h,064h,088h,088h,088h,078h,090h,090h,090h,090h,090h	; 3aa6  ...xh.d...x.....
	defb 090h,050h,028h,078h,088h,068h,04ch,081h,091h,080h,065h,091h,091h,091h,091h,091h	; 3ab6  .P(x.hL...e.....
	defb 090h,050h,080h,07ch,050h,080h,090h,03ch,04ch,04ch,04ch,090h,090h,090h,090h,090h	; 3ac6  .P.|P..<LLL.....
	defb 090h,04ch,070h,05ch,024h,088h,04ch,068h,06ch,088h,079h,091h,091h,091h,091h,091h	; 3ad6  .Lp\$.Lhl.y.....
	defb 090h,04ch,080h,088h,088h,088h,080h,070h,080h,080h,084h,090h,090h,090h,090h,090h	; 3ae6  .L.....p........

; ----------------------------------------------------------------------
; DATOS salas_3: Un byte por sala, las 256: la pared de en medio, ocho
;   columnas
;   0x3af6..0x3bf6  (256 bytes)
DATA_salas_3:
	defb 000h,0c0h,000h,000h,0e0h,0c0h,000h,000h,000h,000h,000h,0c0h,080h,000h,003h,080h	; 3af6  ................
	defb 080h,000h,000h,0c0h,000h,000h,000h,0ffh,000h,000h,000h,000h,000h,000h,000h,0c0h	; 3b06  ................
	defb 0ffh,000h,000h,000h,0c0h,0c0h,080h,080h,000h,0ffh,0f0h,0f0h,0fch,0e0h,0e0h,0c0h	; 3b16  ................
	defb 000h,000h,080h,000h,0ffh,000h,0f8h,0f8h,000h,000h,0e0h,0f0h,000h,000h,000h,000h	; 3b26  ................
	defb 000h,000h,081h,0f1h,0feh,0ffh,0ffh,000h,000h,0ffh,000h,000h,000h,000h,000h,000h	; 3b36  ................
	defb 000h,000h,000h,000h,0fch,001h,000h,0cfh,0ffh,0ffh,000h,000h,000h,000h,000h,000h	; 3b46  ................
	defb 080h,0ffh,000h,000h,000h,09ch,000h,0ffh,0ffh,0ffh,003h,000h,000h,000h,000h,000h	; 3b56  ................
	defb 0e0h,0c0h,000h,000h,000h,0fch,0f3h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3b66  ................
	defb 000h,000h,09ch,080h,0f0h,0c3h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3b76  ................
	defb 000h,000h,000h,000h,000h,0ffh,000h,000h,000h,0fch,003h,000h,000h,000h,000h,000h	; 3b86  ................
	defb 000h,0f8h,0fch,000h,000h,000h,000h,000h,000h,0ffh,000h,000h,003h,000h,000h,000h	; 3b96  ................
	defb 000h,000h,000h,0ffh,000h,000h,0ffh,0ffh,0ffh,0ffh,000h,000h,000h,003h,000h,000h	; 3ba6  ................
	defb 000h,0f0h,0c3h,0ffh,0ffh,0ffh,000h,000h,0f0h,0ffh,000h,000h,000h,000h,000h,000h	; 3bb6  ................
	defb 000h,000h,007h,000h,000h,000h,000h,0ffh,0ffh,000h,00eh,000h,000h,000h,000h,000h	; 3bc6  ................
	defb 000h,000h,0e0h,0f0h,0fch,0c0h,0ffh,0fch,0ffh,0ffh,01fh,000h,000h,000h,000h,000h	; 3bd6  ................
	defb 000h,000h,0f3h,0f3h,0ffh,0ffh,000h,0ffh,000h,0ffh,00fh,003h,000h,000h,000h,000h	; 3be6  ................

; ----------------------------------------------------------------------
; DATOS salas_4: Un byte por sala, las 256: el suelo, ocho columnas
;   0x3bf6..0x3cf6  (256 bytes)
DATA_salas_4:
	defb 0ffh,0ffh,0ffh,0fch,0ffh,0ffh,0ffh,0c0h,0ffh,0fch,0ffh,0ffh,0ffh,09fh,0f1h,00fh	; 3bf6  ................
	defb 0ffh,09fh,0ffh,0ffh,0ffh,0ffh,0c0h,0ffh,0cfh,0ffh,0fch,0ffh,0ffh,080h,0ffh,0e7h	; 3c06  ................
	defb 0ffh,0fch,0cfh,0ffh,0ffh,0ffh,0ffh,0cfh,0ffh,0ffh,0c3h,000h,007h,0ffh,0f0h,0ffh	; 3c16  ................
	defb 0f0h,0ffh,0ffh,0ffh,0ffh,0ffh,0f0h,0ffh,0cfh,0ffh,000h,0c0h,0fch,0feh,0f0h,0ffh	; 3c26  ................
	defb 0ffh,0c3h,0c0h,0c0h,0c0h,0c0h,0ffh,0cfh,0ffh,0c0h,0ffh,0f0h,080h,0ffh,0c0h,0ffh	; 3c36  ................
	defb 0ffh,0cfh,0ffh,0e7h,0e7h,0f8h,087h,000h,000h,0c0h,0f0h,0e0h,0c0h,0c0h,0fch,0ffh	; 3c46  ................
	defb 0ffh,0ffh,09fh,0ffh,09eh,09fh,0ffh,000h,000h,0ffh,0c0h,0f0h,0c0h,0ffh,0c0h,0ffh	; 3c56  ................
	defb 0ffh,0e7h,0ffh,0fch,0ffh,000h,0c0h,0ffh,0ffh,0ffh,0c0h,000h,0ffh,000h,0c0h,0ffh	; 3c66  ................
	defb 0ffh,09eh,00fh,0fch,003h,00fh,0ffh,0ffh,0feh,0ffh,0ffh,0c0h,0c0h,0c0h,0ffh,0ffh	; 3c76  ................
	defb 0ffh,0ffh,0ffh,0ffh,0c3h,0ffh,081h,0ffh,0c0h,0ffh,080h,0c0h,0c0h,0c0h,0c0h,0ffh	; 3c86  ................
	defb 0ffh,0ffh,0ffh,0f3h,0ffh,0cfh,0c0h,0cfh,0cfh,0ffh,0fch,000h,000h,0c0h,0ffh,0ffh	; 3c96  ................
	defb 0cfh,0ffh,0f0h,0ffh,09fh,0ffh,000h,000h,000h,0f0h,0c0h,0c0h,0e0h,0c0h,0f0h,0ffh	; 3ca6  ................
	defb 0ffh,000h,0f0h,000h,0ffh,0ffh,0cfh,0ffh,0c0h,0ffh,0c7h,0e0h,0e0h,0e0h,0c0h,0f8h	; 3cb6  ................
	defb 0ffh,0cch,0e0h,0ffh,0cfh,0ffh,0f0h,0ffh,0ffh,09fh,0ffh,0e0h,0c0h,0e0h,0ffh,0fch	; 3cc6  ................
	defb 0ffh,0fch,0ffh,001h,007h,0ffh,0ffh,0feh,000h,0f0h,080h,0e0h,0c0h,0f0h,0e0h,0ffh	; 3cd6  ................
	defb 0ffh,0c0h,000h,000h,000h,0c0h,0fch,0c0h,0f0h,080h,080h,0c0h,0e0h,0f0h,0e0h,0ffh	; 3ce6  ................

; ----------------------------------------------------------------------
; DATOS salas_5: Un byte por sala, las 256: la pared de en medio, las ocho
;   siguientes
;   0x3cf6..0x3df6  (256 bytes)
DATA_salas_5:
	defb 000h,000h,000h,000h,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh	; 3cf6  ................
	defb 000h,000h,000h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3d06  ................
	defb 000h,0feh,000h,000h,000h,000h,000h,000h,000h,000h,0f0h,000h,0fch,000h,000h,000h	; 3d16  ................
	defb 000h,000h,000h,000h,01fh,000h,0f8h,000h,000h,0f0h,0c0h,0ffh,000h,0fch,000h,000h	; 3d26  ................
	defb 000h,000h,0ffh,0ffh,0fch,0f1h,001h,000h,000h,01fh,000h,000h,000h,0f0h,0ffh,000h	; 3d36  ................
	defb 000h,000h,000h,000h,0fch,0ffh,000h,07fh,03fh,00fh,0ffh,000h,000h,0c0h,000h,000h	; 3d46  ........?.......
	defb 000h,03fh,0c0h,000h,01ch,000h,000h,03fh,0c3h,03fh,0c3h,000h,0c0h,000h,000h,000h	; 3d56  .?.....?.?......
	defb 000h,000h,000h,000h,000h,000h,0ffh,000h,0f8h,0fch,0c0h,000h,0c0h,000h,0c0h,000h	; 3d66  ................
	defb 000h,01ch,000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h,000h,0e0h,000h,000h,000h	; 3d76  ................
	defb 000h,000h,000h,000h,000h,07fh,0ffh,000h,000h,000h,003h,000h,0e0h,000h,000h,000h	; 3d86  ................
	defb 000h,000h,0f0h,000h,000h,000h,0f0h,000h,000h,07fh,0ffh,000h,003h,0ffh,000h,000h	; 3d96  ................
	defb 000h,0f0h,0e0h,003h,0c0h,0e0h,0f3h,07fh,07ch,07fh,0c0h,0ffh,000h,0ffh,000h,0c0h	; 3da6  ........|.......
	defb 000h,000h,0ffh,000h,003h,003h,000h,000h,000h,07fh,000h,0ffh,000h,000h,0ffh,000h	; 3db6  ................
	defb 000h,000h,0ffh,000h,000h,000h,000h,000h,07fh,01ch,000h,0ffh,0ffh,000h,000h,0c0h	; 3dc6  ................
	defb 000h,000h,0e0h,000h,0fch,000h,07fh,0c0h,03fh,0cfh,01fh,0fch,0ffh,000h,0c0h,0c0h	; 3dd6  ........?.......
	defb 000h,000h,0ffh,0ffh,003h,07fh,0ffh,0fch,0fch,0fch,0ffh,0ffh,0c0h,0f0h,0c0h,0c0h	; 3de6  ................

; ----------------------------------------------------------------------
; DATOS salas_6: Un byte por sala, las 256: el suelo, las ocho siguientes
;   0x3df6..0x3ef6  (256 bytes)
DATA_salas_6:
	defb 03fh,0ffh,03fh,0ffh,003h,0ffh,03fh,000h,0fch,0ffh,03fh,0ffh,03fh,0ffh,0ffh,0ffh	; 3df6  ?.?...?...?.?...
	defb 03fh,0ffh,007h,0ffh,03fh,0ffh,000h,07fh,0ffh,03fh,0ffh,0ffh,03fh,0fch,03fh,0f3h	; 3e06  ?...?....?..?.?.
	defb 0f9h,000h,0ffh,0fch,03fh,0ffh,03fh,0ffh,07fh,0f9h,0ffh,0ffh,0ffh,03fh,0ffh,0cfh	; 3e16  ....?.?......?..
	defb 000h,0ffh,03fh,000h,03fh,0fch,0feh,03fh,0ffh,0fch,0fch,0f0h,000h,000h,0c0h,0ffh	; 3e26  ..?.?..?........
	defb 03fh,0ffh,000h,000h,000h,000h,0c3h,0ffh,03fh,000h,000h,000h,0c0h,000h,000h,0ffh	; 3e36  ?.......?.......
	defb 03fh,0ffh,07fh,07fh,0ffh,0ffh,03fh,000h,000h,000h,000h,000h,0c0h,000h,0c0h,0ffh	; 3e46  ?.....?.........
	defb 03fh,000h,0ffh,03fh,07eh,0ffh,000h,000h,000h,000h,0e0h,0c0h,000h,0f0h,0ffh,0ffh	; 3e56  ?..?~...........
	defb 03fh,0ffh,0ffh,0ffh,03fh,0ffh,000h,0ffh,000h,000h,0e0h,0e0h,000h,0c0h,000h,000h	; 3e66  ?...?...........
	defb 03fh,03eh,0ffh,0ffh,0ffh,0ffh,0ffh,03fh,0feh,0ffh,0ffh,0e0h,000h,0c0h,0f0h,000h	; 3e76  ?>.....?........
	defb 03fh,0ffh,03fh,0ffh,03fh,000h,0ffh,0ffh,0feh,07fh,000h,0e0h,000h,0c0h,00fh,0c0h	; 3e86  ?.?.?...........
	defb 03fh,0fch,003h,0ffh,00fh,07fh,0ffh,0ffh,07fh,03fh,000h,0c0h,0f0h,000h,0ffh,0f8h	; 3e96  ?........?......
	defb 03fh,0ffh,000h,000h,0ffh,001h,000h,000h,000h,000h,000h,000h,0c0h,000h,0e0h,000h	; 3ea6  ?...............
	defb 03fh,0ffh,000h,000h,000h,07fh,0ffh,0ffh,000h,001h,0ffh,000h,0c0h,0c0h,000h,000h	; 3eb6  ?...............
	defb 03fh,0ffh,0ffh,03fh,0ffh,0ffh,0e0h,07fh,07fh,07ch,0ffh,000h,000h,0c0h,000h,000h	; 3ec6  ?..?.....|......
	defb 07fh,0ffh,007h,0ffh,0ffh,07fh,000h,000h,000h,000h,000h,000h,000h,0c0h,000h,000h	; 3ed6  ................
	defb 07fh,0ffh,000h,000h,000h,000h,000h,0f0h,0f0h,0f0h,000h,000h,000h,000h,000h,000h	; 3ee6  ................

; ----------------------------------------------------------------------
; DATOS salas_7: Un byte por sala, las 256: bit 0 mitades iguales, bit 1 la
;   pared mata, bits 2-7 la columna de la pared que se rompe
;   0x3ef6..0x3ff6  (256 bytes)
DATA_salas_7:
	defb 000h,008h,000h,034h,001h,098h,000h,000h,000h,04ch,05ch,008h,000h,000h,000h,000h	; 3ef6  ...4.....L\.....
	defb 05ch,02ch,02ch,098h,000h,09ah,008h,002h,034h,032h,03ah,098h,002h,03ch,05eh,000h	; 3f06  \,,.....42:..<^.
	defb 04eh,001h,002h,04ch,03eh,008h,042h,05ch,03eh,040h,003h,064h,003h,064h,03eh,064h	; 3f16  N..L>.B\>@.d.d>d
	defb 00ah,098h,002h,002h,002h,03eh,002h,03eh,03eh,076h,002h,002h,09ah,010h,04ch,008h	; 3f26  .....>.>>v....L.
	defb 002h,036h,002h,002h,002h,002h,002h,072h,02eh,002h,00ah,000h,04ch,000h,000h,098h	; 3f36  .6.....r....L...
	defb 002h,06eh,03eh,06eh,003h,002h,05eh,002h,002h,002h,09ah,000h,04ch,002h,04ch,008h	; 3f46  .n>n..^.....L.L.
	defb 002h,002h,022h,032h,002h,002h,002h,002h,002h,002h,008h,04eh,002h,04ch,04ch,098h	; 3f56  .."2.......N.LL.
	defb 002h,036h,00ah,09ah,03ah,062h,002h,00ah,09ah,002h,09ah,04eh,01ch,04eh,002h,00ah	; 3f66  .6..:b.....N.N..
	defb 002h,022h,002h,04eh,04eh,002h,00ah,09ah,000h,09ah,04eh,04eh,002h,04eh,000h,008h	; 3f76  .".NN.....NN.N..
	defb 002h,09bh,00ah,00ah,09ah,002h,003h,00ah,09ah,05ah,008h,04eh,002h,04eh,036h,09ah	; 3f86  .........Z.N.N6.
	defb 002h,05eh,003h,06eh,032h,02eh,002h,04eh,066h,002h,011h,04eh,045h,002h,000h,008h	; 3f96  .^.n2..Nf..NE...
	defb 002h,00ah,09ah,002h,022h,02ah,002h,002h,002h,002h,00ah,002h,04eh,08eh,04eh,09ah	; 3fa6  ...."*......N.N.
	defb 002h,062h,002h,000h,002h,002h,066h,09ah,00bh,002h,09ah,010h,04eh,04ch,002h,008h	; 3fb6  .b....f.....NL..
	defb 002h,062h,002h,062h,06ah,00ah,09ah,002h,002h,002h,00ah,088h,002h,04eh,002h,09ah	; 3fc6  .b.bj........N..
	defb 002h,05eh,003h,06ah,003h,05ah,002h,001h,002h,002h,098h,010h,002h,04eh,012h,00ah	; 3fd6  .^.j.Z.......N..
	defb 002h,05eh,000h,002h,002h,002h,002h,002h,002h,002h,008h,08eh,08ah,08ah,002h,09ah	; 3fe6  .^..............

; ----------------------------------------------------------------------
; DATOS relleno_3ff6: Diez ceros hasta el final del chip
;   0x3ff6..0x4000  (10 bytes)
DATA_relleno_3ff6:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 3ff6  ..........

; ----------------------------------------------------------------------
; ESPEJO 0x4000..0x8000  (16384 bytes): Los mismos 16 KB que 0x0000-0x3FFF, byte a byte
; ----------------------------------------------------------------------
	org 0x08000
