; ==========================================================================
; Queen's Golf - ROM de 16 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y la direccion de INIT, 0x8010
;   0x8000..0x8010  (16 bytes)
DATA_cabecera:
	defb 041h,042h,010h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8000  AB..............

; ======================================================================
; CODIGO 0x8010..0x810a  (250 bytes)
; ======================================================================


inicio:
	ld sp,0f380h		;8010
	call prepara_el_video		;8013
	call portada		;8016
otra_partida:
	call menu		;8019   ; el menu
otro_hoyo:
	call prepara_el_hoyo		;801c   ; su plano, su bandera y su par
	call sortea_el_viento		;801f   ; y su viento
otro_golpe:
	xor a			;8022   ; a cero
	ld (0d042h),a		;8023   ; 1, fuera de limites: repite
	call prepara_el_turno		;8026   ; Juega el que esta mas lejos
	call pinta_el_marcador		;8029
	call pinta_el_campo		;802c   ; el campo, con la vista que toque
	call pinta_las_bolas		;802f   ; La de cada uno y su sombra
	call a_quien_le_toca		;8032   ; si ya lleva 99, se retira
	ld a,(0d04eh)		;8035   ; 1, la bola ha entrado
	cp 000h		;8038   ; ¿ha entrado?
	jr nz,ha_entrado		;803a
	call elige_el_palo		;803c   ; el palo
	call elige_la_direccion		;803f   ; la direccion
	call que_empuja_a_la_bola		;8042   ; el viento o la cuesta
	call da_el_golpe		;8045   ; el golpe
	ld a,(0d025h)		;8048   ; el palo: 0 a 9
	cp 009h		;804b   ; con el putt no vuela
	jr z,rueda_la_bola		;804d
	call vuela_la_bola		;804f
	call calla_todo		;8052   ; silencio
	ld a,(0d042h)		;8055   ; 1, fuera de limites: repite
	cp 001h		;8058   ; ¿fuera de limites?
	jp z,otro_golpe		;805a
	ld de,0b132h		;805d
	call toca_un_ruido		;8060   ; por la voz B
rueda_la_bola:
	call rueda		;8063
	ld a,(0d042h)		;8066   ; 1, fuera de limites: repite
	cp 001h		;8069   ; ¿fuera de limites?
	jp z,otro_golpe		;806b
	call guarda_sus_datos		;806e
ha_entrado:
	xor a			;8071   ; a cero
	ld (0d04eh),a		;8072   ; 1, la bola ha entrado
	ld a,(0d006h)		;8075   ; 1, el primero ha acabado el hoyo
	cp 001h		;8078   ; el otro jugador sigue?
	jp nz,otro_golpe		;807a
	ld a,(0d002h)		;807d   ; cuantos juegan
	cp 001h		;8080   ; ¿juega uno solo?
	jr z,hoyo_acabado		;8082
	ld a,(0d00dh)		;8084   ; 1, el segundo ha acabado el hoyo
	cp 001h		;8087   ; ¿ha acabado el segundo?
	jp nz,otro_golpe		;8089
hoyo_acabado:
	call tarjeta		;808c   ; la tarjeta
	ld a,(0d012h)		;808f   ; el hoyo, de 1 a 18
	cp 012h		;8092   ; los 18?
	jp nz,otro_hoyo		;8094
	call final_de_la_partida		;8097   ; el total
	jp otra_partida		;809a
que_empuja_a_la_bola:		; El viento; en el green y con el putt, la cuesta
	ld a,(0d013h)		;809d   ; a quien le toca
	cp 001h		;80a0   ; ¿el primero?
	jr nz,el_del_segundo		;80a2
	ld a,(0d005h)		;80a4   ; a que distancia ve el campo el primero: 1 entero, 2 mas cerca, 3 el green
	jr en_el_green		;80a7
el_del_segundo:
	ld a,(0d00ch)		;80a9   ; a que distancia ve el campo el segundo
en_el_green:
	cp 003h		;80ac
	jr nz,el_viento		;80ae
	ld a,(0d025h)		;80b0   ; el palo: 0 a 9
	cp 009h		;80b3   ; ¿el putt?
	jr nz,el_viento		;80b5
	ld a,(0d014h)		;80b7   ; hacia donde cae el green, de 1 a 8
	ld (0d02eh),a		;80ba   ; hacia donde empuja el viento, o la cuesta
	ld a,(0d015h)		;80bd   ; cuanto cae el green, de 1 a 4
	ld (0d02fh),a		;80c0   ; cuanto empuja
	jr a_lo_ancho		;80c3
el_viento:
	ld a,(0d016h)		;80c5   ; hacia donde sopla el viento, de 1 a 8
	ld (0d02eh),a		;80c8   ; hacia donde empuja el viento, o la cuesta
	ld a,(0d018h)		;80cb   ; cuanto sopla el viento, de 0 a 7
	ld (0d02fh),a		;80ce   ; cuanto empuja
a_lo_ancho:
	ld hl,0810ah		;80d1   ; hacia donde empuja a lo ancho
	call mira_la_tabla_del_viento		;80d4   ; Cuadrante de la bola y direccion del viento
	ld hl,a_lo_alto		;80d7
	push hl			;80da
	or a			;80db
	jp z,no_empuja		;80dc
	cp 001h		;80df
	jr z,$+105		;80e1   ; a favor
	jr $+123		;80e3
a_lo_alto:		; Se llega por la direccion que se dejo en la pila
	ld hl,0812ah		;80e5   ; hacia donde empuja a lo alto
	call mira_la_tabla_del_viento		;80e8   ; Cuadrante de la bola y direccion del viento
	or a			;80eb
	jp z,no_empuja_2		;80ec
	cp 001h		;80ef
	jr z,$+99		;80f1
	jr $+120		;80f3
mira_la_tabla_del_viento:		; Cuadrante de la bola y direccion del viento
	ld de,00008h		;80f5
	or a			;80f8   ; sin acarreo, para restar
	sbc hl,de		;80f9
	ld a,(0d02dh)		;80fb   ; el cuadrante hacia donde va la bola
	ld b,a			;80fe
otra_fila:
	add hl,de			;80ff   ; ocho por cuadrante
	djnz otra_fila		;8100
	ld a,(0d02eh)		;8102   ; hacia donde empuja el viento, o la cuesta
	dec a			;8105
	ld c,a			;8106
	add hl,bc			;8107
	ld a,(hl)			;8108
	ret			;8109

; ----------------------------------------------------------------------
; DATOS hacia_donde_empuja_a_lo_ancho: Por cada cuadrante de la bola y cada
;   uno de los ocho vientos: 0, 1 o al reves
;   0x810a..0x812a  (32 bytes)
DATA_hacia_donde_empuja_a_lo_ancho:
	defb 000h,0ffh,0ffh,0ffh,000h,001h,001h,001h,000h,001h,001h,001h,000h,0ffh,0ffh,0ffh	; 810a  ................
	defb 000h,001h,001h,001h,000h,0ffh,0ffh,0ffh,000h,0ffh,0ffh,0ffh,000h,001h,001h,001h	; 811a  ................

; ----------------------------------------------------------------------
; DATOS hacia_donde_empuja_a_lo_alto: Lo mismo
;   0x812a..0x814a  (32 bytes)
DATA_hacia_donde_empuja_a_lo_alto:
	defb 001h,001h,000h,0ffh,0ffh,0ffh,000h,001h,001h,001h,000h,0ffh,0ffh,0ffh,000h,001h	; 812a  ................
	defb 0ffh,0ffh,000h,001h,001h,001h,000h,0ffh,0ffh,0ffh,000h,001h,001h,001h,000h,0ffh	; 813a  ................

; ======================================================================
; CODIGO 0x814a..0x8220  (214 bytes)
; ======================================================================


empuja_a_favor:
	ld a,(0d02fh)		;814a   ; cuanto empuja
	ld l,a			;814d
	ld h,000h		;814e
	ld (0d030h),hl		;8150   ; lo que empuja a lo ancho
	ret			;8153
empuja_a_favor_2:
	ld a,(0d02fh)		;8154   ; cuanto empuja
	ld l,a			;8157
	ld h,000h		;8158
	ld (0d032h),hl		;815a   ; lo que empuja a lo alto
	ret			;815d
empuja_en_contra:
	ld a,(0d02fh)		;815e   ; cuanto empuja
	ld l,a			;8161
	ld h,000h		;8162
	call cambia_de_signo		;8164   ; al reves
	ld (0d030h),hl		;8167   ; lo que empuja a lo ancho
	ret			;816a
empuja_en_contra_2:
	ld a,(0d02fh)		;816b   ; cuanto empuja
	ld l,a			;816e
	ld h,000h		;816f
	call cambia_de_signo		;8171   ; al reves
	ld (0d032h),hl		;8174   ; lo que empuja a lo alto
	ret			;8177
no_empuja:
	ld hl,00000h		;8178
	ld (0d030h),hl		;817b   ; lo que empuja a lo ancho
	ret			;817e
no_empuja_2:
	ld hl,00000h		;817f
	ld (0d032h),hl		;8182   ; lo que empuja a lo alto
	ret			;8185
pon_el_efecto:		; De la velocidad de un eje sale un empujon en el otro
	ld a,(0d038h)		;8186   ; la velocidad a lo ancho
	call un_veinticincoavo		;8189   ; De la velocidad
	ld (0d0edh),hl		;818c   ; el efecto, a lo ancho
	ld a,(0d03ah)		;818f   ; la velocidad a lo alto
	call un_veinticincoavo		;8192   ; De la velocidad
	ld (0d0ebh),hl		;8195   ; el efecto, a lo alto
	ld hl,08228h		;8198   ; signos del efecto 2
	ld a,(0d081h)		;819b   ; el efecto: FFh, a la izquierda; 1, a la derecha
	or a			;819e   ; ¿sin efecto?
	ret z			;819f
	jp m,signos_por_cuadrante		;81a0
	ld hl,08220h		;81a3   ; signos del efecto 1
signos_por_cuadrante:
	ld a,(0d02dh)		;81a6   ; el cuadrante hacia donde va la bola
	dec a			;81a9
	sla a		;81aa
	ld c,a			;81ac
	ld b,000h		;81ad
	add hl,bc			;81af
	push hl			;81b0
	ld a,(hl)			;81b1
	cp 000h		;81b2
	jr z,el_otro_signo		;81b4
	ld hl,(0d0ebh)		;81b6   ; el efecto, a lo alto
	call cambia_de_signo		;81b9   ; al reves
	ld (0d0ebh),hl		;81bc   ; el efecto, a lo alto
el_otro_signo:
	pop hl			;81bf
	inc hl			;81c0
	ld a,(hl)			;81c1
	cp 000h		;81c2
	jr z,suma_el_efecto		;81c4
	ld hl,(0d0edh)		;81c6   ; el efecto, a lo ancho
	call cambia_de_signo		;81c9   ; al reves
	ld (0d0edh),hl		;81cc   ; el efecto, a lo ancho
suma_el_efecto:
	ld a,(0d081h)		;81cf   ; el efecto: FFh, a la izquierda; 1, a la derecha
	or a			;81d2   ; ¿sin efecto?
	ret z			;81d3
	ld hl,(0d0ebh)		;81d4   ; el efecto, a lo alto
	ex de,hl			;81d7
	ld hl,(0d0edh)		;81d8   ; el efecto, a lo ancho
	ld a,(0d02dh)		;81db   ; el cuadrante hacia donde va la bola
	cp 001h		;81de   ; ¿el cuadrante 1?
	jr nz,tercer_cuadrante		;81e0
	call cambia_el_signo_de_HL		;81e2
	jr a_los_dos_ejes		;81e5
tercer_cuadrante:
	cp 002h		;81e7
	jr nz,cuarto_cuadrante		;81e9
	call cambia_el_signo_de_DE		;81eb
	call cambia_el_signo_de_HL		;81ee
	jr a_los_dos_ejes		;81f1
cuarto_cuadrante:
	cp 003h		;81f3
	jr nz,a_los_dos_ejes		;81f5
	call cambia_el_signo_de_DE		;81f7
a_los_dos_ejes:
	push hl			;81fa
	ld hl,(0d030h)		;81fb   ; lo que empuja a lo ancho
	add hl,de			;81fe
	ld (0d030h),hl		;81ff   ; lo que empuja a lo ancho
	pop de			;8202
	ld hl,(0d032h)		;8203   ; lo que empuja a lo alto
	add hl,de			;8206
	ld (0d032h),hl		;8207   ; lo que empuja a lo alto
	ret			;820a
un_veinticincoavo:		; De la velocidad
	ld h,000h		;820b
	ld l,a			;820d
	ld c,019h		;820e   ; 25
	call divide		;8210   ; HL entre C
	ld h,000h		;8213
	ret			;8215
cambia_el_signo_de_DE:
	ex de,hl			;8216
	call cambia_de_signo		;8217   ; al reves
	ex de,hl			;821a
	ret			;821b
cambia_el_signo_de_HL:
	call cambia_de_signo		;821c   ; al reves
	ret			;821f

; ----------------------------------------------------------------------
; DATOS signos_del_efecto_1: Por cuadrante: si se cambia de signo cada eje
;   0x8220..0x8228  (8 bytes)
DATA_signos_del_efecto_1:
	defb 001h,001h,001h,000h,000h,000h,000h,001h	; 8220  ........

; ----------------------------------------------------------------------
; DATOS signos_del_efecto_2: Lo mismo, para el otro lado
;   0x8228..0x8230  (8 bytes)
DATA_signos_del_efecto_2:
	defb 000h,000h,000h,001h,001h,001h,001h,000h	; 8228  ........

; ======================================================================
; CODIGO 0x8230..0x8647  (1047 bytes)
; ======================================================================


pinta_las_bolas:		; La de cada uno y su sombra
	ld a,(0d002h)		;8230   ; cuantos juegan
	cp 001h		;8233   ; ¿juega uno solo?
	jr z,la_del_que_juega		;8235
	ld ix,0d005h		;8237   ; a que distancia ve el campo el primero: 1 entero, 2 mas cerca, 3 el green
	ld iy,0d00ch		;823b   ; a que distancia ve el campo el segundo
	ld a,(0d013h)		;823f   ; a quien le toca
	cp 001h		;8242   ; ¿el primero?
	jr nz,la_del_otro		;8244
	ld ix,0d00ch		;8246   ; a que distancia ve el campo el segundo
	ld iy,0d005h		;824a   ; a que distancia ve el campo el primero: 1 entero, 2 mas cerca, 3 el green
la_del_otro:
	ld a,(0d04dh)		;824e   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	ld b,a			;8251
	ld a,(ix+000h)		;8252   ; el jugador: a que distancia ve el campo
	cp b			;8255
	jr c,no_se_ve		;8256
	ld a,(ix+001h)		;8258   ; el jugador: ha acabado?
	cp 001h		;825b
	jr z,no_se_ve		;825d
	ld h,(ix+003h)		;825f   ; el jugador: su bola, a lo ancho
	ld l,(ix+002h)		;8262   ; el jugador: su bola, a lo ancho
	ld d,(ix+005h)		;8265   ; el jugador: su bola, a lo alto
	ld e,(ix+004h)		;8268   ; el jugador: su bola, a lo alto
	push de			;826b
	ld d,(iy+003h)		;826c   ; el jugador: su bola, a lo ancho
	ld e,(iy+002h)		;826f   ; el jugador: su bola, a lo ancho
	call 00020h		;8272   ; BIOS DCOMPR - Compares HL with DE
	pop de			;8275
	jr nz,segun_la_vista		;8276
	push hl			;8278
	ld h,(iy+005h)		;8279   ; el jugador: su bola, a lo alto
	ld l,(iy+004h)		;827c   ; el jugador: su bola, a lo alto
	call 00020h		;827f   ; BIOS DCOMPR - Compares HL with DE
	pop hl			;8282
	jr z,no_se_ve		;8283
segun_la_vista:
	ld a,b			;8285
	cp 003h		;8286
	jr z,con_la_vista_del_green		;8288
	cp 002h		;828a
	jr z,con_la_vista_2		;828c
	call entre_treinta_y_dos		;828e   ; De sitio en el campo a puntos de la pantalla
	jr ponla		;8291
con_la_vista_2:
	ex de,hl			;8293
	call de_campo_a_vista_2		;8294
	jr ponla		;8297
con_la_vista_del_green:
	ex de,hl			;8299
	call de_campo_a_green		;829a
	jr ponla		;829d
no_se_ve:
	ld a,0d0h		;829f   ; empieza en 208
	ld (0d01fh),a		;82a1   ; la linea de la bola en la pantalla
ponla:
	ld b,a			;82a4
	xor a			;82a5
	call donde_va_la_sombra		;82a6
	call bola_en_el_suelo		;82a9
la_del_que_juega:
	ld a,(0d04dh)		;82ac   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	cp 003h		;82af   ; ¿en el green?
	jr z,vista_del_green		;82b1
	cp 002h		;82b3   ; ¿la vista 2?
	jr z,vista_2		;82b5
	call a_puntos_de_la_pantalla		;82b7   ; donde se ve
	ld a,(0d01bh)		;82ba   ; la columna de la bola, en puntos
	ld (0d01eh),a		;82bd   ; la columna de la bola en la pantalla
	ld a,(0d01ch)		;82c0   ; la linea de la bola, en puntos
	ld (0d01fh),a		;82c3   ; la linea de la bola en la pantalla
	jr altura_y_sombra		;82c6
vista_2:
	ld de,(0d044h)		;82c8   ; donde esta la bola, a lo ancho
	ld hl,(0d046h)		;82cc   ; donde esta la bola, a lo alto
	call de_campo_a_vista_2		;82cf
	jr altura_y_sombra		;82d2
vista_del_green:
	ld de,(0d044h)		;82d4   ; donde esta la bola, a lo ancho
	ld hl,(0d046h)		;82d8   ; donde esta la bola, a lo alto
	call de_campo_a_green		;82db
altura_y_sombra:
	ld b,a			;82de
	ld a,(0d043h)		;82df   ; la altura de la bola
	call donde_va_la_sombra		;82e2
	ld hl,03b00h		;82e5   ; el dibujo del sprite 24
	ld a,(0d013h)		;82e8   ; a quien le toca
	cp 001h		;82eb   ; ¿el primero?
	jr z,tamano_segun_la_altura		;82ed   ; Cuanto mas alta, mas grande
	ld hl,03b08h		;82ef   ; el dibujo del sprite 24
	jr tamano_segun_la_altura		;82f2   ; Cuanto mas alta, mas grande
bola_en_el_suelo:
	ld b,000h		;82f4
	ld hl,03b00h		;82f6   ; el dibujo del sprite 24
	ld a,(0d013h)		;82f9   ; a quien le toca
	cp 001h		;82fc   ; ¿el primero?
	jr nz,pon_los_sprites_de_la_bola		;82fe
	ld hl,03b08h		;8300   ; el dibujo del sprite 24
	jr pon_los_sprites_de_la_bola		;8303
tamano_segun_la_altura:		; Cuanto mas alta, mas grande
	ld a,(0d043h)		;8305   ; la altura de la bola
	ld b,000h		;8308
	cp 028h		;830a   ; ¿por encima de los arboles?
	jr c,pon_los_sprites_de_la_bola		;830c
	ld b,004h		;830e   ; un poco mas grande
	cp 050h		;8310
	jr c,pon_los_sprites_de_la_bola		;8312
	ld b,008h		;8314
	cp 078h		;8316
	jr c,pon_los_sprites_de_la_bola		;8318
	ld b,00ch		;831a   ; la mas grande
	cp 0c8h		;831c
	jr c,pon_los_sprites_de_la_bola		;831e
	ld b,000h		;8320
pon_los_sprites_de_la_bola:
	ld a,(0d01fh)		;8322   ; la linea de la bola en la pantalla
	sub 00ch		;8325   ; el centro de la bola
	call 0004dh		;8327   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(0d01eh)		;832a   ; la columna de la bola en la pantalla
	inc hl			;832d
	sub 003h		;832e
	call 0004dh		;8330   ; BIOS WRTVRM - Writes data in VRAM
	ld a,b			;8333
	inc hl			;8334
	call 0004dh		;8335   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8338
	inc hl			;8339
	ld a,(0d07fh)		;833a   ; la linea de la sombra
	sub 00bh		;833d
	call 0004dh		;833f   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;8342
	ld a,(0d080h)		;8343   ; la columna de la sombra
	sub 002h		;8346
	call 0004dh		;8348   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;834b
	xor a			;834c
	call 0004dh		;834d   ; BIOS WRTVRM - Writes data in VRAM
	ret			;8350
de_campo_a_vista_2:
	push hl			;8351
	ld hl,09cc1h		;8352   ; donde empieza la vista 2
	call resta_donde_empieza		;8355   ; lo que se ve de la vista
	call entre_dieciseis		;8358
	ld (0d01eh),a		;835b   ; la columna de la bola en la pantalla
	pop de			;835e
	ld hl,09cd1h		;835f
	call resta_donde_empieza		;8362   ; lo que se ve de la vista
	call entre_dieciseis		;8365
	ld (0d01fh),a		;8368   ; la linea de la bola en la pantalla
	ret			;836b
de_campo_a_green:
	push hl			;836c
	ld hl,09ce1h		;836d   ; donde empieza el green a lo ancho
	call resta_donde_empieza		;8370   ; lo que se ve de la vista
	call entre_cuatro		;8373
	ld (0d01eh),a		;8376   ; la columna de la bola en la pantalla
	pop de			;8379
	ld hl,09cf3h		;837a   ; donde empieza el green a lo alto
	call resta_donde_empieza		;837d   ; lo que se ve de la vista
	call entre_cuatro		;8380
	ld (0d01fh),a		;8383   ; la linea de la bola en la pantalla
	ret			;8386
resta_donde_empieza:
	push de			;8387
	ld a,(0d012h)		;8388   ; el hoyo, de 1 a 18
	dec a			;838b
	ld c,a			;838c
	ld b,000h		;838d
	add hl,bc			;838f
	ld a,(hl)			;8390   ; el borde de la vista, en este hoyo
	ld h,a			;8391
	ld e,020h		;8392   ; 32 unidades por punto
	call multiplica		;8394   ; H por E
	push hl			;8397
	pop bc			;8398
	pop hl			;8399
	or a			;839a   ; sin acarreo, para restar
	sbc hl,bc		;839b   ; lo que queda desde ahi
	ret			;839d
donde_va_la_sombra:
	cp 0f0h		;839e
	jr nc,sin_sombra		;83a0
	ld l,a			;83a2
	ld h,000h		;83a3
	ld c,00ah		;83a5   ; un decimo de la altura
	call divide		;83a7   ; HL entre C
	ld a,l			;83aa
	add a,b			;83ab
	cp 0a0h		;83ac
	jr c,apunta_la_sombra		;83ae
sin_sombra:
	ld a,0d0h		;83b0   ; empieza en 208
apunta_la_sombra:
	ld (0d07fh),a		;83b2   ; la linea de la sombra
	srl l		;83b5   ; entre 2
	ld a,(0d01eh)		;83b7   ; la columna de la bola en la pantalla
	ld b,a			;83ba
	ld a,l			;83bb
	add a,b			;83bc
	ld (0d080h),a		;83bd   ; la columna de la sombra
	ret			;83c0
entre_cuatro:
	ld c,004h		;83c1
	jr divide_y_coge_lo_bajo		;83c3
entre_dieciseis:
	ld c,010h		;83c5
divide_y_coge_lo_bajo:
	call divide		;83c7   ; HL entre C
	ld a,l			;83ca
	ret			;83cb
entre_treinta_y_dos:		; De sitio en el campo a puntos de la pantalla
	push de			;83cc
	ld c,020h		;83cd   ; 32 unidades por punto
	call divide		;83cf   ; HL entre C
	ld a,l			;83d2
	ld (0d01eh),a		;83d3   ; la columna de la bola en la pantalla
	pop hl			;83d6
	call divide		;83d7   ; HL entre C
	ld a,l			;83da
	ld (0d01fh),a		;83db   ; la linea de la bola en la pantalla
	ret			;83de
vuela_la_bola:
	ld de,0aff3h		;83df
	call toca_un_ruido		;83e2   ; por la voz B
	ld c,0c8h		;83e5   ; entre 200
	ld hl,08650h		;83e7   ; cuanto avanza
	call fuerza_por_lista		;83ea   ; HL, la lista; C, entre cuanto
	ld (0d036h),a		;83ed   ; la velocidad hacia delante
	ld c,064h		;83f0   ; entre 100
	ld hl,08647h		;83f2   ; cuanto sube
	call fuerza_por_lista		;83f5   ; HL, la lista; C, entre cuanto
	ld (0d03ch),a		;83f8   ; la velocidad hacia arriba
	call reparte_la_velocidad		;83fb   ; Segun la direccion, con un poco de azar
sigue_en_el_aire:
	call frena_y_empuja		;83fe
	call pon_los_signos		;8401
	ld hl,(0d044h)		;8404   ; donde esta la bola, a lo ancho
	ld bc,(0d048h)		;8407   ; el paso a lo ancho, con signo
	add hl,bc			;840b
	ld (0d044h),hl		;840c   ; donde esta la bola, a lo ancho
	ld hl,(0d046h)		;840f   ; donde esta la bola, a lo alto
	ld bc,(0d04ah)		;8412   ; el paso a lo alto, con signo
	add hl,bc			;8416
	ld (0d046h),hl		;8417   ; donde esta la bola, a lo alto
	ld hl,0d043h		;841a   ; la altura de la bola
	ld a,(0d03ch)		;841d   ; la velocidad hacia arriba
	dec a			;8420   ; cada paso, un poco menos hacia arriba
	ld (0d03ch),a		;8421   ; la velocidad hacia arriba
	sra a		;8424   ; un cuarto de la velocidad, a la altura
	sra a		;8426
	add a,(hl)			;8428   ; la altura de la bola
	ld (0d043h),a		;8429   ; la altura de la bola
	ld hl,02f30h		;842c   ; pierde casi nada por cuadro
	call frena		;842f   ; H y L, cuanto queda de cada 256
	call si_se_sale_del_campo		;8432
	ld a,(0d041h)		;8435   ; 1, se ha salido del campo; 2, acaba de chocar
	cp 001h		;8438   ; ¿se ha salido?
	jr z,fuera_de_limites		;843a
	call a_puntos_de_la_pantalla		;843c   ; donde se ve
	call pinta_las_bolas		;843f   ; La de cada uno y su sombra
	call que_pisa_la_bola		;8442   ; D, la clase: 1 arbol, 2 y 3 rocas, 4 y 5 fuera, 7 agua, 8 arena, 9 hierba alta, 10 calle
	ld a,d			;8445
	cp 004h		;8446   ; ¿4?
	jr c,choca_en_el_aire		;8448
	cp 006h		;844a
	jr c,fuera_de_limites		;844c
	jr espera_y_mira_la_altura		;844e
choca_en_el_aire:
	ld a,(0d041h)		;8450   ; 1, se ha salido del campo; 2, acaba de chocar
	cp 002h		;8453   ; ¿acaba de chocar?
	jr z,ya_habia_chocado		;8455
	call choca		;8457
	jr espera_y_mira_la_altura		;845a
ya_habia_chocado:
	xor a			;845c   ; a cero
	ld (0d041h),a		;845d   ; 1, se ha salido del campo; 2, acaba de chocar
	jr espera_y_mira_la_altura		;8460
fuera_de_limites:
	call fuera_de_limites_2		;8462   ; "OB", y un golpe mas
	ld a,001h		;8465   ; empieza en 1
	ld (0d042h),a		;8467   ; 1, fuera de limites: repite
	jr ha_caido		;846a
espera_y_mira_la_altura:
	call espera_corta		;846c   ; un momento
	call espera_corta		;846f   ; un momento
	ld a,(0d043h)		;8472   ; la altura de la bola
	cp 0d0h		;8475   ; por debajo del suelo: ha caido
	jr nc,ha_caido		;8477
	jp sigue_en_el_aire		;8479
ha_caido:
	ld a,000h		;847c
	ld (0d041h),a		;847e   ; 1, se ha salido del campo; 2, acaba de chocar
	ret			;8481
fuerza_por_lista:		; HL, la lista; C, entre cuanto
	ld de,(0d026h)		;8482   ; cuanto levanta la bola ese palo
	ld d,000h		;8486
	add hl,de			;8488
	ld e,(hl)			;8489
	ld a,(0d027h)		;848a   ; la fuerza del golpe
	ld h,a			;848d
	call multiplica		;848e   ; H por E
	call divide		;8491   ; HL entre C
	ld a,l			;8494
	ret			;8495
reparte_la_velocidad:		; Segun la direccion, con un poco de azar
	ld de,(0d02ch)		;8496   ; la parte a lo ancho de esa direccion
	call por_el_seno		;849a
	call un_poco_de_azar		;849d   ; Con el putt, nada
	add hl,bc			;84a0
	ld (0d038h),hl		;84a1   ; la velocidad a lo ancho
	ld de,(0d02bh)		;84a4   ; la parte a lo alto de esa direccion
	call por_el_seno		;84a8
	call un_poco_de_azar		;84ab   ; Con el putt, nada
	add hl,bc			;84ae
	ld (0d03ah),hl		;84af   ; la velocidad a lo alto
	call si_cambia_de_sentido		;84b2   ; Otro cuadrante
	call cuando_parar		;84b5
	call pon_el_efecto		;84b8   ; De la velocidad de un eje sale un empujon en el otro
	ret			;84bb
por_el_seno:
	ld a,(0d036h)		;84bc   ; la velocidad hacia delante
	ld h,a			;84bf
	call multiplica		;84c0   ; H por E
	ld c,00ah		;84c3
	call divide		;84c5   ; HL entre C
	ld h,000h		;84c8
	ret			;84ca
frena_y_empuja:
	ld a,(0d03ch)		;84cb   ; la velocidad hacia arriba
	sra a		;84ce   ; uno de cada cuatro pasos
	jr c,paso_de_la_bola		;84d0
	sra a		;84d2   ; entre 2
	jr c,paso_de_la_bola		;84d4
	ld hl,(0d030h)		;84d6   ; lo que empuja a lo ancho
	ld bc,(0d038h)		;84d9   ; la velocidad a lo ancho
	add hl,bc			;84dd
	ld (0d038h),hl		;84de   ; la velocidad a lo ancho
	ld hl,(0d032h)		;84e1   ; lo que empuja a lo alto
	ld bc,(0d03ah)		;84e4   ; la velocidad a lo alto
	add hl,bc			;84e8
	ld (0d03ah),hl		;84e9   ; la velocidad a lo alto
	call si_cambia_de_sentido		;84ec   ; Otro cuadrante
paso_de_la_bola:
	ld c,002h		;84ef
	ld hl,(0d038h)		;84f1   ; la velocidad a lo ancho
	call divide_con_signo		;84f4   ; sin perder el signo
	ld (0d03dh),hl		;84f7   ; lo que avanza a lo ancho
	ld hl,(0d03ah)		;84fa   ; la velocidad a lo alto
	call divide_con_signo		;84fd   ; sin perder el signo
	ld (0d03fh),hl		;8500   ; lo que avanza a lo alto
	ret			;8503
divide_con_signo:
	bit 7,h		;8504
	jr z,es_positivo		;8506
	call cambia_de_signo		;8508   ; al reves
	call divide		;850b   ; HL entre C
	ld h,000h		;850e
	call cambia_de_signo		;8510   ; al reves
	ret			;8513
es_positivo:
	call divide		;8514   ; HL entre C
	ld h,000h		;8517
	ret			;8519
frena_por_igual:		; El eje mas rapido pierde mas
	ld a,(0d0e5h)		;851a   ; la velocidad a lo ancho, para comparar
	ld b,a			;851d
	ld a,(0d0e6h)		;851e   ; la velocidad a lo alto, para comparar
	ld c,a			;8521
	cp b			;8522   ; cual es mayor
	jr c,al_reves		;8523
	push bc			;8525
	ld de,(0d03ah)		;8526   ; la velocidad a lo alto
	call por_un_tanto		;852a
	ld (0d03ah),hl		;852d   ; la velocidad a lo alto
	pop de			;8530
	ex de,hl			;8531
	call por_un_tanto		;8532
	ld (0d038h),hl		;8535   ; la velocidad a lo ancho
	ret			;8538
al_reves:
	ld a,b			;8539
	ld b,c			;853a
	ld c,a			;853b
	push bc			;853c
	ld de,(0d038h)		;853d   ; la velocidad a lo ancho
	call por_un_tanto		;8541
	ld (0d038h),hl		;8544   ; la velocidad a lo ancho
	pop de			;8547
	ex de,hl			;8548
	call por_un_tanto		;8549
	ld (0d03ah),hl		;854c   ; la velocidad a lo alto
	ret			;854f
frena:		; H y L, cuanto queda de cada 256
	push hl			;8550
	ld de,(0d038h)		;8551   ; la velocidad a lo ancho
	call por_un_tanto		;8555
	ld (0d038h),hl		;8558   ; la velocidad a lo ancho
	pop hl			;855b
	ld de,(0d03ah)		;855c   ; la velocidad a lo alto
	call por_un_tanto		;8560
	ld (0d03ah),hl		;8563   ; la velocidad a lo alto
	ret			;8566
por_un_tanto:
	push hl			;8567
	call multiplica		;8568   ; H por E
	pop bc			;856b
	call divide		;856c   ; HL entre C
	ld h,000h		;856f
	ret			;8571
pon_los_signos:
	ld hl,08659h		;8572   ; signos de cada cuadrante
	ld bc,(0d02dh)		;8575   ; el cuadrante hacia donde va la bola
	ld b,000h		;8579
	dec c			;857b
	sla c		;857c   ; por 2
	add hl,bc			;857e
	ld de,(0d03dh)		;857f   ; lo que avanza a lo ancho
	call con_su_signo		;8583
	ld (0d048h),de		;8586   ; el paso a lo ancho, con signo
	inc hl			;858a
	ld de,(0d03fh)		;858b   ; lo que avanza a lo alto
	call con_su_signo		;858f
	ld (0d04ah),de		;8592   ; el paso a lo alto, con signo
	ret			;8596
con_su_signo:
	ld a,(hl)			;8597
	or a			;8598
	ret z			;8599
	ex de,hl			;859a
	call cambia_de_signo		;859b   ; al reves
	ex de,hl			;859e
	ret			;859f
si_cambia_de_sentido:		; Otro cuadrante
	ld hl,(0d038h)		;85a0   ; la velocidad a lo ancho
	ld de,0ff01h		;85a3   ; se ha pasado de cero?
	call 00020h		;85a6   ; BIOS DCOMPR - Compares HL with DE
	jr c,y_a_lo_alto		;85a9
	call cambia_de_signo		;85ab   ; al reves
	ld (0d038h),hl		;85ae   ; la velocidad a lo ancho
	ld a,(0d02dh)		;85b1   ; el cuadrante hacia donde va la bola
	bit 0,a		;85b4
	jr z,el_de_al_lado		;85b6
	inc a			;85b8
	jr apunta_el_cuadrante		;85b9
el_de_al_lado:
	dec a			;85bb
apunta_el_cuadrante:
	ld (0d02dh),a		;85bc   ; el cuadrante hacia donde va la bola
	call cuando_parar		;85bf
	call que_empuja_a_la_bola		;85c2   ; El viento; en el green y con el putt, la cuesta
	call suma_el_efecto		;85c5
y_a_lo_alto:
	ld hl,(0d03ah)		;85c8   ; la velocidad a lo alto
	ld de,0ff01h		;85cb
	call 00020h		;85ce   ; BIOS DCOMPR - Compares HL with DE
	ret c			;85d1
	call cambia_de_signo		;85d2   ; al reves
	ld (0d03ah),hl		;85d5   ; la velocidad a lo alto
	ld hl,(0d02dh)		;85d8   ; el cuadrante hacia donde va la bola
	ld a,005h		;85db   ; el cuadrante de enfrente
	sub l			;85dd
	ld (0d02dh),a		;85de   ; el cuadrante hacia donde va la bola
	call cuando_parar		;85e1
	call que_empuja_a_la_bola		;85e4   ; El viento; en el green y con el putt, la cuesta
	call suma_el_efecto		;85e7
	ret			;85ea
cuando_parar:
	ld hl,0d02ch		;85eb   ; la parte a lo ancho de esa direccion
	ld a,(0d038h)		;85ee   ; la velocidad a lo ancho
	ld (0d0e5h),a		;85f1   ; la velocidad a lo ancho, para comparar
	ld e,a			;85f4
	ld a,(0d03ah)		;85f5   ; la velocidad a lo alto
	ld (0d0e6h),a		;85f8   ; la velocidad a lo alto, para comparar
	cp e			;85fb   ; la mayor de las dos
	jr c,por_la_mayor		;85fc
	ld hl,0d02bh		;85fe   ; la parte a lo alto de esa direccion
por_la_mayor:
	ld e,(hl)			;8601   ; la parte a lo alto de esa direccion
	ld h,04bh		;8602
	call multiplica		;8604   ; H por E
	ld c,064h		;8607
	call divide		;8609   ; HL entre C
	ld a,l			;860c
	cp 00ah		;860d   ; como poco, diez
	jr nc,apunta_cuando		;860f
	ld a,00ah		;8611   ; empieza en 10
apunta_cuando:
	ld (0d07dh),a		;8613   ; cuando se para la bola, o cual es mayor
	ret			;8616
cambia_de_signo:
	push de			;8617
	ld de,00000h		;8618
	ex de,hl			;861b
	and a			;861c
	sbc hl,de		;861d   ; cero menos HL
	pop de			;861f
	ret			;8620
un_poco_de_azar:		; Con el putt, nada
	push af			;8621
	ld a,(0d025h)		;8622   ; el palo: 0 a 9
	cp 009h		;8625   ; ¿el putt?
	jr nz,del_registro_R		;8627
	ld bc,00000h		;8629
	pop af			;862c
	ret			;862d
del_registro_R:
	ld b,000h		;862e
	ld a,r		;8630   ; los cinco bits de arriba
	srl a		;8632   ; entre 32
	srl a		;8634
	srl a		;8636
	srl a		;8638
	srl a		;863a
	jr c,ponlo		;863c
	jr z,ponlo		;863e
	neg		;8640   ; o para el otro lado
	ld b,0ffh		;8642
ponlo:
	ld c,a			;8644
	pop af			;8645
	ret			;8646

; ----------------------------------------------------------------------
; DATOS cuanto_sube_cada_palo: Nueve palos; el decimo es el putt
;   0x8647..0x8650  (9 bytes)
DATA_cuanto_sube_cada_palo:
	defb 032h,039h,040h,047h,04dh,052h,057h,05bh,05eh	; 8647  29@GMRW[^

; ----------------------------------------------------------------------
; DATOS cuanto_avanza_cada_palo
;   0x8650..0x8659  (9 bytes)
DATA_cuanto_avanza_cada_palo:
	defb 057h,052h,04dh,047h,040h,039h,032h,02ah,022h	; 8650  WRMG@92*"

; ----------------------------------------------------------------------
; DATOS signos_de_cada_cuadrante
;   0x8659..0x8661  (8 bytes)
DATA_signos_de_cada_cuadrante:
	defb 000h,001h,001h,001h,001h,000h,000h,000h	; 8659  ........

; ======================================================================
; CODIGO 0x8661..0x879d  (316 bytes)
; ======================================================================


rueda:
	xor a			;8661   ; a cero
	ld (0d043h),a		;8662   ; la altura de la bola
	call a_puntos_de_la_pantalla		;8665   ; donde se ve
	ld a,(0d025h)		;8668   ; el palo: 0 a 9
	cp 009h		;866b   ; ¿el putt?
	jr nz,sigue_rodando		;866d
	ld hl,(0d027h)		;866f   ; la fuerza del golpe
	ld (0d036h),hl		;8672   ; la velocidad hacia delante
	call reparte_la_velocidad		;8675   ; Segun la direccion, con un poco de azar
sigue_rodando:
	call paso_rodando		;8678
	ld a,(0d04dh)		;867b   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	cp 003h		;867e   ; ¿en el green?
	jr nz,un_paso_rodando		;8680
	call suma_la_cuesta		;8682
un_paso_rodando:
	call a_la_mitad		;8685
	call pon_los_signos		;8688
	ld hl,(0d048h)		;868b   ; el paso a lo ancho, con signo
	ld bc,(0d044h)		;868e   ; donde esta la bola, a lo ancho
	add hl,bc			;8692
	ld (0d044h),hl		;8693   ; donde esta la bola, a lo ancho
	ld hl,(0d04ah)		;8696   ; el paso a lo alto, con signo
	ld bc,(0d046h)		;8699   ; donde esta la bola, a lo alto
	add hl,bc			;869d
	ld (0d046h),hl		;869e   ; donde esta la bola, a lo alto
	call si_se_sale_del_campo		;86a1
	call a_puntos_de_la_pantalla		;86a4   ; donde se ve
	call pinta_las_bolas		;86a7   ; La de cada uno y su sombra
	ld a,(0d041h)		;86aa   ; 1, se ha salido del campo; 2, acaba de chocar
	cp 001h		;86ad   ; ¿se ha salido?
	jr z,fuera_rodando		;86af
	ld a,(0d04dh)		;86b1   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	cp 003h		;86b4   ; ¿en el green?
	jr nz,mira_si_entra		;86b6
	call espera_corta		;86b8   ; un momento
mira_si_entra:
	call espera_corta		;86bb   ; un momento
	ld hl,(0d038h)		;86be   ; la velocidad a lo ancho
	ld de,00060h		;86c1   ; demasiado deprisa, se la salta
	call 00020h		;86c4   ; BIOS DCOMPR - Compares HL with DE
	jr nc,frena_la_hierba		;86c7
	ld hl,(0d03ah)		;86c9   ; la velocidad a lo alto
	ld de,00060h		;86cc
	call 00020h		;86cf   ; BIOS DCOMPR - Compares HL with DE
	jr nc,frena_la_hierba		;86d2
	call ha_entrado_en_el_hoyo		;86d4   ; esta encima?
	ld a,(0d04eh)		;86d7   ; 1, la bola ha entrado
	or a			;86da   ; ¿ha entrado?
	jr nz,quieta		;86db
frena_la_hierba:
	ld hl,05455h		;86dd   ; en la calle pierde poco
	call frena_por_igual		;86e0   ; El eje mas rapido pierde mas
	call que_pisa_la_bola		;86e3   ; D, la clase: 1 arbol, 2 y 3 rocas, 4 y 5 fuera, 7 agua, 8 arena, 9 hierba alta, 10 calle
	ld a,d			;86e6
	cp 004h		;86e7   ; ¿4?
	jr c,choca_rodando		;86e9
	cp 007h		;86eb
	jr c,fuera_rodando		;86ed
	jr z,al_agua		;86ef
	cp 008h		;86f1
	jr z,a_la_arena		;86f3
	cp 009h		;86f5
	call z,hierba_alta		;86f7
	jr se_para		;86fa
choca_rodando:
	ld a,(0d041h)		;86fc   ; 1, se ha salido del campo; 2, acaba de chocar
	cp 002h		;86ff   ; ¿acaba de chocar?
	jr z,ya_habia_chocado_2		;8701
	call choca		;8703
	jr se_para		;8706
ya_habia_chocado_2:
	xor a			;8708   ; a cero
	ld (0d041h),a		;8709   ; 1, se ha salido del campo; 2, acaba de chocar
	jr se_para		;870c
fuera_rodando:
	call fuera_de_limites_2		;870e   ; "OB", y un golpe mas
	jr repite_el_golpe		;8711
al_agua:
	call cae_al_agua		;8713   ; "POND": un golpe mas, y sale de la orilla
	jr quieta		;8716
a_la_arena:
	call cae_en_la_arena		;8718
	jr quieta		;871b
repite_el_golpe:
	ld a,001h		;871d   ; empieza en 1
	ld (0d042h),a		;871f   ; 1, fuera de limites: repite
	jr quieta		;8722
se_para:
	ld hl,0d07dh		;8724   ; cuando se para la bola, o cual es mayor
	ld a,(0d038h)		;8727   ; la velocidad a lo ancho
	cp (hl)			;872a   ; mas despacio que eso, se para
	jp nc,sigue_rodando		;872b
	ld a,(0d03ah)		;872e   ; la velocidad a lo alto
	cp (hl)			;8731
	jp nc,sigue_rodando		;8732
	call que_pisa_la_bola		;8735   ; D, la clase: 1 arbol, 2 y 3 rocas, 4 y 5 fuera, 7 agua, 8 arena, 9 hierba alta, 10 calle
	ld a,d			;8738
	cp 002h		;8739   ; si se para en las rocas
	jr z,fuera_rodando		;873b
	cp 003h		;873d
	jr z,fuera_rodando		;873f
	call espera_de_nueve		;8741   ; un rato
quieta:
	xor a			;8744   ; a cero
	ld (0d041h),a		;8745   ; 1, se ha salido del campo; 2, acaba de chocar
	call calla_todo		;8748   ; silencio
	ret			;874b
paso_rodando:
	ld hl,(0d038h)		;874c   ; la velocidad a lo ancho
	ld c,004h		;874f
	call divide_con_signo		;8751   ; sin perder el signo
	ld (0d03dh),hl		;8754   ; lo que avanza a lo ancho
	ld hl,(0d03ah)		;8757   ; la velocidad a lo alto
	call divide_con_signo		;875a   ; sin perder el signo
	ld (0d03fh),hl		;875d   ; lo que avanza a lo alto
	ret			;8760
suma_la_cuesta:
	ld hl,(0d03dh)		;8761   ; lo que avanza a lo ancho
	ld bc,(0d030h)		;8764   ; lo que empuja a lo ancho
	add hl,bc			;8768
	ld (0d03dh),hl		;8769   ; lo que avanza a lo ancho
	ld hl,(0d03fh)		;876c   ; lo que avanza a lo alto
	ld bc,(0d032h)		;876f   ; lo que empuja a lo alto
	add hl,bc			;8773
	ld (0d03fh),hl		;8774   ; lo que avanza a lo alto
	ret			;8777
a_la_mitad:
	ld c,002h		;8778
	ld hl,(0d03dh)		;877a   ; lo que avanza a lo ancho
	call divide_con_signo		;877d   ; sin perder el signo
	ld (0d03dh),hl		;8780   ; lo que avanza a lo ancho
	ld hl,(0d03fh)		;8783   ; lo que avanza a lo alto
	call divide_con_signo		;8786   ; sin perder el signo
	ld (0d03fh),hl		;8789   ; lo que avanza a lo alto
	ret			;878c
multiplica:		; H por E
	push bc			;878d
	push de			;878e
	ld d,000h		;878f
	ld l,d			;8791
	ld b,008h		;8792
otro_bit:
	add hl,hl			;8794   ; por 2
	jr nc,siguiente_bit		;8795
	add hl,de			;8797
siguiente_bit:
	djnz otro_bit		;8798
	pop de			;879a
	pop bc			;879b
	ret			;879c

; ----------------------------------------------------------------------
; DATOS multiplica_sin_usar: Dos numeros de 16 bits. No la llama nadie
;   0x879d..0x87b5  (24 bytes)
DATA_multiplica_sin_usar:
	defb 0f5h,0c5h,021h,000h,000h,03eh,010h,029h,0ebh,0edh,06ah,0ebh,030h,004h,009h,030h	; 879d  ..!..>.)..j.0..0
	defb 001h,013h,03dh,020h,0f2h,0c1h,0f1h,0c9h	; 87ad  ..= ....

; ======================================================================
; CODIGO 0x87b5..0x886b  (182 bytes)
; ======================================================================


divide:		; HL entre C
	push af			;87b5
	push bc			;87b6
	ld b,008h		;87b7
	xor a			;87b9
otro_bit_2:
	adc hl,hl		;87ba
	ld a,h			;87bc
	jr c,cabe		;87bd
	cp c			;87bf
	jr c,no_cabe		;87c0
cabe:
	sub c			;87c2
	ld h,a			;87c3
	xor a			;87c4
no_cabe:
	ccf			;87c5
	djnz otro_bit_2		;87c6   ; ocho veces
	rl l		;87c8
	pop bc			;87ca
	pop af			;87cb
	ret			;87cc
raiz_cuadrada:		; De HL
	push bc			;87cd
	ld bc,00000h		;87ce
	scf			;87d1
otra_resta:
	sbc hl,bc		;87d2   ; quita 1, 3, 5, 7...
	jr c,ya_esta		;87d4
	sbc hl,bc		;87d6
	jr c,ya_esta		;87d8
	inc bc			;87da   ; y cuenta cuantas
	jr otra_resta		;87db
ya_esta:
	push bc			;87dd
	pop hl			;87de
	pop bc			;87df
	ret			;87e0
que_pisa_la_bola:		; D, la clase: 1 arbol, 2 y 3 rocas, 4 y 5 fuera, 7 agua, 8 arena, 9 hierba alta, 10 calle
	ld a,(0d04dh)		;87e1   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	cp 003h		;87e4   ; ¿en el green?
	jr z,en_el_green_no_hay_nada		;87e6
	ld de,(0d01ch)		;87e8   ; la linea de la bola, en puntos
	ld a,(0d01bh)		;87ec   ; la columna de la bola, en puntos
	ld hl,0c000h		;87ef   ; el mapa del hoyo, caracter a caracter
	call casilla_de_un_sitio		;87f2   ; HL mas A y E
	ld a,(hl)			;87f5
	ld (0d04ch),a		;87f6   ; el caracter que hay debajo de la bola
	ld d,00ah		;87f9
	ld a,(0d043h)		;87fb   ; la altura de la bola
	cp 0c8h		;87fe   ; ¿por debajo del suelo?
	jr nc,en_el_suelo		;8800
	cp 028h		;8802   ; por encima de todo
	ret nc			;8804
	ld hl,08872h		;8805
	call mira_una_clase		;8808   ; es de esas?
	ld hl,08885h		;880b
	call mira_una_clase		;880e   ; es de esas?
	cp 014h		;8811
	ret nc			;8813
	ld hl,0887dh		;8814
	call mira_una_clase		;8817   ; es de esas?
	ld hl,0888bh		;881a
	call mira_una_clase		;881d   ; es de esas?
	cp 010h		;8820
	ret nc			;8822
	ld a,r		;8823   ; los arboles, no siempre
	cp 04fh		;8825
	jr nc,cerca_del_suelo		;8827
	ld hl,0886bh		;8829   ; que es cada caracter
	call mira_una_clase		;882c   ; es de esas?
cerca_del_suelo:
	ld a,(0d043h)		;882f   ; la altura de la bola
	cp 001h		;8832   ; ¿en el suelo?
	ret nc			;8834
en_el_suelo:
	ld hl,08891h		;8835
	ld bc,00300h		;8838   ; las tres clases de abajo
otra_clase:
	call mira_una_clase		;883b   ; es de esas?
	djnz otra_clase		;883e
	ld a,(0d04ch)		;8840   ; el caracter que hay debajo de la bola
	ld hl,088b3h		;8843
	ld e,(hl)			;8846
	cp e			;8847   ; entre el primero...
	ret nc			;8848
	inc hl			;8849
	ld e,(hl)			;884a
	cp e			;884b   ; ...y el ultimo
	ret c			;884c
	ld d,009h		;884d
	ret			;884f
en_el_green_no_hay_nada:
	ld d,00ah		;8850
	ret			;8852
mira_una_clase:
	push bc			;8853
	push af			;8854
	ld c,(hl)			;8855
	inc hl			;8856
	ld b,(hl)			;8857
	ld a,(0d04ch)		;8858   ; el caracter que hay debajo de la bola
otro_caracter:
	inc hl			;885b
	ld e,(hl)			;885c   ; un caracter de la clase
	cp e			;885d   ; es ese?
	jr z,es_de_esa		;885e
	djnz otro_caracter		;8860
	pop af			;8862
	pop bc			;8863
	inc hl			;8864
	ret			;8865
es_de_esa:
	pop af			;8866
	ld d,c			;8867
	pop bc			;8868
	pop hl			;8869
	ret			;886a

; ----------------------------------------------------------------------
; DATOS que_es_cada_caracter: Por clases: la clase, cuantos y cuales. Arboles,
;   rocas, fuera de limites, agua, arena y hierba alta
;   0x886b..0x88b5  (74 bytes)
DATA_que_es_cada_caracter:
	defb 001h,005h,096h,097h,098h,099h,09ah,002h,009h,08ah,08ch,08dh,090h,091h,092h,093h	; 886b  ................
	defb 094h,095h,003h,006h,080h,082h,083h,086h,087h,088h,004h,004h,089h,08bh,08eh,08fh	; 887b  ................
	defb 005h,004h,07fh,081h,084h,085h,006h,001h,09bh,007h,00dh,072h,073h,074h,075h,076h	; 888b  ...........rstuv
	defb 077h,078h,079h,07ah,07bh,07ch,07dh,07eh,008h,00eh,064h,065h,066h,067h,068h,069h	; 889b  wxyz{|}~..defghi
	defb 06ah,06bh,06ch,06dh,06eh,06fh,070h,071h,05ch,050h	; 88ab  jklmnopq\P

; ======================================================================
; CODIGO 0x88b5..0x8a01  (332 bytes)
; ======================================================================


si_se_sale_del_campo:
	ld hl,(0d044h)		;88b5   ; donde esta la bola, a lo ancho
	ld de,02000h		;88b8   ; 256 puntos
	call 00020h		;88bb   ; BIOS DCOMPR - Compares HL with DE
	jr c,a_lo_alto_2		;88be
	jr se_ha_salido		;88c0
a_lo_alto_2:
	ld hl,(0d046h)		;88c2   ; donde esta la bola, a lo alto
	ld de,01400h		;88c5   ; 160 puntos
	call 00020h		;88c8   ; BIOS DCOMPR - Compares HL with DE
	jr c,que_vista_toca		;88cb
se_ha_salido:
	ld a,001h		;88cd   ; empieza en 1
	ld (0d041h),a		;88cf   ; 1, se ha salido del campo; 2, acaba de chocar
	ld a,0d0h		;88d2   ; empieza en 208
	ld (0d01fh),a		;88d4   ; la linea de la bola en la pantalla
	jp altura_y_sombra		;88d7
que_vista_toca:
	call que_vista_le_toca		;88da   ; El green, si esta cerca; si no, el campo entero
	ld hl,0d005h		;88dd   ; a que distancia ve el campo el primero: 1 entero, 2 mas cerca, 3 el green
	ld a,(0d013h)		;88e0   ; a quien le toca
	cp 001h		;88e3   ; ¿el primero?
	jr z,cambia_la_vista		;88e5
	ld hl,0d00ch		;88e7   ; a que distancia ve el campo el segundo
cambia_la_vista:
	ld a,(0d04dh)		;88ea   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	cp (hl)			;88ed   ; a que distancia ve el campo el segundo
	jr nc,la_misma_vista		;88ee
	call pinta_el_campo		;88f0
	ret			;88f3
la_misma_vista:
	ld a,(hl)			;88f4
	ld (0d04dh),a		;88f5   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	ret			;88f8
ha_entrado_en_el_hoyo:
	ld a,(0d019h)		;88f9   ; la columna de la bandera, en puntos
	ld bc,(0d044h)		;88fc   ; donde esta la bola, a lo ancho
	call cerca_del_agujero		;8900   ; a lo ancho
	ret c			;8903
	ld a,(0d01ah)		;8904   ; la linea de la bandera, en puntos
	ld bc,(0d046h)		;8907   ; donde esta la bola, a lo alto
	call cerca_del_agujero		;890b   ; y a lo alto
	ret c			;890e
	ld a,001h		;890f   ; empieza en 1
	ld (0d04eh),a		;8911   ; 1, la bola ha entrado
	ld ix,0d007h		;8914   ; donde esta la bola del primero, a lo ancho
	ld a,(0d013h)		;8918   ; a quien le toca
	cp 001h		;891b   ; ¿el primero?
	jr z,deja_la_bola_en_el_hoyo		;891d
	ld ix,0d00eh		;891f   ; donde esta la bola del segundo, a lo ancho
deja_la_bola_en_el_hoyo:
	ld e,020h		;8923   ; 32 unidades por punto
	ld a,(0d019h)		;8925   ; la columna de la bandera, en puntos
	ld h,a			;8928
	call multiplica		;8929   ; H por E
	ld (ix+000h),l		;892c
	ld (ix+001h),h		;892f
	ld a,(0d01ah)		;8932   ; la linea de la bandera, en puntos
	ld h,a			;8935
	call multiplica		;8936   ; H por E
	ld (ix+002h),l		;8939
	ld (ix+003h),h		;893c
	ld de,0b0fbh		;893f
	call toca_un_ruido		;8942   ; por la voz B
	ld a,0d0h		;8945   ; empieza en 208
	ld (0d01fh),a		;8947   ; la linea de la bola en la pantalla
	call altura_y_sombra		;894a
apunta_los_golpes:		; En la tarjeta, y el letrero de como ha quedado
	ld de,0d004h		;894d   ; los golpes del primero en este hoyo
	ld hl,0d053h		;8950   ; la tarjeta del primero
	ld a,(0d013h)		;8953   ; a quien le toca
	cp 001h		;8956   ; ¿el primero?
	jr z,en_su_casilla		;8958
	ld de,0d00bh		;895a   ; los golpes del segundo en este hoyo
	ld hl,0d065h		;895d   ; la tarjeta del segundo
en_su_casilla:
	ld a,(0d012h)		;8960   ; el hoyo, de 1 a 18
	dec a			;8963
	ld c,a			;8964
	ld b,000h		;8965
	add hl,bc			;8967
	ld a,(de)			;8968
	cp 064h		;8969   ; mas de 99, 99
	jr c,escribela		;896b
	ld a,063h		;896d
escribela:
	ld (hl),a			;896f
	push af			;8970
	inc de			;8971
	inc de			;8972
	ld a,001h		;8973
	ld (de),a			;8975
	ld a,(0d04eh)		;8976   ; 1, la bola ha entrado
	cp 000h		;8979   ; ¿ha entrado?
	jr nz,mira_el_par		;897b
	pop af			;897d
	ld hl,0b170h		;897e
	ld bc,0b177h		;8981
	ld de,0b17eh		;8984
	call toca_tres_voces		;8987   ; la musica
	ld hl,08a31h		;898a
	jr ponlo_y_espera		;898d
mira_el_par:
	pop af			;898f
	ld hl,08a01h		;8990   ; letreros de como ha quedado
	cp 001h		;8993   ; hoyo en uno
	jr z,musica_de_lujo		;8995
	push hl			;8997
	ld hl,09d29h		;8998   ; el par
	add hl,bc			;899b
	ld b,a			;899c
	ld a,(hl)			;899d
	ld de,00008h		;899e
	pop hl			;89a1
	sub b			;89a2
	jr c,sobre_par		;89a3
	jr z,justo_el_par		;89a5
	ld b,a			;89a7
otro_letrero:
	add hl,de			;89a8
	djnz otro_letrero		;89a9
musica_de_lujo:
	push hl			;89ab
	ld hl,0b0c6h		;89ac
	ld bc,0b0dah		;89af
	ld de,0b109h		;89b2
	call toca_tres_voces		;89b5   ; la musica
	pop hl			;89b8
ponlo_y_espera:
	ld (0d028h),hl		;89b9   ; el letrero que se pinta
	call letrero_que_parpadea		;89bc   ; tres veces
	call espera_de_nueve		;89bf   ; un rato
	call espera_de_nueve		;89c2   ; un rato
	ret			;89c5
sobre_par:
	ld hl,0b170h		;89c6
	ld bc,0b177h		;89c9
	ld de,0b17eh		;89cc
	call toca_tres_voces		;89cf   ; la musica
	ld hl,08a29h		;89d2
	jr ponlo_y_espera		;89d5
justo_el_par:
	ld hl,0b143h		;89d7
	ld bc,0b152h		;89da
	ld de,0b161h		;89dd
	call toca_tres_voces		;89e0   ; la musica
	ld hl,08a21h		;89e3
	jr ponlo_y_espera		;89e6
cerca_del_agujero:
	push bc			;89e8
	ld e,020h		;89e9   ; 32 unidades por punto
	ld h,a			;89eb
	call multiplica		;89ec   ; H por E
	ld bc,00018h		;89ef   ; menos de un punto
	add hl,bc			;89f2
	pop bc			;89f3
	and a			;89f4
	sbc hl,bc		;89f5
	ret c			;89f7
	push hl			;89f8
	pop bc			;89f9
	ld hl,00014h		;89fa
	and a			;89fd
	sbc hl,bc		;89fe
	ret			;8a00

; ----------------------------------------------------------------------
; DATOS letreros_de_como_ha_quedado: "HOLEIN 1", "BIRDIE", "EAGLE",
;   "ALBATROS", "PAR", "HOLE IN" y "HOLE OUT"
;   0x8a01..0x8a39  (56 bytes)
DATA_letreros_de_como_ha_quedado:
	defb 0b1h,0b8h,0b5h,0aeh,0b2h,0b7h,000h,0a1h,000h,0abh,0b2h,0bbh,0adh,0b2h,0aeh,000h	; 8a01  ................
	defb 000h,0aeh,0aah,0b0h,0b5h,0aeh,000h,000h,0aah,0b5h,0abh,0aah,0bdh,0bbh,0b8h,0bch	; 8a11  ................
	defb 000h,0b9h,0aah,0bbh,000h,000h,000h,000h,0b1h,0b8h,0b5h,0aeh,000h,0b2h,0b7h,000h	; 8a21  ................
	defb 0b1h,0b8h,0b5h,0aeh,000h,0b8h,0beh,0bdh	; 8a31  ........

; ======================================================================
; CODIGO 0x8a39..0x8aa2  (105 bytes)
; ======================================================================


elige_el_palo:
	ld hl,0d005h		;8a39   ; a que distancia ve el campo el primero: 1 entero, 2 mas cerca, 3 el green
	ld a,(0d013h)		;8a3c   ; a quien le toca
	cp 001h		;8a3f   ; ¿el primero?
	jr z,en_el_green_el_putt		;8a41
	ld hl,0d00ch		;8a43   ; a que distancia ve el campo el segundo
en_el_green_el_putt:
	ld a,(hl)			;8a46   ; el par
	cp 003h		;8a47
	jr nz,el_que_quiera		;8a49
	ld a,009h		;8a4b   ; empieza en 9
	ld (0d025h),a		;8a4d   ; el palo: 0 a 9
	jr $+83		;8a50
el_que_quiera:
	ld a,000h		;8a52
	ld (0d025h),a		;8a54   ; el palo: 0 a 9
	ld hl,08ae9h		;8a57   ; letrero SET CLUB
	ld (0d028h),hl		;8a5a   ; el letrero que se pinta
	call letrero_que_parpadea		;8a5d   ; tres veces
	ld de,0b041h		;8a60
	call toca_un_ruido		;8a63   ; por la voz B
ensena_el_palo:
	call pon_el_palo		;8a66   ; Su fuerza, su altura y sus letras
mira_la_palanca_del_palo:
	call mira_la_suya		;8a69   ; A: 0, el boton; FFh, nada; o la direccion
	call parpadea_la_bola		;8a6c   ; mientras, la bola parpadea
	or a			;8a6f
	ret z			;8a70
	cp 003h		;8a71
	jr z,el_siguiente		;8a73
	cp 007h		;8a75
	jr z,el_de_antes		;8a77
	jr mira_la_palanca_del_palo		;8a79
el_siguiente:
	ld a,(0d025h)		;8a7b   ; el palo: 0 a 9
	inc a			;8a7e
	cp 00ah		;8a7f
	jr nz,apunta_el_palo		;8a81
	ld a,000h		;8a83
	jr apunta_el_palo		;8a85
el_de_antes:
	ld a,(0d025h)		;8a87   ; el palo: 0 a 9
	dec a			;8a8a
	cp 0ffh		;8a8b
	jr nz,apunta_el_palo		;8a8d
	ld a,009h		;8a8f   ; empieza en 9
apunta_el_palo:
	ld (0d025h),a		;8a91   ; el palo: 0 a 9
	ld de,00800h		;8a94
espera_entre_palos:
	call parpadea_la_bola		;8a97   ; mientras, la bola parpadea
	dec de			;8a9a
	ld a,d			;8a9b
	or e			;8a9c
	jr nz,espera_entre_palos		;8a9d
	jp ensena_el_palo		;8a9f

; ----------------------------------------------------------------------
; DATOS resto_suelto_1: Un RET
;   0x8aa2..0x8aa3  (1 bytes)
DATA_resto_suelto_1:
	defb 0c9h	; 8aa2

; ======================================================================
; CODIGO 0x8aa3..0x8ad5  (50 bytes)
; ======================================================================


pon_el_palo:		; Su fuerza, su altura y sus letras
	ld bc,(0d025h)		;8aa3   ; el palo: 0 a 9
	ld b,000h		;8aa7
	ld hl,08ad5h		;8aa9   ; fuerza de cada palo
	add hl,bc			;8aac
	ld a,(hl)			;8aad
	ld (0d027h),a		;8aae   ; la fuerza del golpe
	ld hl,08adfh		;8ab1   ; altura de cada palo
	add hl,bc			;8ab4
	ld a,(hl)			;8ab5
	ld (0d026h),a		;8ab6   ; cuanto levanta la bola ese palo
	ld a,(0d025h)		;8ab9   ; el palo: 0 a 9
	sla a		;8abc
	ld c,a			;8abe
	ld b,000h		;8abf
	ld hl,08af1h		;8ac1   ; letras de cada palo
	add hl,bc			;8ac4
	push hl			;8ac5
	pop bc			;8ac6
	ld a,(bc)			;8ac7
	ld hl,03ac7h		;8ac8   ; el dibujo del sprite 22
	call 0004dh		;8acb   ; BIOS WRTVRM - Writes data in VRAM
	inc bc			;8ace
	inc hl			;8acf
	ld a,(bc)			;8ad0
	call 0004dh		;8ad1   ; BIOS WRTVRM - Writes data in VRAM
	ret			;8ad4

; ----------------------------------------------------------------------
; DATOS fuerza_de_cada_palo: Del driver al putt
;   0x8ad5..0x8adf  (10 bytes)
DATA_fuerza_de_cada_palo:
	defb 037h,034h,031h,02eh,02ch,02ah,028h,026h,024h,012h	; 8ad5  741.,*(&$.

; ----------------------------------------------------------------------
; DATOS altura_de_cada_palo: Cual de las otras listas
;   0x8adf..0x8ae9  (10 bytes)
DATA_altura_de_cada_palo:
	defb 000h,001h,002h,003h,004h,005h,006h,007h,008h,0ffh	; 8adf  ..........

; ----------------------------------------------------------------------
; DATOS letrero_SET_CLUB
;   0x8ae9..0x8af1  (8 bytes)
DATA_letrero_SET_CLUB:
	defb 0bch,0aeh,0bdh,000h,0ach,0b5h,0beh,0abh	; 8ae9  ........

; ----------------------------------------------------------------------
; DATOS letras_de_cada_palo: W1, W3, I1, I3, I5, I7, I9, PW, SW y PT
;   0x8af1..0x8b05  (20 bytes)
DATA_letras_de_cada_palo:
	defb 0c0h,0a1h,0c0h,0a3h,0b2h,0a1h,0b2h,0a3h,0b2h,0a5h,0b2h,0a7h,0b2h,0a9h,0b9h,0c0h	; 8af1  ................
	defb 0bch,0c0h,0b9h,0bdh	; 8b01

; ----------------------------------------------------------------------
; DATOS dibujos_de_los_caracteres
;   0x8b05..0x919d  (1688 bytes)
DATA_dibujos_de_los_caracteres:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,040h,009h,000h,022h,000h,088h	; 8b05  ..........@.."..
	defb 0c0h,0f0h,0fch,0f0h,0c0h,080h,080h,080h,021h,088h,018h,03ch,03ch,018h,022h,088h	; 8b15  ........!..<<.".
	defb 000h,000h,000h,001h,003h,007h,00fh,01fh,0ffh,0f0h,080h,000h,000h,000h,000h,000h	; 8b25  ................
	defb 0ffh,00fh,001h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0c0h,0e0h,0f0h,0f8h	; 8b35  ................
	defb 0e0h,0c0h,0c0h,0c0h,080h,080h,080h,080h,007h,003h,003h,003h,001h,001h,001h,001h	; 8b45  ................
	defb 080h,080h,080h,080h,0c0h,0c0h,0c0h,0e0h,01fh,00fh,007h,003h,001h,000h,000h,000h	; 8b55  ................
	defb 000h,000h,000h,000h,080h,080h,00fh,000h,000h,000h,000h,000h,001h,01fh,0f0h,000h	; 8b65  ................
	defb 0f8h,0f0h,0e0h,0c0h,080h,000h,000h,000h,001h,001h,001h,001h,003h,003h,003h,007h	; 8b75  ................
	defb 000h,000h,000h,080h,0e0h,0f8h,0fch,0f7h,000h,080h,0c0h,0e0h,0f0h,0f0h,0f8h,0f8h	; 8b85  ................
	defb 000h,000h,000h,001h,007h,01fh,03fh,07fh,000h,001h,003h,007h,007h,00fh,00fh,01fh	; 8b95  ......?.........
	defb 01fh,00fh,00fh,007h,007h,003h,001h,000h,07fh,03fh,01fh,007h,001h,000h,000h,000h	; 8ba5  .........?......
	defb 0f1h,0f0h,0f0h,0e0h,0e0h,0c0h,080h,080h,001h,0fch,0f8h,0f0h,0c0h,000h,000h,000h	; 8bb5  ................
	defb 020h,004h,040h,009h,000h,022h,000h,088h,000h,000h,000h,000h,000h,000h,000h,000h	; 8bc5   .@.."..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,031h,018h,046h,028h,080h,040h,080h,000h	; 8bd5  ........1.F(.@..
	defb 031h,060h,000h,000h,000h,000h,000h,000h,032h,009h,000h,000h,000h,000h,000h,000h	; 8be5  1`......2.......
	defb 031h,018h,046h,011h,005h,002h,000h,000h,034h,060h,098h,020h,060h,0c0h,0a0h,060h	; 8bf5  1.F.....4`. `..`
	defb 040h,080h,040h,000h,080h,080h,000h,080h,080h,080h,080h,000h,040h,080h,080h,040h	; 8c05  @.@.........@..@
	defb 040h,080h,020h,050h,090h,020h,0c4h,049h,031h,00ch,016h,009h,008h,004h,002h,004h	; 8c15  @. P. .I1.......
	defb 001h,002h,002h,003h,001h,001h,000h,001h,000h,001h,001h,001h,001h,002h,002h,001h	; 8c25  ................
	defb 001h,004h,002h,009h,00ah,014h,00ah,04ch,000h,080h,040h,040h,018h,069h,0c2h,08ch	; 8c35  .......L..@@.i..
	defb 000h,000h,000h,000h,000h,000h,050h,08ch,000h,000h,000h,000h,000h,000h,00ch,092h	; 8c45  ......P.........
	defb 000h,001h,000h,005h,018h,064h,0c2h,08ch,002h,00ch,006h,009h,004h,001h,004h,002h	; 8c55  .....d..........
	defb 002h,004h,006h,001h,008h,005h,002h,00ch,031h,018h,046h,045h,018h,0c4h,062h,08ch	; 8c65  ........1.FE..b.
	defb 009h,046h,098h,023h,098h,064h,0c2h,08ch,000h,000h,001h,004h,00ah,031h,062h,08ch	; 8c75  .F.#.d.......1b.
	defb 000h,000h,000h,000h,000h,000h,001h,00ch,000h,000h,001h,001h,002h,001h,00ch,026h	; 8c85  ...............&
	defb 030h,090h,040h,030h,040h,080h,020h,0c0h,030h,0a0h,080h,020h,030h,050h,030h,0c0h	; 8c95  0.@0@. .0.. 0P0.
	defb 032h,064h,008h,030h,060h,080h,000h,000h,000h,000h,000h,000h,00ah,064h,0c2h,08ch	; 8ca5  2d.0`........d..
	defb 000h,000h,000h,000h,0c0h,032h,049h,08ah,000h,000h,000h,000h,000h,000h,080h,050h	; 8cb5  .....2I........P
	defb 030h,080h,000h,000h,000h,000h,000h,000h,044h,090h,020h,0c0h,080h,000h,000h,000h	; 8cc5  0.......D. .....
	defb 001h,002h,001h,001h,001h,000h,000h,000h,000h,000h,000h,000h,080h,080h,000h,040h	; 8cd5  ...............@
	defb 099h,0c6h,061h,00ch,000h,000h,000h,000h,0b3h,049h,006h,0b0h,000h,000h,000h,000h	; 8ce5  ..a......I......
	defb 00dh,002h,000h,000h,000h,000h,000h,000h,080h,040h,000h,080h,000h,000h,000h,000h	; 8cf5  .........@......
	defb 000h,000h,000h,000h,001h,001h,002h,002h,031h,08ch,013h,062h,00ch,021h,012h,018h	; 8d05  ........1..b.!..
	defb 013h,018h,024h,022h,018h,061h,0d2h,08ch,0c2h,031h,046h,00ah,08ch,064h,010h,088h	; 8d15  ..$".a...1F..d..
	defb 068h,030h,08ch,064h,012h,088h,019h,0c4h,031h,098h,046h,025h,019h,064h,030h,0c0h	; 8d25  h0.d....1.F%.d0.
	defb 031h,098h,046h,035h,089h,026h,00ch,002h,040h,090h,02ch,011h,0c6h,065h,04ah,08ch	; 8d35  1.F5.&..@.,..eJ.
	defb 002h,00ch,031h,088h,046h,061h,018h,08ch,000h,000h,000h,000h,0a0h,068h,090h,086h	; 8d45  ..1.Fa.......h..
	defb 064h,031h,012h,004h,001h,000h,000h,000h,000h,080h,040h,020h,0b0h,048h,030h,086h	; 8d55  d1........@ .H0.
	defb 046h,031h,008h,00ah,004h,003h,001h,000h,000h,001h,001h,004h,00ah,00ch,031h,042h	; 8d65  F1............1B
	defb 000h,000h,000h,000h,006h,012h,031h,046h,032h,08ch,048h,060h,000h,000h,000h,000h	; 8d75  ......1F2.H`....
	defb 031h,098h,046h,025h,018h,065h,0c2h,08ch,001h,01fh,046h,025h,018h,065h,0c2h,08ch	; 8d85  1.F%.e....F%.e..
	defb 031h,018h,046h,025h,018h,064h,080h,0e0h,031h,018h,046h,025h,018h,064h,001h,007h	; 8d95  1.F%.d..1.F%.d..
	defb 0f0h,0c0h,046h,025h,018h,061h,080h,0f8h,00fh,003h,046h,025h,018h,061h,001h,00fh	; 8da5  ..F%.a....F%.a..
	defb 0f0h,0c0h,046h,025h,018h,065h,0c2h,08ch,031h,098h,046h,025h,018h,065h,001h,00fh	; 8db5  ..F%.e..1.F%.e..
	defb 00fh,003h,046h,025h,018h,065h,0c2h,08ch,031h,098h,046h,025h,018h,065h,080h,0f8h	; 8dc5  ..F%.e..1.F%.e..
	defb 007h,001h,046h,025h,018h,065h,0c2h,08ch,0e0h,080h,046h,025h,018h,065h,0c2h,08ch	; 8dd5  ..F%.e....F%.e..
	defb 000h,098h,046h,025h,018h,065h,0c2h,08ch,000h,000h,018h,018h,000h,000h,000h,000h	; 8de5  ..F%.e..........
	defb 000h,000h,000h,018h,018h,001h,003h,0ffh,092h,021h,0c0h,080h,00ch,00ch,080h,040h	; 8df5  .........!.....@
	defb 031h,018h,046h,021h,031h,014h,009h,002h,020h,010h,060h,02ch,012h,061h,08ch,086h	; 8e05  1.F!1... .`,.a..
	defb 003h,001h,030h,031h,003h,086h,04ch,038h,0c0h,0f0h,0fch,0f0h,0c0h,080h,080h,000h	; 8e15  ..01..L8........
	defb 03ch,0e3h,080h,000h,000h,000h,080h,0c3h,07ch,0c3h,080h,000h,000h,000h,080h,0c0h	; 8e25  <.......|.......
	defb 0feh,003h,001h,000h,000h,000h,001h,003h,07ch,0c3h,081h,000h,000h,000h,080h,080h	; 8e35  ........|.......
	defb 03eh,071h,080h,000h,000h,001h,001h,001h,081h,080h,000h,000h,000h,000h,081h,0c3h	; 8e45  >q..............
	defb 007h,03fh,0f0h,0c0h,080h,000h,000h,000h,0f8h,007h,000h,000h,000h,000h,000h,000h	; 8e55  .?..............
	defb 0f8h,00fh,003h,001h,000h,000h,000h,000h,080h,000h,000h,000h,000h,000h,080h,0e0h	; 8e65  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,007h	; 8e75  ................
	defb 020h,001h,000h,041h,000h,022h,000h,088h,080h,0c0h,080h,041h,000h,022h,000h,088h	; 8e85   ..A.".....A."..
	defb 040h,000h,000h,000h,020h,000h,002h,000h,000h,030h,000h,080h,001h,001h,000h,008h	; 8e95  @... ....0......
	defb 00fh,000h,020h,000h,002h,000h,0c0h,000h,0fch,003h,060h,004h,001h,001h,030h,002h	; 8ea5  .. .......`...0.
	defb 000h,060h,004h,001h,001h,030h,001h,003h,000h,030h,002h,080h,080h,00ch,080h,0c0h	; 8eb5  .`...0...0......
	defb 030h,000h,003h,000h,000h,006h,000h,081h,03fh,0e0h,080h,018h,001h,080h,080h,00ch	; 8ec5  0.......?.......
	defb 003h,001h,030h,001h,001h,048h,001h,003h,003h,001h,030h,001h,001h,008h,000h,000h	; 8ed5  ..0..H....0.....
	defb 000h,002h,000h,010h,080h,080h,004h,000h,03fh,0e0h,080h,002h,000h,010h,080h,0c0h	; 8ee5  ........?.......
	defb 0f0h,000h,060h,000h,002h,000h,010h,000h,0c3h,081h,010h,081h,044h,081h,0d3h,02eh	; 8ef5  ..`.........D...
	defb 084h,01eh,081h,080h,000h,001h,081h,083h,000h,010h,081h,0c0h,080h,038h,0e0h,0c0h	; 8f05  .............8..
	defb 042h,000h,010h,031h,079h,002h,005h,002h,001h,030h,07ch,001h,081h,080h,001h,000h	; 8f15  B..1y....0|.....
	defb 080h,004h,020h,003h,001h,031h,01dh,0dfh,000h,004h,020h,001h,000h,046h,003h,003h	; 8f25  .. ..1.... ..F..
	defb 042h,0a2h,042h,0a0h,051h,029h,080h,0c0h,005h,002h,001h,002h,001h,040h,0a0h,040h	; 8f35  B.B.Q).......@.@
	defb 001h,082h,081h,082h,005h,0abh,001h,003h,0c3h,081h,010h,081h,044h,081h,0d3h,02eh	; 8f45  ............D...
	defb 040h,080h,040h,0a0h,07fh,03eh,00ch,080h,0c0h,0c0h,060h,002h,080h,000h,010h,000h	; 8f55  @.@..>....`.....
	defb 050h,0a8h,0b0h,03dh,018h,010h,002h,000h,080h,000h,080h,001h,000h,07eh,078h,021h	; 8f65  P..=.........~x!
	defb 09eh,038h,061h,003h,001h,020h,004h,000h,003h,007h,00ch,001h,003h,041h,000h,008h	; 8f75  .8a.. .......A..
	defb 03fh,07fh,0d5h,090h,051h,0a2h,041h,0a2h,041h,082h,041h,080h,001h,080h,000h,080h	; 8f85  ?...Q.A.A.A.....
	defb 003h,001h,082h,045h,082h,045h,0a2h,041h,0a2h,041h,0a0h,041h,080h,040h,080h,080h	; 8f95  ...E.E.A.A.A.@..
	defb 002h,001h,000h,001h,000h,080h,000h,080h,003h,001h,040h,080h,002h,001h,002h,001h	; 8fa5  ..........@.....
	defb 0fdh,0ech,080h,0c4h,0e0h,081h,002h,008h,0efh,0cdh,009h,020h,001h,013h,007h,081h	; 8fb5  ........... ....
	defb 0c2h,088h,004h,000h,052h,04fh,019h,052h,021h,001h,003h,041h,00fh,0f8h,0a4h,080h	; 8fc5  ....RO.R!..A....
	defb 0c3h,081h,010h,081h,044h,081h,0d3h,02eh,000h,000h,000h,000h,000h,000h,000h,000h	; 8fd5  ....D...........
	defb 0c3h,081h,010h,081h,044h,081h,0d3h,02eh,038h,07ch,0feh,0feh,0feh,07ch,038h,000h	; 8fe5  ....D...8|...|8.
	defb 001h,001h,001h,041h,000h,022h,000h,088h,0c0h,0c0h,0c0h,041h,000h,022h,000h,088h	; 8ff5  ...A.".....A."..
	defb 07ch,0eeh,0eeh,0eeh,0eeh,0eeh,07ch,000h,078h,038h,038h,038h,038h,038h,038h,000h	; 9005  |.....|.x888888.
	defb 0fch,00eh,00eh,07ch,0e0h,0e0h,0feh,000h,0fch,00eh,00eh,07ch,00eh,00eh,0fch,000h	; 9015  ...|.......|....
	defb 0ech,0ech,0ech,0ech,0feh,00ch,00ch,000h,0feh,0e0h,0e0h,0fch,00eh,00eh,0fch,000h	; 9025  ................
	defb 07ch,0e0h,0e0h,0fch,0eeh,0eeh,07ch,000h,0feh,00eh,01ch,01ch,038h,038h,038h,000h	; 9035  |.....|.....888.
	defb 07ch,0eeh,0eeh,07ch,0eeh,0eeh,07ch,000h,07ch,0eeh,0eeh,07eh,00eh,00eh,07ch,000h	; 9045  |..|..|.|..~..|.
	defb 07ch,0eeh,0eeh,0eeh,0feh,0eeh,0eeh,000h,0fch,0eeh,0eeh,0fch,0eeh,0eeh,0fch,000h	; 9055  |...............
	defb 07eh,0e0h,0e0h,0e0h,0e0h,0e0h,07eh,000h,0fch,0eeh,0eeh,0eeh,0eeh,0eeh,0fch,000h	; 9065  ~.....~.........
	defb 0feh,0e0h,0e0h,0fch,0e0h,0e0h,0feh,000h,0feh,0e0h,0e0h,0fch,0e0h,0e0h,0e0h,000h	; 9075  ................
	defb 07eh,0e0h,0e0h,0eeh,0eeh,0eeh,07ch,000h,0eeh,0eeh,0eeh,0feh,0eeh,0eeh,0eeh,000h	; 9085  ~.....|.........
	defb 07ch,038h,038h,038h,038h,038h,07ch,000h,00eh,00eh,00eh,0eeh,0eeh,0eeh,07ch,000h	; 9095  |88888|.......|.
	defb 0e6h,0ech,0f8h,0f0h,0f8h,0ech,0e6h,000h,0e0h,0e0h,0e0h,0e0h,0e0h,0e0h,0feh,000h	; 90a5  ................
	defb 0c6h,0eeh,0feh,0feh,0eeh,0eeh,0eeh,000h,0ceh,0eeh,0feh,0feh,0feh,0eeh,0e6h,000h	; 90b5  ................
	defb 038h,06ch,0eeh,0eeh,0eeh,06ch,038h,000h,0fch,0eeh,0eeh,0eeh,0fch,0e0h,0e0h,000h	; 90c5  8l...l8.........
	defb 038h,06ch,0eeh,0eeh,0feh,06ch,03ah,000h,0fch,0eeh,0eeh,0fch,0f8h,0ech,0e6h,000h	; 90d5  8l...l:.........
	defb 07eh,0e0h,0e0h,07ch,00eh,00eh,0fch,000h,0feh,038h,038h,038h,038h,038h,038h,000h	; 90e5  ~..|.....888888.
	defb 0eeh,0eeh,0eeh,0eeh,0eeh,0eeh,07ch,000h,0eeh,0eeh,0eeh,0eeh,06ch,038h,010h,000h	; 90f5  ......|.....l8..
	defb 0d6h,0d6h,0d6h,0d6h,0d6h,0d6h,06ch,000h,0c6h,0eeh,07ch,038h,07ch,0eeh,0c6h,000h	; 9105  ......l...|8|...
	defb 0eeh,0eeh,0eeh,07ch,038h,038h,038h,000h,0feh,00eh,01ch,038h,070h,0e0h,0feh,000h	; 9115  ...|888....8p...
	defb 010h,038h,054h,092h,010h,010h,010h,000h,0f8h,0c0h,0a0h,090h,088h,004h,000h,000h	; 9125  .8T.............
	defb 010h,020h,040h,0feh,040h,020h,010h,000h,000h,004h,088h,090h,0a0h,0c0h,0f8h,000h	; 9135  . @.@ ..........
	defb 010h,010h,010h,092h,054h,038h,010h,000h,000h,040h,022h,012h,00ah,006h,03eh,000h	; 9145  ....T8...@"...>.
	defb 010h,008h,004h,0feh,004h,008h,010h,000h,03eh,006h,00ah,012h,022h,040h,000h,000h	; 9155  ........>..."@..
	defb 010h,010h,010h,0feh,010h,010h,010h,000h,000h,000h,000h,0feh,000h,000h,000h,000h	; 9165  ................
	defb 000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h,004h,0eeh,084h,0e4h,024h,0e5h,000h	; 9175  .............$..
	defb 038h,028h,038h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh	; 9185  8(8.............
	defb 030h,030h,020h,040h,000h,000h,000h,000h	; 9195  00 @....

; ----------------------------------------------------------------------
; DATOS colores_de_los_primeros_caracteres
;   0x919d..0x926d  (208 bytes)
DATA_colores_de_los_primeros_caracteres:
	defb 001h,001h,001h,001h,001h,001h,001h,001h,0c1h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h	; 919d  ................
	defb 08ch,08ch,08ch,08ch,08ch,0bch,0bch,01ch,0c2h,0c2h,012h,012h,012h,012h,0c2h,0c2h	; 91ad  ................
	defb 0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,02ch,02ch,02ch,02ch,02ch,02ch,02ch,02ch	; 91bd  ........,,,,,,,,
	defb 02ch,02ch,02ch,02ch,02ch,02ch,02ch,02ch,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h	; 91cd  ,,,,,,,,........
	defb 02ch,02ch,02ch,02ch,02ch,02ch,02ch,02ch,02ch,02ch,02ch,02ch,02ch,02ch,02ch,02ch	; 91dd  ,,,,,,,,,,,,,,,,
	defb 02ch,02ch,02ch,02ch,02ch,02ch,02ch,02ch,0c2h,0c2h,0c2h,0c2h,012h,012h,012h,012h	; 91ed  ,,,,,,,,........
	defb 01ch,01ch,01ch,01ch,01ch,02ch,012h,012h,01ch,01ch,01ch,01ch,01ch,01ch,012h,012h	; 91fd  .....,..........
	defb 0c2h,0c2h,0c2h,0c2h,012h,012h,012h,012h,02ch,02ch,02ch,02ch,02ch,02ch,02ch,02ch	; 920d  ........,,,,,,,,
	defb 0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h	; 921d  ................
	defb 0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h	; 922d  ................
	defb 0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,012h,012h,012h,012h	; 923d  ................
	defb 0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,01ch,0c2h,0c2h,012h,012h,012h,012h,012h	; 924d  ................
	defb 0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,02ch,02ch,02ch,02ch,02ch,02ch,02ch,02ch	; 925d  ........,,,,,,,,

; ----------------------------------------------------------------------
; DATOS colores_del_campo
;   0x926d..0x94ed  (640 bytes)
DATA_colores_del_campo:
	defb 0b2h,0b2h,0b2h,0b2h,0b2h,0b2h,0b2h,0b2h,016h,012h,0b2h,0a2h,0b2h,0a2h,0b2h,0a2h	; 926d  ................
	defb 0a2h,0b2h,0a2h,0b2h,0a2h,0b2h,012h,062h,0a2h,0b2h,0a2h,0b2h,0a2h,0b2h,0e2h,0e2h	; 927d  .......b........
	defb 042h,042h,0b2h,0a2h,0b2h,0a2h,012h,012h,042h,042h,0b2h,0a2h,0b2h,0a2h,012h,012h	; 928d  BB......BB......
	defb 042h,042h,0b2h,0a2h,0b2h,0a2h,0b2h,0a2h,0b2h,0a2h,0b2h,0a2h,0b2h,0a2h,012h,012h	; 929d  BB..............
	defb 042h,042h,0b2h,0a2h,0b2h,0a2h,0b2h,0a2h,0b2h,0a2h,0b2h,0a2h,0b2h,0a2h,012h,012h	; 92ad  BB..............
	defb 012h,012h,0b2h,0a2h,0b2h,0a2h,0b2h,0a2h,012h,012h,0b2h,0a2h,0b2h,0a2h,0b2h,0a2h	; 92bd  ................
	defb 011h,0b2h,0b2h,0b2h,0b2h,0a2h,0b2h,0b2h,012h,012h,012h,012h,012h,012h,012h,012h	; 92cd  ................
	defb 012h,012h,012h,012h,012h,012h,012h,012h,0b2h,0a2h,0b2h,0a2h,012h,012h,0b2h,0a2h	; 92dd  ................
	defb 0b2h,0a2h,0b2h,0a2h,0b2h,0a2h,0b2h,0a2h,0b2h,0a2h,0b2h,0a2h,0b2h,0a2h,0b2h,0a2h	; 92ed  ................
	defb 0b2h,0a2h,012h,012h,012h,012h,012h,012h,080h,080h,080h,080h,080h,0b0h,0b0h,0b0h	; 92fd  ................
	defb 012h,01eh,01eh,01eh,01eh,01eh,02eh,02eh,012h,01eh,01eh,01eh,01eh,01eh,02eh,02eh	; 930d  ................
	defb 012h,01eh,01eh,01eh,01eh,01eh,02eh,02eh,012h,01eh,01eh,01eh,01eh,01eh,02eh,02eh	; 931d  ................
	defb 012h,01eh,01eh,01eh,01eh,02eh,02eh,02eh,02eh,01eh,02eh,02eh,02eh,02eh,02eh,02eh	; 932d  ................
	defb 012h,012h,01eh,01eh,01eh,01eh,01eh,01eh,012h,01eh,01eh,01eh,01eh,01eh,01eh,01eh	; 933d  ................
	defb 012h,01eh,01eh,01eh,01eh,01eh,01eh,01eh,01eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh	; 934d  ................
	defb 02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh,02eh	; 935d  ................
	defb 0c2h,0f2h,0c2h,0c2h,0c2h,0c2h,0c2h,0c2h,0f2h,0f2h,0f2h,0c2h,0c2h,0c2h,0c2h,0c2h	; 936d  ................
	defb 074h,074h,074h,074h,074h,074h,074h,074h,074h,074h,074h,074h,024h,014h,074h,074h	; 937d  tttttttttttt$.tt
	defb 014h,074h,074h,074h,074h,074h,074h,074h,012h,014h,074h,074h,024h,014h,074h,074h	; 938d  .ttttttt..tt$.tt
	defb 074h,074h,074h,024h,014h,074h,024h,024h,074h,074h,074h,024h,014h,074h,024h,024h	; 939d  ttt$.t$$ttt$.t$$
	defb 074h,074h,074h,074h,074h,074h,074h,024h,012h,014h,014h,074h,074h,024h,014h,074h	; 93ad  ttttttt$...tt$.t
	defb 024h,024h,074h,024h,014h,074h,024h,024h,024h,024h,074h,024h,014h,074h,074h,074h	; 93bd  $$t$.t$$$$t$.ttt
	defb 074h,074h,074h,074h,024h,014h,074h,074h,012h,014h,014h,074h,074h,074h,024h,024h	; 93cd  tttt$.tt...ttt$$
	defb 014h,074h,074h,074h,074h,074h,074h,074h,033h,033h,013h,013h,013h,013h,013h,013h	; 93dd  .ttttttt33......
	defb 013h,013h,036h,0e6h,0e6h,0e6h,0e6h,0e6h,013h,013h,013h,013h,063h,013h,013h,063h	; 93ed  ..6.........c..c
	defb 013h,013h,013h,013h,013h,036h,016h,016h,013h,013h,013h,036h,016h,016h,016h,016h	; 93fd  .....6.....6....
	defb 013h,013h,013h,013h,013h,013h,013h,063h,013h,013h,013h,013h,013h,013h,013h,013h	; 940d  .......c........
	defb 0e6h,0e6h,0e6h,0e6h,0e6h,0e6h,026h,021h,016h,016h,016h,016h,016h,0e6h,0e6h,0e6h	; 941d  ......&!........
	defb 016h,016h,016h,016h,016h,016h,021h,021h,033h,033h,013h,013h,013h,013h,013h,013h	; 942d  ......!!33......
	defb 0e6h,0e6h,0e6h,0e6h,063h,063h,013h,013h,013h,063h,013h,013h,013h,013h,013h,013h	; 943d  ....cc...c......
	defb 0e6h,0e6h,063h,013h,013h,013h,013h,013h,016h,016h,016h,016h,016h,063h,013h,013h	; 944d  ..c..........c..
	defb 063h,013h,013h,013h,013h,013h,013h,013h,013h,013h,013h,013h,013h,013h,013h,013h	; 945d  c...............
	defb 0e2h,0e2h,0e6h,0e6h,0e6h,0e6h,0e6h,0e6h,0e6h,0e6h,0e6h,0e6h,0e6h,0e6h,0e6h,0e6h	; 946d  ................
	defb 026h,026h,016h,016h,016h,016h,016h,016h,016h,016h,016h,016h,016h,016h,016h,016h	; 947d  &&..............
	defb 016h,016h,016h,016h,0e6h,0e6h,0e6h,0e6h,02eh,02eh,0e6h,0e6h,016h,016h,016h,016h	; 948d  ................
	defb 02ch,02ch,0bch,0ach,02ch,0bch,01ch,01ch,02ch,02ch,0bch,01ch,0ach,0bch,02ch,0bch	; 949d  ,,..,...,,....,.
	defb 0ach,0bch,01ch,01ch,01ch,01bh,012h,0b2h,01ch,0bch,01ch,0ach,01ch,012h,012h,012h	; 94ad  ................
	defb 02ch,02ch,01ch,01ch,01ch,01ch,01ch,012h,007h,007h,007h,007h,007h,007h,007h,007h	; 94bd  ,,..............
	defb 035h,035h,015h,015h,015h,015h,015h,013h,090h,090h,090h,090h,090h,090h,090h,090h	; 94cd  55..............
	defb 052h,052h,052h,0c2h,0c2h,0c2h,0c2h,0c2h,052h,052h,052h,0c2h,0c2h,0c2h,0c2h,0c2h	; 94dd  RRR.....RRR.....

; ----------------------------------------------------------------------
; DATOS piezas_del_campo: 78 de 4 x 4 caracteres
;   0x94ed..0x99cd  (1248 bytes)
DATA_piezas_del_campo:
	defb 004h,005h,006h,007h,008h,019h,019h,009h,00ah,019h,019h,00fh,00bh,00ch,00dh,00eh	; 94ed  ................
	defb 01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah	; 94fd  ................
	defb 050h,050h,050h,01fh,050h,050h,050h,020h,050h,050h,050h,021h,050h,050h,050h,022h	; 950d  PPP.PPP PPP!PPP"
	defb 027h,028h,029h,02ah,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 951d  '()*PPPPPPPPPPPP
	defb 01ah,01ah,02fh,02eh,030h,02ah,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 952d  ../.0*PPPPPPPPPP
	defb 01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,02fh,02eh,030h,02ah,050h,050h	; 953d  ........../.0*PP
	defb 01ah,01ah,030h,02ah,01ah,040h,02dh,050h,01ah,026h,050h,050h,031h,050h,050h,050h	; 954d  ..0*.@-P.&PP1PPP
	defb 01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,030h,035h,036h,037h	; 955d  ............0567
	defb 050h,050h,01bh,038h,050h,01fh,01ah,01ah,050h,03fh,01ah,01ah,050h,027h,028h,01ah	; 956d  PP.8P...P?..P'(.
	defb 047h,049h,01ah,01ah,050h,050h,027h,037h,050h,050h,050h,050h,050h,050h,050h,050h	; 957d  GI..PP'7PPPPPPPP
	defb 01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,047h,049h,01ah,01ah,050h,050h,027h,037h	; 958d  ........GI..PP'7
	defb 027h,037h,01ah,01ah,050h,044h,01ah,01ah,050h,050h,047h,03bh,050h,050h,050h,022h	; 959d  '7..PD..PPG;PPP"
	defb 01ah,01ah,01ah,01ah,030h,035h,036h,037h,050h,050h,050h,050h,050h,050h,050h,050h	; 95ad  ....0567PPPPPPPP
	defb 050h,050h,01bh,01ch,050h,034h,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah	; 95bd  PP..P4..........
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,01bh,038h,045h,039h,01ah,01ah	; 95cd  PPPPPPPPPP.8E9..
	defb 050h,050h,050h,01fh,050h,050h,050h,03fh,050h,050h,034h,01ah,01bh,038h,01ah,01ah	; 95dd  PPP.PPP?PP4..8..
	defb 03eh,03ch,03dh,038h,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah	; 95ed  ><=8............
	defb 03eh,01eh,050h,050h,01ah,01ah,04ah,046h,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah	; 95fd  >.PP..JF........
	defb 050h,050h,050h,050h,050h,050h,050h,050h,03eh,01eh,050h,050h,01ah,01ah,04ah,046h	; 960d  PPPPPPPP>.PP..JF
	defb 023h,050h,050h,050h,03ah,046h,050h,050h,01ah,01ah,041h,050h,01ah,01ah,03eh,01eh	; 961d  #PPP:FPP..AP..>.
	defb 050h,050h,050h,050h,050h,050h,050h,050h,03eh,03ch,03dh,038h,01ah,01ah,01ah,01ah	; 962d  PPPPPPPP><=8....
	defb 050h,05fh,060h,050h,09ah,061h,062h,050h,096h,097h,050h,09ah,098h,099h,050h,050h	; 963d  P_`P.abP..P...PP
	defb 050h,09ah,050h,050h,09ah,050h,05dh,050h,050h,050h,05eh,050h,050h,09ah,050h,050h	; 964d  P.PP.P]PPP^PP.PP
	defb 096h,097h,050h,09ah,098h,099h,096h,097h,09ah,050h,098h,099h,050h,09ah,050h,09ah	; 965d  ..P......P..P.P.
	defb 09ah,096h,097h,050h,050h,098h,099h,09ah,096h,097h,050h,09ah,098h,099h,09ah,050h	; 966d  ...PP.....P....P
	defb 050h,050h,050h,050h,050h,050h,09ah,050h,09ah,050h,050h,050h,050h,050h,050h,050h	; 967d  PPPPPP.P.PPPPPPP
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 968d  PPPPPPPPPPPPPPPP
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 969d  ................
	defb 004h,005h,006h,007h,008h,019h,019h,009h,019h,019h,019h,019h,015h,00ch,00dh,017h	; 96ad  ................
	defb 01ah,01ah,01ah,01ah,012h,005h,006h,010h,019h,019h,019h,019h,015h,00ch,00dh,017h	; 96bd  ................
	defb 050h,050h,050h,050h,050h,050h,09ah,050h,050h,050h,050h,050h,01bh,064h,066h,01eh	; 96cd  PPPPPP.PPPPP.df.
	defb 027h,065h,066h,02ah,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,050h	; 96dd  'ef*PPPPPPPPPPPP
	defb 023h,050h,050h,050h,067h,050h,050h,09ah,069h,050h,050h,050h,026h,050h,09ah,050h	; 96ed  #PPPgPP.iPPP&P.P
	defb 01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,068h,01ah,01ah,01ah,069h	; 96fd  ...........h...i
	defb 01ah,01ah,065h,066h,030h,02ah,050h,050h,050h,050h,09ah,050h,050h,050h,050h,050h	; 970d  ..ef0*PPPP.PPPPP
	defb 01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah,02fh,02eh,065h,066h,050h,050h	; 971d  ........../.efPP
	defb 065h,066h,030h,02ah,01ah,040h,02dh,050h,01ah,026h,050h,050h,031h,050h,050h,050h	; 972d  ef0*.@-P.&PP1PPP
	defb 01ah,01ah,01ah,068h,01ah,01ah,01ah,069h,047h,049h,01ah,01ah,050h,050h,027h,037h	; 973d  ...h...iGI..PP'7
	defb 027h,037h,01ah,068h,050h,044h,01ah,069h,050h,050h,047h,03bh,050h,050h,050h,022h	; 974d  '7.hPD.iPPG;PPP"
	defb 050h,050h,01bh,01ch,050h,034h,01ah,01ah,01ah,01ah,01ah,068h,01ah,01ah,01ah,069h	; 975d  PP..P4.....h...i
	defb 050h,050h,050h,050h,050h,050h,050h,050h,050h,050h,01bh,038h,065h,066h,01ah,01ah	; 976d  PPPPPPPPPP.8ef..
	defb 050h,050h,050h,01fh,050h,050h,050h,03fh,050h,050h,034h,068h,01bh,038h,01ah,069h	; 977d  PPP.PPP?PP4h.8.i
	defb 03eh,01eh,050h,050h,01ah,01ah,064h,066h,01ah,01ah,01ah,01ah,01ah,01ah,01ah,01ah	; 978d  >.PP..df........
	defb 023h,050h,050h,050h,03ah,046h,050h,050h,01ah,01ah,041h,050h,064h,066h,03eh,01eh	; 979d  #PPP:FPP..APdf>.
	defb 072h,072h,072h,072h,072h,072h,072h,072h,072h,072h,072h,072h,072h,072h,072h,072h	; 97ad  rrrrrrrrrrrrrrrr
	defb 050h,07dh,075h,059h,050h,055h,07ch,07ah,079h,07eh,073h,054h,07ch,072h,072h,07bh	; 97bd  P}uYPU|zy~sT|rr{
	defb 077h,072h,072h,076h,055h,07ch,072h,07ah,079h,072h,076h,056h,077h,076h,056h,050h	; 97cd  wrrvU|rzyrvVwvVP
	defb 072h,072h,072h,076h,072h,072h,076h,056h,072h,076h,056h,050h,076h,056h,050h,050h	; 97dd  rrrvrrvVrvVPvVPP
	defb 050h,050h,057h,079h,050h,057h,079h,072h,057h,079h,072h,072h,079h,072h,072h,072h	; 97ed  PPWyPWyrWyrryrrr
	defb 077h,072h,072h,072h,058h,077h,072h,072h,050h,058h,077h,072h,050h,050h,058h,077h	; 97fd  wrrrXwrrPXwrPPXw
	defb 075h,059h,050h,050h,072h,07bh,059h,050h,072h,072h,07bh,059h,072h,072h,072h,07bh	; 980d  uYPPr{YPrr{Yrrr{
	defb 050h,07dh,075h,079h,050h,055h,07ch,072h,07dh,07eh,072h,072h,050h,050h,04ah,077h	; 981d  P}uyPU|r}~rrPPJw
	defb 075h,059h,057h,059h,072h,074h,07eh,07ah,072h,072h,076h,056h,078h,076h,056h,050h	; 982d  uYWYrt~zrrvVxvVP
	defb 057h,079h,075h,059h,079h,072h,072h,07ah,07ch,072h,072h,07ah,077h,078h,076h,056h	; 983d  WyuYyrrz|rrzwxvV
	defb 075h,059h,050h,050h,072h,075h,059h,057h,072h,072h,074h,07eh,072h,072h,072h,072h	; 984d  uYPPruYWrrt~rrrr
	defb 050h,050h,057h,079h,059h,057h,079h,072h,074h,07eh,072h,072h,072h,072h,072h,072h	; 985d  PPWyYWyrt~rrrrrr
	defb 077h,072h,072h,072h,058h,077h,072h,072h,050h,058h,07ch,072h,050h,050h,07ch,072h	; 986d  wrrrXwrrPX|rPP|r
	defb 050h,050h,07ch,072h,050h,057h,07ch,072h,057h,079h,072h,072h,079h,072h,072h,072h	; 987d  PP|rPW|rWyrryrrr
	defb 075h,059h,057h,079h,072h,074h,07eh,072h,072h,072h,072h,072h,072h,072h,072h,072h	; 988d  uYWyrt~rrrrrrrrr
	defb 077h,072h,072h,072h,055h,07ch,072h,072h,079h,072h,072h,072h,07ch,072h,072h,072h	; 989d  wrrrU|rryrrr|rrr
	defb 086h,080h,081h,07fh,05ah,086h,080h,081h,050h,05ah,086h,080h,050h,050h,05ah,086h	; 98ad  ....Z...PZ..PPZ.
	defb 07fh,085h,083h,088h,085h,083h,088h,05bh,083h,088h,05bh,09ah,088h,05bh,050h,050h	; 98bd  .......[..[..[PP
	defb 086h,087h,088h,05bh,050h,051h,05bh,050h,050h,09ah,050h,050h,050h,050h,050h,050h	; 98cd  ...[PQ[PP.PPPPPP
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,081h,07fh,07fh,084h,080h,082h,083h,088h	; 98dd  ................
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh	; 98ed  ................
	defb 086h,080h,081h,07fh,05ah,086h,080h,082h,050h,05ah,086h,087h,050h,050h,050h,051h	; 98fd  ....Z...PZ..PPPQ
	defb 07fh,084h,083h,088h,083h,088h,088h,05bh,088h,05bh,050h,050h,05bh,050h,050h,050h	; 990d  .......[.[PP[PPP
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,081h,07fh,07fh,07fh,080h,081h,07fh,07fh	; 991d  ................
	defb 07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,07fh,085h,07fh,07fh,085h,083h	; 992d  ................
	defb 07fh,085h,081h,07fh,085h,083h,080h,081h,083h,088h,086h,080h,088h,05bh,05ah,086h	; 993d  .............[Z.
	defb 050h,050h,053h,090h,050h,053h,090h,091h,053h,090h,091h,08ah,090h,091h,08ah,08bh	; 994d  PPS.PS..S.......
	defb 092h,052h,050h,050h,093h,092h,052h,050h,08dh,093h,092h,052h,08fh,08dh,093h,092h	; 995d  .RPP..RP...R....
	defb 050h,050h,050h,050h,050h,050h,050h,050h,053h,090h,095h,052h,090h,091h,094h,092h	; 996d  PPPPPPPPS..R....
	defb 089h,08fh,08dh,093h,089h,089h,08fh,08dh,089h,089h,089h,08fh,089h,089h,089h,089h	; 997d  ................
	defb 091h,08ah,08bh,089h,08ah,08bh,089h,089h,08bh,089h,089h,089h,089h,089h,089h,089h	; 998d  ................
	defb 089h,089h,089h,089h,089h,089h,089h,089h,089h,089h,089h,089h,089h,089h,089h,089h	; 999d  ................
	defb 091h,091h,094h,093h,08ah,08ch,08dh,093h,08bh,089h,089h,08eh,089h,089h,089h,089h	; 99ad  ................
	defb 092h,052h,053h,090h,093h,092h,090h,091h,08dh,093h,091h,08ah,08fh,08dh,08ah,08bh	; 99bd  .RS.............

; ----------------------------------------------------------------------
; DATOS los_18_hoyos: Cada uno, 8 x 5 piezas
;   0x99cd..0x9c9d  (720 bytes)
DATA_los_18_hoyos:
	defb 040h,045h,03fh,03dh,018h,019h,01eh,019h,03dh,019h,03eh,019h,01ah,029h,000h,020h	; 99cd  @E?=....=.>..). 
	defb 018h,01ah,01ah,028h,00dh,001h,006h,019h,016h,01ah,008h,005h,00ch,022h,030h,03ah	; 99dd  ...(........."0:
	defb 01ah,01ah,01ah,019h,030h,03ah,02ch,02ch,018h,019h,018h,03ch,03fh,045h,043h,040h	; 99ed  ....0:,,...<?EC@
	defb 032h,017h,017h,019h,03eh,018h,03ch,03fh,02ch,032h,016h,02dh,019h,028h,012h,03eh	; 99fd  2...>.<?,2.-.(.>
	defb 02ch,02ch,03ah,02ch,002h,021h,01dh,020h,02ch,02ch,02ch,02ch,032h,009h,022h,018h	; 9a0d  ,,:,.!. ,,,,2.".
	defb 040h,044h,03dh,028h,014h,014h,012h,017h,03fh,03dh,00fh,001h,005h,025h,01ch,020h	; 9a1d  @D=(....?=...%. 
	defb 03eh,002h,001h,006h,030h,032h,01fh,018h,019h,033h,03ah,03ah,02ch,02ch,036h,037h	; 9a2d  >...02...3::,,67
	defb 015h,019h,03bh,02ch,02ch,02ch,02ch,02ch,019h,038h,02ch,034h,01ah,017h,018h,017h	; 9a3d  ..;,,,,,.8,4....
	defb 01ah,039h,02fh,028h,014h,012h,01eh,019h,016h,03bh,008h,007h,023h,025h,000h,020h	; 9a4d  .9/(.....;..#%. 
	defb 019h,031h,036h,037h,03ah,032h,01fh,018h,017h,018h,038h,02ch,02ch,02ch,034h,019h	; 9a5d  .167:2....8,,,4.
	defb 031h,02ch,02ch,02ch,02ch,02fh,01eh,017h,016h,03bh,02ch,02ch,02fh,029h,000h,020h	; 9a6d  1,,,,/...;,,/). 
	defb 01ah,031h,02ch,02fh,029h,001h,006h,018h,017h,008h,011h,00dh,001h,006h,019h,048h	; 9a7d  .1,/)..........H
	defb 018h,019h,009h,00ch,022h,018h,046h,04ch,02ch,02ch,02ch,02ch,034h,01eh,019h,030h	; 9a8d  ....".FL,,,,4..0
	defb 019h,031h,02ch,02fh,00fh,01ch,020h,03bh,017h,019h,02eh,002h,001h,024h,030h,02ch	; 9a9d  .1,/.. ;.....$0,
	defb 019h,016h,01ah,01ah,003h,019h,03bh,02ch,017h,018h,030h,03ah,036h,037h,02ch,02ch	; 9aad  ......;,..0:67,,
	defb 031h,02ch,034h,01ah,017h,01ah,041h,042h,016h,02eh,008h,007h,02ah,012h,019h,018h	; 9abd  1,4...AB....*...
	defb 018h,019h,048h,01ah,00bh,001h,013h,017h,019h,046h,04ch,047h,019h,026h,000h,020h	; 9acd  ..H......FLG.&. 
	defb 04dh,04ah,04bh,049h,047h,01ah,01fh,018h,044h,045h,03fh,03dh,01eh,033h,02ch,02fh	; 9add  MJKIG...DE?=.3,/
	defb 03dh,01ah,03eh,00fh,001h,02bh,02eh,01ah,019h,016h,002h,021h,001h,01dh,020h,048h	; 9aed  =.>..+.....!.. H
	defb 048h,019h,035h,00bh,001h,024h,046h,04ch,04ch,047h,019h,018h,003h,046h,04ah,04bh	; 9afd  H.5..$FLLG...FJK
	defb 040h,044h,045h,03fh,03dh,01eh,041h,042h,03fh,03dh,018h,03eh,00fh,01ch,020h,017h	; 9b0d  @DE?=.AB?=.>.. .
	defb 03eh,019h,028h,00dh,023h,004h,018h,018h,019h,008h,005h,004h,018h,033h,034h,017h	; 9b1d  >.(.#........34.
	defb 015h,018h,019h,035h,018h,018h,017h,018h,017h,018h,018h,017h,019h,017h,017h,018h	; 9b2d  ...5............
	defb 017h,017h,019h,028h,02dh,012h,017h,018h,016h,02dh,008h,005h,03bh,001h,02bh,017h	; 9b3d  ...(-....-..;.+.
	defb 037h,02ch,036h,037h,02ch,00bh,01dh,020h,02ch,02ch,02ch,02ch,02ch,032h,01fh,018h	; 9b4d  7,67,.. ,,,,,2..
	defb 044h,03dh,01ah,028h,014h,012h,01eh,017h,03dh,019h,00fh,001h,023h,00ah,01ch,020h	; 9b5d  D=.(....=...#.. 
	defb 018h,002h,021h,006h,048h,019h,01fh,019h,019h,01ah,003h,046h,04ch,047h,017h,046h	; 9b6d  ..!.H......FLG.F
	defb 015h,019h,046h,04ah,04bh,049h,04dh,04ah,002h,001h,001h,020h,03bh,02fh,01eh,017h	; 9b7d  ..FJKIMJ... ;/..
	defb 019h,009h,004h,030h,02ch,008h,01dh,020h,033h,036h,037h,02ch,02ch,032h,01fh,019h	; 9b8d  ...0,.. 367,,2..
	defb 017h,015h,03bh,02ch,02ch,02ch,03ah,034h,036h,037h,02ch,02ch,02ch,02ch,02fh,018h	; 9b9d  ..;,,,:467,,,,/.
	defb 044h,045h,043h,040h,044h,045h,043h,044h,03dh,018h,03ch,03fh,03dh,01eh,041h,042h	; 9bad  DEC@DECD=.<?=.AB
	defb 016h,01ah,019h,03eh,029h,000h,020h,048h,048h,017h,048h,008h,005h,004h,046h,04ch	; 9bbd  ...>). HH.H...FL
	defb 04ch,04dh,04ch,047h,018h,046h,04ah,04bh,02ch,02fh,018h,01eh,019h,01eh,017h,018h	; 9bcd  LMLG.FJK,/......
	defb 02ch,01ah,008h,007h,010h,007h,013h,019h,02fh,01ah,048h,017h,01fh,002h,01dh,020h	; 9bdd  ,......./.H.... 
	defb 015h,046h,04ch,047h,017h,048h,01fh,019h,046h,04ah,04bh,049h,04dh,04ch,047h,017h	; 9bed  .FLG.H..FJKIMLG.
	defb 045h,03fh,045h,043h,044h,03dh,01eh,017h,018h,03eh,018h,041h,042h,002h,000h,020h	; 9bfd  E?ECD=...>.AB.. 
	defb 019h,017h,019h,01eh,017h,00fh,006h,030h,016h,02dh,008h,007h,010h,024h,030h,02ch	; 9c0d  .......0.-...$0,
	defb 037h,02ch,03ah,032h,01fh,030h,02ch,02ch,02ch,02ch,02ch,02ch,02ch,02fh,019h,017h	; 9c1d  7,:2.0,,,,,,,/..
	defb 031h,02ch,02fh,019h,028h,012h,01eh,017h,018h,019h,018h,008h,021h,001h,01ch,020h	; 9c2d  1,/.(.......!.. 
	defb 048h,016h,048h,017h,009h,022h,003h,018h,04ch,04dh,04ch,047h,017h,018h,017h,018h	; 9c3d  H.H.."..LMLG....
	defb 018h,03bh,02ch,02ch,02ch,02ch,02fh,018h,018h,03bh,02ch,02fh,01eh,02eh,01eh,019h	; 9c4d  .;,,,,/..;,/....
	defb 018h,031h,02ch,008h,007h,010h,01ch,020h,019h,019h,02eh,048h,019h,048h,01fh,046h	; 9c5d  .1,.... ...H.H.F
	defb 017h,015h,046h,04ch,04dh,04ch,04dh,04ah,017h,017h,018h,01eh,031h,02ch,02ch,02fh	; 9c6d  ..FLMLMJ....1,,/
	defb 017h,019h,00fh,007h,013h,02eh,01ah,018h,018h,008h,024h,018h,026h,013h,01eh,019h	; 9c7d  ..........$.&...
	defb 019h,01ah,048h,017h,048h,00bh,01ch,020h,015h,046h,04ch,04dh,04ch,047h,01fh,019h	; 9c8d  ..H.H.. .FLMLG..

; ----------------------------------------------------------------------
; DATOS donde_esta_la_bandera: Por hoyo: columna y linea, en puntos
;   0x9c9d..0x9cc1  (36 bytes)
DATA_donde_esta_la_bandera:
	defb 0d0h,037h,0d0h,077h,0d0h,037h,0d0h,057h,0d0h,02fh,0b0h,02fh,0d0h,06fh,0b0h,057h	; 9c9d  .7.w.7.W././.o.W
	defb 0b0h,02fh,0d0h,077h,0d8h,037h,0d0h,037h,0b8h,057h,0c8h,057h,0d0h,037h,0d0h,057h	; 9cad  ./.w.7.7.W.W.7.W
	defb 0d8h,057h,0d8h,06fh	; 9cbd

; ----------------------------------------------------------------------
; DATOS donde_empieza_la_vista_2: Todos ceros: no se usa
;   0x9cc1..0x9ce1  (32 bytes)
DATA_donde_empieza_la_vista_2:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9cc1  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9cd1  ................

; ----------------------------------------------------------------------
; DATOS donde_empieza_el_green_a_lo_ancho: Uno por hoyo
;   0x9ce1..0x9cf3  (18 bytes)
DATA_donde_empieza_el_green_a_lo_ancho:
	defb 0c0h,0c0h,0c0h,0c0h,0c0h,0a0h,0c0h,0a0h,0a0h,0c0h,0c0h,0c0h,0a0h,0c0h,0c0h,0c0h	; 9ce1  ................
	defb 0c0h,0c0h	; 9cf1

; ----------------------------------------------------------------------
; DATOS donde_empieza_el_green_a_lo_alto: Uno por hoyo
;   0x9cf3..0x9d05  (18 bytes)
DATA_donde_empieza_el_green_a_lo_alto:
	defb 02ch,06ch,02ch,04ch,024h,024h,064h,04ch,028h,06ch,02ch,02ch,04ch,04ch,02ch,04ch	; 9cf3  ,l,L$$dL(l,,LL,L
	defb 04ch,064h	; 9d03

; ----------------------------------------------------------------------
; DATOS donde_se_sale: De donde se da el primer golpe en cada hoyo
;   0x9d05..0x9d29  (36 bytes)
DATA_donde_se_sale:
	defb 014h,06eh,054h,04eh,010h,086h,014h,04eh,014h,02eh,034h,06eh,014h,02eh,034h,04eh	; 9d05  .nTN...N..4n..4N
	defb 010h,086h,013h,04eh,00fh,086h,02fh,066h,013h,04eh,00fh,066h,013h,06eh,033h,06eh	; 9d15  ...N../f.N.f.n3n
	defb 02fh,086h,00fh,086h	; 9d25

; ----------------------------------------------------------------------
; DATOS el_par: Tres, cuatro o cinco: 72 en total
;   0x9d29..0x9d3b  (18 bytes)
DATA_el_par:
	defb 004h,003h,005h,004h,005h,004h,004h,003h,004h,004h,005h,004h,003h,004h,004h,003h	; 9d29  ................
	defb 004h,005h	; 9d39

; ======================================================================
; CODIGO 0x9d3b..0x9e27  (236 bytes)
; ======================================================================


elige_la_direccion:
	call pinta_las_bolas		;9d3b   ; La de cada uno y su sombra
	ld hl,09e27h		;9d3e   ; letrero COURSE
	ld (0d028h),hl		;9d41   ; el letrero que se pinta
	call letrero_que_parpadea		;9d44   ; tres veces
	ld de,0b041h		;9d47
	call toca_un_ruido		;9d4a   ; por la voz B
	xor a			;9d4d   ; a cero
	ld (0d02ah),a		;9d4e   ; hacia donde apunta, de 1 a 64
	jr hacia_el_otro		;9d51
mira_la_palanca_de_la_flecha:
	call mira_la_suya		;9d53   ; A: 0, el boton; FFh, nada; o la direccion
	call parpadea_la_bola		;9d56   ; mientras, la bola parpadea
	or a			;9d59
	jr z,saca_seno_y_coseno		;9d5a
	cp 003h		;9d5c
	jp z,hacia_el_otro		;9d5e
	cp 007h		;9d61
	jp z,hacia_un_lado		;9d63
	jr mira_la_palanca_de_la_flecha		;9d66
hacia_un_lado:
	ld a,(0d04dh)		;9d68   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	cp 003h		;9d6b   ; ¿en el green?
	jr nz,uno_menos		;9d6d
	call resta_uno		;9d6f
uno_menos:
	call resta_uno		;9d72
	jr apunta_la_direccion		;9d75
resta_uno:
	ld a,(0d02ah)		;9d77   ; hacia donde apunta, de 1 a 64
	dec a			;9d7a
	cp 000h		;9d7b
	ret nz			;9d7d
	ld a,040h		;9d7e
	ret			;9d80
hacia_el_otro:
	ld a,(0d04dh)		;9d81   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	cp 003h		;9d84   ; ¿en el green?
	jr nz,uno_mas		;9d86
	call suma_uno		;9d88
uno_mas:
	call suma_uno		;9d8b
	jr apunta_la_direccion		;9d8e
suma_uno:
	ld a,(0d02ah)		;9d90   ; hacia donde apunta, de 1 a 64
	inc a			;9d93
	cp 041h		;9d94
	ret nz			;9d96
	ld a,001h		;9d97
	ret			;9d99
apunta_la_direccion:
	ld (0d02ah),a		;9d9a   ; hacia donde apunta, de 1 a 64
	ld a,(0d04dh)		;9d9d   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	cp 003h		;9da0   ; ¿en el green?
	jr nz,con_la_flecha		;9da2
	call apunta_en_el_green		;9da4   ; Una cruz alrededor de la bola
	ld de,00500h		;9da7
	jr espera_entre_direcciones		;9daa
con_la_flecha:
	call pinta_la_flecha		;9dac
	ld de,00300h		;9daf
espera_entre_direcciones:
	call parpadea_la_bola		;9db2   ; mientras, la bola parpadea
	dec de			;9db5
	ld a,d			;9db6
	or d			;9db7
	jr nz,espera_entre_direcciones		;9db8
	jr mira_la_palanca_de_la_flecha		;9dba
saca_seno_y_coseno:
	ld b,004h		;9dbc
	ld hl,09e2fh		;9dbe   ; senos
	push hl			;9dc1
	ld a,(0d02ah)		;9dc2   ; hacia donde apunta, de 1 a 64
	dec a			;9dc5
que_cuadrante:
	ld c,a			;9dc6
	sub 010h		;9dc7   ; 16 direcciones cada cuadrante
	jr c,cuadrante		;9dc9
	djnz que_cuadrante		;9dcb
	ld b,001h		;9dcd
cuadrante:
	ld a,b			;9dcf
	ld (0d02dh),a		;9dd0   ; el cuadrante hacia donde va la bola
	ld b,000h		;9dd3
	cp 001h		;9dd5
	jr z,lee_los_senos		;9dd7
	cp 003h		;9dd9
	jr z,lee_los_senos		;9ddb
	ld a,010h		;9ddd
	sub c			;9ddf
	ld c,a			;9de0
lee_los_senos:
	add hl,bc			;9de1
	ld a,(hl)			;9de2
	ld (0d02ch),a		;9de3   ; la parte a lo ancho de esa direccion
	pop hl			;9de6
	ld a,010h		;9de7
	sub c			;9de9
	ld c,a			;9dea
	add hl,bc			;9deb
	ld a,(hl)			;9dec
	ld (0d02bh),a		;9ded   ; la parte a lo alto de esa direccion
	ret			;9df0
pinta_la_flecha:
	ld hl,09f17h		;9df1   ; donde va la flecha a lo alto
	ld de,03b10h		;9df4
	call lee_su_sitio		;9df7   ; linea y columna
	ld hl,09ef7h		;9dfa   ; donde va la flecha a lo ancho
	ld de,03b11h		;9dfd
	call lee_su_sitio		;9e00   ; linea y columna
	ld b,014h		;9e03
	ld a,(0d02ah)		;9e05   ; hacia donde apunta, de 1 a 64
	dec a			;9e08
	sra a		;9e09   ; entre 2
	sla a		;9e0b
	sla a		;9e0d
	add a,b			;9e0f
	ld hl,03b12h		;9e10   ; el dibujo del sprite 24
	call 0004dh		;9e13   ; BIOS WRTVRM - Writes data in VRAM
	ret			;9e16
lee_su_sitio:
	ld a,(0d02ah)		;9e17   ; hacia donde apunta, de 1 a 64
	dec a			;9e1a
	sra a		;9e1b   ; entre 2
	ld c,a			;9e1d
	ld b,000h		;9e1e
	add hl,bc			;9e20
	ld a,(hl)			;9e21
	ex de,hl			;9e22
	call 0004dh		;9e23   ; BIOS WRTVRM - Writes data in VRAM
	ret			;9e26

; ----------------------------------------------------------------------
; DATOS letrero_COURSE
;   0x9e27..0x9e2f  (8 bytes)
DATA_letrero_COURSE:
	defb 000h,0ach,0b8h,0beh,0bbh,0bch,0aeh,000h	; 9e27  ........

; ----------------------------------------------------------------------
; DATOS senos: De 0 a 90 grados, en 16 partes
;   0x9e2f..0x9e40  (17 bytes)
DATA_senos:
	defb 000h,00ah,014h,01dh,026h,02fh,038h,03fh,047h,04dh,053h,058h,05ch,060h,062h,063h	; 9e2f  ....&/8?GMSX\`bc
	defb 064h	; 9e3f

; ======================================================================
; CODIGO 0x9e40..0x9ed7  (151 bytes)
; ======================================================================


apunta_en_el_green:		; Una cruz alrededor de la bola
	ld a,(0d02ah)		;9e40   ; hacia donde apunta, de 1 a 64
	dec a			;9e43
	ld hl,0d0eah		;9e44   ; de que cuadrante es la flecha
	cp 010h		;9e47
	jr nc,cuadrante_2		;9e49
	ld b,000h		;9e4b
	ld (hl),b			;9e4d   ; de que cuadrante es la flecha
	ld bc,00000h		;9e4e
	ld de,01000h		;9e51
	jr mide		;9e54
cuadrante_2:
	cp 020h		;9e56
	jr nc,cuadrante_3		;9e58   ; es de mas alla
	ld b,010h		;9e5a
	ld (hl),b			;9e5c   ; con que signos
	ld bc,02000h		;9e5d
	ld de,00010h		;9e60
	jr mide		;9e63
cuadrante_3:
	cp 030h		;9e65
	jr nc,cuadrante_4		;9e67
	ld b,011h		;9e69
	ld (hl),b			;9e6b
	ld bc,00020h		;9e6c   ; 32 bytes
	ld de,03000h		;9e6f
	jr mide		;9e72
cuadrante_4:
	ld b,001h		;9e74
	ld (hl),b			;9e76
	ld bc,04000h		;9e77
	ld de,00030h		;9e7a
mide:
	ld h,a			;9e7d
	ld a,b			;9e7e
	sub h			;9e7f
	add a,c			;9e80
	jp p,positivo		;9e81
	neg		;9e84   ; cambia de signo
positivo:
	ld c,a			;9e86
	ld a,d			;9e87
	sub h			;9e88
	add a,e			;9e89
	jp p,positivo_2		;9e8a
	neg		;9e8d   ; cambia de signo
positivo_2:
	ld e,a			;9e8f
	xor a			;9e90
	ld b,a			;9e91
	ld d,a			;9e92
	call seno_fino		;9e93
	ld a,(0d0eah)		;9e96   ; de que cuadrante es la flecha
	and 001h		;9e99
	ld a,h			;9e9b
	jr z,pon_la_columna		;9e9c
	neg		;9e9e   ; cambia de signo
pon_la_columna:
	add a,0aeh		;9ea0
	push de			;9ea2
	ld hl,03b10h		;9ea3   ; el dibujo del sprite 24
	call 0004dh		;9ea6   ; BIOS WRTVRM - Writes data in VRAM
	pop bc			;9ea9
	call seno_fino		;9eaa
	ld a,(0d0eah)		;9ead   ; de que cuadrante es la flecha
	and 010h		;9eb0
	ld a,h			;9eb2
	jr z,pon_la_linea		;9eb3
	neg		;9eb5   ; cambia de signo
pon_la_linea:
	add a,05eh		;9eb7
	ld hl,03b11h		;9eb9   ; el dibujo del sprite 24
	call 0004dh		;9ebc   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;9ebf
	ld a,010h		;9ec0
	call 0004dh		;9ec2   ; BIOS WRTVRM - Writes data in VRAM
	ret			;9ec5
seno_fino:
	ld hl,09ed7h		;9ec6   ; senos mas finos
	add hl,bc			;9ec9
	ld a,(hl)			;9eca
	ld h,00ch		;9ecb
	cp 001h		;9ecd
	ret z			;9ecf
	push de			;9ed0
	ld e,a			;9ed1
	call multiplica		;9ed2   ; H por E
	pop de			;9ed5
	ret			;9ed6

; ----------------------------------------------------------------------
; DATOS senos_mas_finos: Lo mismo, con 255 de tope
;   0x9ed7..0x9ee8  (17 bytes)
DATA_senos_mas_finos:
	defb 000h,019h,032h,04ah,062h,079h,08eh,0a2h,0b5h,0c6h,0d5h,0e2h,0edh,0f5h,0fbh,0ffh	; 9ed7  ..2Jby..........
	defb 001h	; 9ee7

; ----------------------------------------------------------------------
; DATOS colores_de_los_sprites
;   0x9ee8..0x9ef7  (15 bytes)
DATA_colores_de_los_sprites:
	defb 00fh,001h,005h,001h,001h,004h,00ah,00dh,00ah,008h,006h,00fh,00ch,00fh,004h	; 9ee8  ...............

; ----------------------------------------------------------------------
; DATOS donde_va_la_flecha_a_lo_ancho: 32 direcciones
;   0x9ef7..0x9f17  (32 bytes)
DATA_donde_va_la_flecha_a_lo_ancho:
	defb 058h,05ah,05ch,05eh,05fh,05fh,05fh,05fh,05fh,05fh,05fh,05fh,05fh,05eh,05ch,05ah	; 9ef7  XZ\^_________^\Z
	defb 058h,056h,054h,052h,051h,051h,051h,051h,051h,051h,051h,051h,051h,052h,054h,056h	; 9f07  XVTRQQQQQQQQQRTV

; ----------------------------------------------------------------------
; DATOS donde_va_la_flecha_a_lo_alto: 32 direcciones
;   0x9f17..0x9f37  (32 bytes)
DATA_donde_va_la_flecha_a_lo_alto:
	defb 0a1h,0a1h,0a1h,0a1h,0a1h,0a2h,0a4h,0a6h,0a8h,0aah,0ach,0aeh,0afh,0afh,0afh,0afh	; 9f17  ................
	defb 0afh,0afh,0afh,0afh,0afh,0aeh,0ach,0aah,0a8h,0a6h,0a4h,0a2h,0a1h,0a1h,0a1h,0a1h	; 9f27  ................

; ----------------------------------------------------------------------
; DATOS dibujos_de_la_flecha: Un cuarto: los otros tres salen dandoles la
;   vuelta
;   0x9f37..0xa057  (288 bytes)
DATA_dibujos_de_la_flecha:
	defb 000h,000h,038h,038h,000h,038h,07ch,07ch,07ch,038h,000h,000h,000h,000h,001h,001h	; 9f37  ..88.8|||8......
	defb 000h,000h,01ch,01ch,000h,01ch,03eh,03eh,03eh,01ch,000h,000h,000h,000h,080h,080h	; 9f47  ......>>>.......
	defb 000h,018h,01ch,004h,038h,07ch,07ch,07ch,038h,000h,000h,000h,000h,000h,006h,006h	; 9f57  ....8|||8.......
	defb 000h,000h,000h,00ch,00eh,002h,01ch,03eh,03eh,03eh,01ch,000h,000h,000h,000h,000h	; 9f67  .......>>>......
	defb 000h,00ch,00eh,006h,038h,07ch,07ch,07ch,038h,000h,000h,000h,000h,000h,018h,018h	; 9f77  ....8|||8.......
	defb 000h,000h,000h,000h,00ch,00eh,006h,038h,07ch,07ch,07ch,038h,000h,000h,000h,000h	; 9f87  .......8|||8....
	defb 000h,000h,00eh,006h,03ah,07ch,07ch,07ch,038h,000h,000h,000h,000h,000h,060h,060h	; 9f97  ....:|||8.....``
	defb 000h,000h,000h,000h,000h,000h,000h,01ch,00ch,074h,0f8h,0f8h,0f8h,070h,000h,000h	; 9fa7  .........t...p..
	defb 000h,000h,003h,007h,03bh,07ch,07ch,07ch,038h,000h,000h,001h,001h,001h,0c0h,0c0h	; 9fb7  ....;|||8.......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,018h,01ch,0ech,0f0h,0f0h,0f0h,0e0h,000h	; 9fc7  ................
	defb 000h,000h,003h,01dh,03eh,03eh,03eh,01ch,000h,000h,000h,001h,001h,0c1h,0c0h,000h	; 9fd7  ....>>>.........
	defb 000h,000h,080h,080h,080h,000h,000h,000h,000h,01ch,0ech,0f4h,0f0h,0f0h,0e0h,000h	; 9fe7  ................
	defb 000h,000h,007h,00fh,00fh,00fh,007h,000h,000h,000h,000h,0c1h,0c1h,001h,000h,000h	; 9ff7  ................
	defb 000h,060h,070h,0b0h,080h,080h,000h,000h,000h,00ch,0eeh,0f6h,0f0h,0f0h,0e0h,000h	; a007  .`p.............
	defb 000h,003h,007h,007h,007h,003h,000h,000h,000h,0c0h,0c0h,001h,001h,001h,000h,000h	; a017  ................
	defb 000h,0b0h,0d8h,0d8h,0c0h,080h,000h,000h,000h,000h,0ech,0f6h,0f6h,0f0h,0e0h,000h	; a027  ................
	defb 000h,001h,003h,003h,003h,001h,000h,0c0h,0c0h,000h,001h,003h,003h,003h,001h,000h	; a037  ................
	defb 000h,0c0h,0ech,0ech,0ech,0c0h,000h,000h,000h,000h,0c0h,0ech,0ech,0ech,0c0h,000h	; a047  ................

; ----------------------------------------------------------------------
; DATOS dibujos_de_la_bola_y_la_bandera
;   0xa057..0xa0f7  (160 bytes)
DATA_dibujos_de_la_bola_y_la_bandera:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,018h,018h,000h,000h,000h	; a057  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a067  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,018h,03ch,03ch,018h,000h,000h	; a077  ...........<<...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a087  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,018h,03ch,07eh,07eh,03ch,018h,000h	; a097  ..........<~~<..
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a0a7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,03ch,06eh,0dfh,0dfh,0ffh,0ffh,07eh,03ch	; a0b7  ........<n....~<
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a0c7  ................
	defb 020h,020h,0d8h,020h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a0d7    .  ...........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a0e7  ................

; ----------------------------------------------------------------------
; DATOS donde_va_la_golfista: Sus cinco sprites y el palo en cada postura
;   0xa0f7..0xa115  (30 bytes)
DATA_donde_va_la_golfista:
	defb 09eh,09eh,0aeh,0aeh,080h,094h,098h,09ch,0a0h,0a4h,0a0h,08dh,0abh,08bh,0b5h,089h	; a0f7  ................
	defb 0b2h,087h,0b3h,07fh,0b4h,078h,0abh,078h,0a2h,07ch,09fh,080h,09fh,07fh	; a107  .....x.x.|....

; ----------------------------------------------------------------------
; DATOS dibujos_de_la_golfista: Diez posturas de 160 bytes
;   0xa115..0xa755  (1600 bytes)
DATA_dibujos_de_la_golfista:
	defb 000h,000h,000h,000h,000h,001h,007h,00fh,00fh,00fh,01fh,01fh,03eh,01eh,00eh,007h	; a115  ............>...
	defb 000h,000h,000h,000h,000h,0e0h,0f8h,0fch,0fch,0fch,0dch,01ch,0ach,0a8h,008h,030h	; a125  ...............0
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h,001h,000h	; a135  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,020h,0e0h,050h,050h,0f0h,0c7h	; a145  .......... .PP..
	defb 001h,001h,001h,001h,000h,001h,001h,001h,003h,000h,000h,000h,000h,000h,000h,000h	; a155  ................
	defb 000h,000h,0f8h,0f0h,000h,0fch,0f8h,0f0h,0c0h,000h,000h,000h,000h,000h,000h,000h	; a165  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,003h,003h,007h,006h,006h	; a175  ................
	defb 0feh,0f8h,000h,000h,0e0h,000h,000h,000h,030h,0b0h,0b0h,030h,030h,030h,030h,030h	; a185  ........0..00000
	defb 010h,038h,01ch,008h,008h,010h,010h,010h,020h,020h,020h,040h,040h,000h,000h,080h	; a195  .8......   @@...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a1a5  ................
	defb 000h,000h,000h,000h,000h,003h,00fh,01fh,01fh,01fh,01eh,01ch,01ah,03ah,018h,00eh	; a1b5  .............:..
	defb 000h,000h,000h,000h,000h,0c0h,0f0h,0f8h,0f8h,0f8h,0f8h,038h,058h,058h,018h,070h	; a1c5  ...........8XX.p
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,005h,005h,007h,001h	; a1d5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0a0h,0a0h,0e0h,080h	; a1e5  ................
	defb 000h,000h,002h,001h,000h,001h,003h,003h,007h,000h,000h,000h,000h,000h,000h,000h	; a1f5  ................
	defb 0c0h,060h,030h,000h,0c0h,0e0h,0f0h,0f8h,0e0h,000h,000h,000h,000h,000h,000h,000h	; a205  .`0.............
	defb 003h,003h,001h,000h,000h,000h,000h,000h,000h,001h,001h,001h,003h,003h,007h,006h	; a215  ................
	defb 000h,080h,0c0h,0f0h,03eh,0c0h,000h,000h,010h,0b0h,0b0h,0b0h,0b0h,030h,030h,030h	; a225  ....>........000
	defb 000h,000h,000h,000h,001h,006h,018h,000h,080h,000h,000h,000h,000h,000h,000h,000h	; a235  ................
	defb 010h,038h,018h,060h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a245  .8.`............
	defb 000h,000h,000h,000h,000h,003h,00fh,01fh,01fh,01fh,03eh,03ch,07ah,03ah,018h,00eh	; a255  ..........><z:..
	defb 000h,000h,000h,000h,000h,0c0h,0f0h,0f8h,0f8h,0f8h,0f8h,038h,058h,058h,018h,070h	; a265  ...........8XX.p
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,005h,005h,007h,001h	; a275  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0a0h,0a0h,0e0h,080h	; a285  ................
	defb 003h,003h,003h,001h,000h,000h,002h,003h,007h,000h,000h,000h,000h,000h,000h,000h	; a295  ................
	defb 0c0h,0c0h,0c0h,0c0h,080h,000h,030h,030h,0d0h,000h,000h,000h,000h,000h,000h,000h	; a2a5  ......00........
	defb 000h,004h,004h,006h,003h,003h,001h,000h,000h,001h,001h,001h,003h,003h,007h,006h	; a2b5  ................
	defb 000h,020h,020h,020h,060h,0e0h,0c0h,080h,000h,090h,0a0h,0a0h,0b0h,030h,030h,030h	; a2c5  .   `........000
	defb 080h,040h,040h,020h,020h,010h,010h,00ah,00fh,006h,000h,000h,000h,000h,000h,000h	; a2d5  .@@  ...........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2e5  ................
	defb 000h,000h,000h,000h,000h,003h,00fh,01fh,01fh,01fh,03eh,0fch,07ah,03ah,018h,00eh	; a2f5  ..........>.z:..
	defb 000h,000h,000h,000h,000h,0c0h,0f0h,0f8h,0f8h,0f8h,0f8h,038h,058h,058h,018h,070h	; a305  ...........8XX.p
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,005h,005h,007h,001h	; a315  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0a0h,0a0h,0e0h,080h	; a325  ................
	defb 003h,003h,003h,001h,001h,000h,000h,002h,007h,000h,000h,000h,000h,000h,000h,000h	; a335  ................
	defb 0c0h,0c0h,0c0h,080h,000h,020h,030h,070h,070h,000h,000h,000h,000h,000h,000h,000h	; a345  ..... 0pp.......
	defb 000h,004h,004h,006h,006h,003h,003h,001h,000h,001h,001h,001h,003h,003h,006h,006h	; a355  ................
	defb 000h,020h,020h,060h,060h,0c0h,0c0h,000h,000h,030h,030h,030h,030h,030h,030h,030h	; a365  .  ``....0000000
	defb 040h,000h,040h,040h,040h,040h,040h,040h,040h,040h,0c0h,0c0h,0c0h,000h,000h,000h	; a375  @.@@@@@@@@......
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a385  ................
	defb 000h,000h,000h,000h,000h,003h,00fh,01fh,01fh,01fh,03eh,03ch,07ah,03ah,018h,00eh	; a395  ..........><z:..
	defb 000h,000h,000h,000h,000h,0c0h,0f0h,0f8h,0f8h,0f8h,0f8h,038h,058h,058h,018h,070h	; a3a5  ...........8XX.p
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,005h,005h,007h,001h	; a3b5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0a0h,0a0h,0e0h,080h	; a3c5  ................
	defb 003h,003h,003h,001h,001h,000h,000h,000h,003h,000h,000h,000h,000h,000h,000h,000h	; a3d5  ................
	defb 0c0h,0c0h,0c0h,080h,020h,030h,070h,0f0h,0f0h,000h,000h,000h,000h,000h,000h,000h	; a3e5  .... 0p.........
	defb 000h,004h,004h,004h,006h,006h,003h,003h,000h,001h,001h,001h,003h,003h,007h,006h	; a3f5  ................
	defb 000h,020h,020h,060h,0c0h,0c0h,080h,000h,000h,0b0h,0b0h,0b0h,0b0h,030h,030h,030h	; a405  .  `.........000
	defb 000h,000h,000h,002h,002h,004h,004h,008h,008h,050h,0f0h,060h,000h,000h,000h,000h	; a415  .........P.`....
	defb 080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a425  ................
	defb 000h,000h,000h,000h,000h,003h,00fh,01fh,01fh,01fh,01eh,03ch,03ah,03ah,018h,00eh	; a435  ...........<::..
	defb 000h,000h,000h,000h,000h,0c0h,0f0h,0f8h,0f8h,0f8h,0f8h,038h,058h,058h,018h,070h	; a445  ...........8XX.p
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,005h,005h,007h,001h	; a455  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0a0h,0a0h,0e0h,080h	; a465  ................
	defb 003h,003h,002h,000h,000h,001h,003h,003h,007h,000h,000h,000h,000h,000h,000h,000h	; a475  ................
	defb 0c0h,020h,020h,060h,0c0h,0e0h,0f0h,0f0h,0f0h,000h,000h,000h,000h,000h,000h,000h	; a485  .  `............
	defb 000h,004h,005h,007h,007h,01eh,00ch,000h,000h,001h,001h,001h,003h,003h,007h,006h	; a495  ................
	defb 000h,0c0h,0c0h,080h,000h,000h,000h,000h,000h,0b0h,0b0h,0b0h,0b0h,030h,030h,030h	; a4a5  .............000
	defb 000h,000h,003h,04ch,0f0h,060h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4b5  ...L.`..........
	defb 030h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4c5  0...............
	defb 000h,000h,000h,000h,000h,003h,00fh,01fh,01fh,01fh,01eh,01ch,01ah,03ah,018h,00eh	; a4d5  .............:..
	defb 000h,000h,000h,000h,000h,0c0h,0f0h,0f8h,0f8h,0f8h,0f8h,038h,058h,058h,018h,070h	; a4e5  ...........8XX.p
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,005h,005h,007h,001h	; a4f5  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0a0h,0a0h,0e0h,080h	; a505  ................
	defb 003h,003h,004h,000h,001h,003h,007h,007h,00fh,000h,000h,000h,000h,000h,000h,000h	; a515  ................
	defb 0c0h,020h,020h,060h,0c0h,0e0h,0e0h,0e0h,0e0h,000h,000h,000h,000h,000h,000h,000h	; a525  .  `............
	defb 000h,004h,009h,01fh,03eh,030h,000h,000h,000h,003h,003h,003h,003h,007h,006h,006h	; a535  ....>0..........
	defb 000h,0c0h,0c0h,080h,000h,000h,000h,000h,000h,060h,060h,060h,060h,060h,060h,060h	; a545  .........```````
	defb 040h,0e0h,0c0h,060h,018h,006h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a555  @..`............
	defb 000h,000h,000h,000h,000h,000h,080h,040h,008h,000h,000h,000h,000h,000h,000h,000h	; a565  .......@........
	defb 000h,000h,000h,000h,000h,003h,00fh,01fh,01fh,01fh,01eh,01ch,01ah,01ah,018h,00eh	; a575  ................
	defb 000h,000h,000h,000h,000h,0c0h,0f0h,0f8h,0f8h,0f8h,0f8h,038h,058h,05ch,018h,070h	; a585  ...........8X\.p
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,005h,005h,007h,0f1h	; a595  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0a0h,0a0h,0e0h,080h	; a5a5  ................
	defb 001h,000h,004h,003h,000h,003h,007h,007h,007h,000h,000h,000h,000h,000h,000h,000h	; a5b5  ................
	defb 0c0h,060h,060h,0e0h,000h,0e0h,0e0h,0e0h,0f0h,000h,000h,000h,000h,000h,000h,000h	; a5c5  .``.............
	defb 07eh,01fh,030h,000h,001h,000h,000h,000h,000h,006h,006h,006h,006h,006h,006h,006h	; a5d5  ~.0.............
	defb 000h,080h,080h,000h,0c0h,000h,000h,000h,000h,0c0h,0c0h,0e0h,060h,060h,060h,060h	; a5e5  ............````
	defb 060h,0e0h,0c0h,040h,040h,020h,020h,010h,010h,008h,008h,000h,000h,002h,002h,000h	; a5f5  `..@@  .........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a605  ................
	defb 000h,000h,000h,000h,000h,003h,00fh,01fh,01fh,01fh,01eh,01ch,01ah,01ah,008h,006h	; a615  ................
	defb 000h,000h,000h,000h,000h,0c0h,0f0h,0f8h,0f8h,0f8h,0fch,03ch,05eh,05ch,018h,070h	; a625  ...........<^\.p
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,003h,005h,0c5h,0e7h,079h	; a635  ...............y
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0a0h,0a0h,0e0h,080h	; a645  ................
	defb 000h,000h,00fh,007h,000h,007h,007h,007h,007h,000h,000h,000h,000h,000h,000h,000h	; a655  ................
	defb 0c0h,0c0h,0c0h,0c0h,000h,0c0h,0e0h,0e0h,0f0h,000h,000h,000h,000h,000h,000h,000h	; a665  ................
	defb 03fh,00fh,000h,000h,003h,000h,000h,000h,000h,006h,006h,006h,006h,006h,006h,006h	; a675  ?...............
	defb 000h,000h,000h,000h,080h,000h,000h,000h,000h,0c0h,0c0h,0e0h,060h,060h,060h,060h	; a685  ............````
	defb 007h,00eh,008h,008h,010h,010h,000h,020h,020h,020h,040h,040h,000h,000h,080h,080h	; a695  .......   @@....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6a5  ................
	defb 000h,000h,000h,000h,000h,007h,01fh,03fh,03fh,03fh,03dh,038h,034h,014h,000h,004h	; a6b5  .......???=84...
	defb 000h,000h,000h,000h,000h,080h,0e0h,0f0h,0f0h,0f0h,0f8h,07eh,0bch,0b8h,030h,0e0h	; a6c5  ...........~..0.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h,047h,0cbh,06bh,07fh,03bh	; a6d5  ...........G.k.;
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,040h,040h,0c0h,000h	; a6e5  ............@@..
	defb 001h,011h,01fh,00fh,000h,00fh,00fh,00fh,00fh,000h,000h,000h,000h,000h,000h,000h	; a6f5  ................
	defb 080h,080h,080h,080h,000h,080h,0c0h,0c0h,0e0h,000h,000h,000h,000h,000h,000h,000h	; a705  ................
	defb 01eh,00eh,000h,000h,007h,000h,000h,000h,000h,00dh,00dh,00dh,00ch,00ch,00ch,00ch	; a715  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h,0c0h,0c0h,0e0h,060h,060h	; a725  ..............``
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h,080h,000h,000h	; a735  ............@...
	defb 006h,00eh,013h,020h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a745  ... ............

; ======================================================================
; CODIGO 0xa755..0xa853  (254 bytes)
; ======================================================================


da_el_golpe:		; El palo sube y baja solo: la fuerza es donde este al apretar
	call pinta_las_bolas		;a755   ; La de cada uno y su sombra
	ld hl,0a853h		;a758
	ld (0d028h),hl		;a75b   ; el letrero que se pinta
	call letrero_que_parpadea		;a75e   ; tres veces
	ld de,0b041h		;a761
	call toca_un_ruido		;a764   ; por la voz B
	ld a,003h		;a767   ; empieza en 3
	ld (0d034h),a		;a769   ; por donde va el palo, de 1 a 9
otra_postura:
	call pinta_a_la_golfista		;a76c
	ld bc,00100h		;a76f
	ld a,(0d025h)		;a772   ; el palo: 0 a 9
	cp 009h		;a775   ; ¿el putt?
	jr nz,mira_el_boton_del_golpe		;a777
	ld bc,00150h		;a779
mira_el_boton_del_golpe:
	push bc			;a77c
	call mira_la_suya		;a77d   ; A: 0, el boton; FFh, nada; o la direccion
	call parpadea_la_bola		;a780   ; mientras, la bola parpadea
	or a			;a783
	jr z,golpea		;a784
	pop bc			;a786
	dec bc			;a787
	ld a,c			;a788
	or b			;a789
	jr nz,mira_el_boton_del_golpe		;a78a
	ld a,(0d035h)		;a78c   ; 0, el palo sube; 1, baja
	cp 000h		;a78f   ; ¿bajando?
	jr z,baja_el_palo		;a791
	ld a,(0d025h)		;a793   ; el palo: 0 a 9
	cp 009h		;a796   ; ¿el putt?
	jr nz,sube_el_palo		;a798
	ld a,(0d034h)		;a79a   ; por donde va el palo, de 1 a 9
	cp 007h		;a79d   ; ¿arriba, con el putt?
	jr z,arriba_del_todo		;a79f
sube_el_palo:
	ld a,(0d034h)		;a7a1   ; por donde va el palo, de 1 a 9
	cp 009h		;a7a4   ; ¿arriba del todo?
	jr z,arriba_del_todo		;a7a6
	inc a			;a7a8
	jr apunta_la_postura		;a7a9
arriba_del_todo:
	ld de,0b11eh		;a7ab
	call toca_un_ruido		;a7ae   ; por la voz B
	xor a			;a7b1
	jr cambia_de_sentido		;a7b2
baja_el_palo:
	ld a,(0d034h)		;a7b4   ; por donde va el palo, de 1 a 9
	cp 003h		;a7b7   ; ¿abajo del todo?
	jr z,abajo_del_todo		;a7b9
	dec a			;a7bb
apunta_la_postura:
	ld (0d034h),a		;a7bc   ; por donde va el palo, de 1 a 9
	jr otra_postura		;a7bf
abajo_del_todo:
	call calla_todo		;a7c1   ; silencio
	ld a,001h		;a7c4   ; empieza en 1
cambia_de_sentido:
	ld (0d035h),a		;a7c6   ; 0, el palo sube; 1, baja
	jr otra_postura		;a7c9
golpea:
	call pinta_las_bolas		;a7cb   ; La de cada uno y su sombra
	pop bc			;a7ce
	ld de,(0d034h)		;a7cf   ; por donde va el palo, de 1 a 9
	ld a,(0d027h)		;a7d3   ; la fuerza del golpe
	ld h,a			;a7d6
	call multiplica		;a7d7   ; H por E
	ld c,009h		;a7da   ; nueve partes de la fuerza del palo
	call divide		;a7dc   ; HL entre C
	ld a,l			;a7df
	ld (0d027h),a		;a7e0   ; la fuerza del golpe
baja_y_golpea:
	ld a,(0d034h)		;a7e3   ; por donde va el palo, de 1 a 9
	dec a			;a7e6
	ld (0d034h),a		;a7e7   ; por donde va el palo, de 1 a 9
	ld de,00c00h		;a7ea
espera_entre_posturas:
	dec de			;a7ed
	ld a,d			;a7ee
	or e			;a7ef
	jr nz,espera_entre_posturas		;a7f0
	call pinta_a_la_golfista		;a7f2
	ld a,(0d034h)		;a7f5   ; por donde va el palo, de 1 a 9
	cp 000h		;a7f8   ; ¿ya ha pegado?
	jr nz,baja_y_golpea		;a7fa
	ld de,0afe9h		;a7fc
	call toca_un_ruido		;a7ff   ; por la voz B
	ld a,(0d025h)		;a802   ; el palo: 0 a 9
	cp 009h		;a805   ; ¿el putt?
	jr z,sin_efecto		;a807
	call mira_la_suya		;a809   ; A: 0, el boton; FFh, nada; o la direccion
	cp 003h		;a80c
	jr nz,efecto_a_un_lado		;a80e
	ld a,0ffh		;a810
	jr apunta_el_efecto		;a812
efecto_a_un_lado:
	cp 007h		;a814
	jr nz,sin_efecto		;a816
	ld a,001h		;a818
	jr apunta_el_efecto		;a81a
sin_efecto:
	xor a			;a81c   ; a cero
apunta_el_efecto:
	ld (0d081h),a		;a81d   ; el efecto: FFh, a la izquierda; 1, a la derecha
	call que_pisa_la_bola		;a820   ; D, la clase: 1 arbol, 2 y 3 rocas, 4 y 5 fuera, 7 agua, 8 arena, 9 hierba alta, 10 calle
	ld a,d			;a823
	cp 009h		;a824   ; en la hierba alta
	jr z,pierde_un_tercio		;a826   ; Entre los arboles o en la hierba alta
	cp 001h		;a828
	jr z,pierde_un_tercio		;a82a   ; Entre los arboles o en la hierba alta
	cp 008h		;a82c   ; en la arena
	jr z,en_la_arena		;a82e   ; Con el sand wedge no pierde nada
	ret			;a830
pierde_un_tercio:		; Entre los arboles o en la hierba alta
	ld hl,(0d027h)		;a831   ; la fuerza del golpe
	sla l		;a834
	ld h,000h		;a836
	ld c,003h		;a838   ; dos tercios
	jr cuanto_le_queda		;a83a
en_la_arena:		; Con el sand wedge no pierde nada
	ld a,(0d025h)		;a83c   ; el palo: 0 a 9
	cp 008h		;a83f   ; ¿el sand wedge?
	ret z			;a841
	ld hl,(0d027h)		;a842   ; la fuerza del golpe
	sla l		;a845
	ld h,000h		;a847
	ld c,005h		;a849   ; dos quintos
cuanto_le_queda:
	call divide		;a84b   ; HL entre C
	ld a,l			;a84e
	ld (0d027h),a		;a84f   ; la fuerza del golpe
	ret			;a852

; ----------------------------------------------------------------------
; DATOS letrero_SHOOT
;   0xa853..0xa85b  (8 bytes)
DATA_letrero_SHOOT:
	defb 000h,0bch,0b1h,0b8h,0b8h,0bdh,000h,000h	; a853  ........

; ======================================================================
; CODIGO 0xa85b..0xaac0  (613 bytes)
; ======================================================================


pinta_a_la_golfista:
	ld b,004h		;a85b
	ld hl,03b14h		;a85d   ; el dibujo del sprite 24
	ld de,0a0f7h		;a860
otra_linea:
	call pon_uno_de_cada_cuatro		;a863   ; los sprites van de cuatro en cuatro bytes
	inc de			;a866
	djnz otra_linea		;a867
	ld b,004h		;a869
	ld hl,03b15h		;a86b   ; el dibujo del sprite 24
otra_columna:
	call pon_uno_de_cada_cuatro		;a86e   ; los sprites van de cuatro en cuatro bytes
	djnz otra_columna		;a871
	ld b,005h		;a873
	ld hl,03b16h		;a875   ; el dibujo del sprite 24
	ld de,0a0fch		;a878
otro_dibujo:
	call pon_uno_de_cada_cuatro		;a87b   ; los sprites van de cuatro en cuatro bytes
	inc de			;a87e
	djnz otro_dibujo		;a87f
	ld a,(0d034h)		;a881   ; por donde va el palo, de 1 a 9
	sla a		;a884
	ld c,a			;a886
	ld b,000h		;a887
	ld hl,0a101h		;a889
	add hl,bc			;a88c
	ex de,hl			;a88d
	ld hl,03b24h		;a88e   ; el dibujo del sprite 25
	push hl			;a891
	call pon_uno_de_cada_cuatro		;a892   ; los sprites van de cuatro en cuatro bytes
	pop hl			;a895
	inc hl			;a896
	inc de			;a897
	call pon_uno_de_cada_cuatro		;a898   ; los sprites van de cuatro en cuatro bytes
	ld a,(0d034h)		;a89b   ; por donde va el palo, de 1 a 9
	ld e,a			;a89e
	ld h,0a0h		;a89f
	call multiplica		;a8a1   ; H por E
	ld bc,0a115h		;a8a4
	add hl,bc			;a8a7
	ld de,01ca0h		;a8a8
	ld bc,000a0h		;a8ab
	call 0005ch		;a8ae   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;a8b1
haz_las_otras_flechas:		; De un cuarto de vuelta, las otras tres
	ld hl,09f37h		;a8b2   ; dibujos de la flecha
	ld de,0c500h		;a8b5
	push de			;a8b8
	ld bc,00120h		;a8b9
	ldir		;a8bc   ; 288 bytes
	pop hl			;a8be
	push hl			;a8bf
	ld b,008h		;a8c0
	call copia_del_reves_por_bloques		;a8c2
	ld b,009h		;a8c5
otra_de_espejo:
	push bc			;a8c7
	push hl			;a8c8
	call del_reves_las_dos_mitades		;a8c9
	pop hl			;a8cc
	ld de,00020h		;a8cd   ; otro dibujo de 32 bytes
	add hl,de			;a8d0   ; el siguiente
	pop bc			;a8d1
	djnz otra_de_espejo		;a8d2   ; nueve
	pop hl			;a8d4
	ld b,010h		;a8d5
	call copia_del_reves_por_bloques		;a8d7
	ld b,010h		;a8da
otra_del_reves:
	push bc			;a8dc
	push hl			;a8dd
	call espejo		;a8de
	pop hl			;a8e1
	ld de,00020h		;a8e2   ; un renglon de la pantalla
	add hl,de			;a8e5
	pop bc			;a8e6
	djnz otra_del_reves		;a8e7
	ret			;a8e9
copia_del_reves_por_bloques:
	push bc			;a8ea
	ld d,h			;a8eb
	ld e,l			;a8ec
	ld a,b			;a8ed
	ld bc,00040h		;a8ee
al_ultimo:
	add hl,bc			;a8f1
	dec a			;a8f2
	jr nz,al_ultimo		;a8f3
	ex de,hl			;a8f5
	ld bc,00020h		;a8f6   ; 32 bytes
	ldir		;a8f9   ; 32 bytes
	pop bc			;a8fb
	djnz copia_del_reves_por_bloques		;a8fc
	ret			;a8fe
del_reves_las_dos_mitades:
	push hl			;a8ff
	call del_reves		;a900   ; la mitad izquierda
	pop hl			;a903
	ld bc,00010h		;a904
	add hl,bc			;a907
	call del_reves		;a908   ; y la derecha
	ret			;a90b
del_reves:
	ld b,008h		;a90c
otro_byte:
	ld d,(hl)			;a90e   ; el de arriba
	push hl			;a90f
	push bc			;a910
	ld a,b			;a911
	ld b,000h		;a912
	add a,a			;a914   ; por 2
	ld c,a			;a915
	dec c			;a916
	add hl,bc			;a917
	pop bc			;a918
	ld e,(hl)			;a919   ; y el de abajo
	ld (hl),d			;a91a   ; cambiados
	pop hl			;a91b
	ld (hl),e			;a91c
	inc hl			;a91d
	djnz otro_byte		;a91e
	ret			;a920
espejo:
	ld b,010h		;a921
	ld c,b			;a923
otro_byte_2:
	ld a,(hl)			;a924   ; el de la izquierda
	call dale_la_vuelta_al_byte		;a925   ; del reves
	ld d,a			;a928
	push hl			;a929
	push bc			;a92a
	ld b,000h		;a92b
	add hl,bc			;a92d
	ld a,(hl)			;a92e   ; y el de la derecha
	call dale_la_vuelta_al_byte		;a92f
	ld e,a			;a932
	ld (hl),d			;a933   ; cambiados
	pop bc			;a934
	pop hl			;a935
	ld (hl),e			;a936
	inc hl			;a937
	djnz otro_byte_2		;a938
	ret			;a93a
dale_la_vuelta_al_byte:
	push bc			;a93b
	ld b,008h		;a93c
otro_bit_3:
	rla			;a93e   ; sale por un lado
	rr c		;a93f   ; y entra por el otro
	djnz otro_bit_3		;a941
	ld a,c			;a943
	pop bc			;a944
	ret			;a945
monta_el_hoyo:		; De piezas de 4 por 4; las del cartucho o las de la cinta
	ld a,(0d012h)		;a946   ; el hoyo, de 1 a 18
	dec a			;a949
	ld h,a			;a94a
	ld e,028h		;a94b
	call multiplica		;a94d   ; H por E
	ld de,099cdh		;a950   ; los 18 hoyos
	ld a,(0d003h)		;a953   ; 1, el recorrido es el de la cinta
	or a			;a956   ; ¿el del cartucho?
	jr z,de_la_cinta_o_no		;a957
	ld de,0ca00h		;a959   ; los de la cinta
de_la_cinta_o_no:
	add hl,de			;a95c
	push hl			;a95d
	pop ix		;a95e
	ld de,0c000h		;a960   ; el mapa del hoyo, caracter a caracter
	ld b,00ah		;a963
otra_fila_de_piezas:
	push bc			;a965
	ld b,008h		;a966
otra_pieza:
	push bc			;a968
	push de			;a969
	ld a,(ix+000h)		;a96a
	ld e,a			;a96d
	ld h,010h		;a96e
	call multiplica		;a970   ; H por E
	pop de			;a973
	ld bc,094edh		;a974   ; piezas del campo
	add hl,bc			;a977
	ld b,004h		;a978
otra_fila_de_la_pieza:
	push bc			;a97a
	ld bc,00004h		;a97b
	ldir		;a97e   ; cuatro caracteres
	ld bc,0001ch		;a980   ; y al renglon de abajo
	ex de,hl			;a983
	add hl,bc			;a984
	ex de,hl			;a985
	pop bc			;a986
	djnz otra_fila_de_la_pieza		;a987
	ex de,hl			;a989
	ld de,00080h		;a98a   ; vuelve arriba
	and a			;a98d
	sbc hl,de		;a98e
	ld de,00004h		;a990   ; la pieza siguiente
	add hl,de			;a993
	ex de,hl			;a994
	inc ix		;a995
	pop bc			;a997
	djnz otra_pieza		;a998
	ld hl,00060h		;a99a
	add hl,de			;a99d
	ex de,hl			;a99e
	pop bc			;a99f
	djnz otra_fila_de_piezas		;a9a0
	ret			;a9a2
pinta_el_marcador:
	ld a,(0d013h)		;a9a3   ; a quien le toca
	push af			;a9a6
	ld a,(0d04dh)		;a9a7   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	push af			;a9aa
	ld a,001h		;a9ab
	ld de,03ab8h		;a9ad
	ld ix,0d004h		;a9b0   ; los golpes del primero en este hoyo
	call el_de_uno		;a9b4
	ld a,(0d002h)		;a9b7   ; cuantos juegan
	cp 001h		;a9ba   ; ¿juega uno solo?
	jr z,a_quien_le_toca_2		;a9bc
	ld de,03ad8h		;a9be
	ld ix,0d00bh		;a9c1   ; los golpes del segundo en este hoyo
	call el_de_uno		;a9c5
	jr a_quien_le_toca_2		;a9c8
el_de_uno:
	push de			;a9ca
	ld (0d013h),a		;a9cb   ; a quien le toca
	ld a,(ix+000h)		;a9ce
	cp 064h		;a9d1
	jr c,sus_golpes		;a9d3
	ld a,063h		;a9d5
sus_golpes:
	ld l,a			;a9d7
	ld h,000h		;a9d8
	ld (0d021h),hl		;a9da   ; el numero que se pinta
	ld a,002h		;a9dd   ; empieza en 2
	ld (0d020h),a		;a9df   ; con cuantas cifras
	ld (0d023h),de		;a9e2   ; donde se pinta
	call pinta_un_numero		;a9e6   ; con las cifras de D020
	ld a,(ix+002h)		;a9e9
	cp 000h		;a9ec
	jr z,no_ha_acabado		;a9ee
	ld hl,00000h		;a9f0
	jr pinta_la_distancia		;a9f3
no_ha_acabado:
	ld a,(ix+001h)		;a9f5
	call distancia_en_metros		;a9f8
pinta_la_distancia:
	ld (0d021h),hl		;a9fb   ; el numero que se pinta
	ld hl,00004h		;a9fe
	pop de			;aa01
	add hl,de			;aa02
	ld (0d023h),hl		;aa03   ; donde se pinta
	ld a,003h		;aa06   ; empieza en 3
	ld (0d020h),a		;aa08   ; con cuantas cifras
	call pinta_un_numero		;aa0b   ; con las cifras de D020
	ret			;aa0e
distancia_en_metros:
	ld (0d04dh),a		;aa0f   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	call distancia_hasta_el_hoyo		;aa12   ; La raiz de la suma de los cuadrados
	ld h,000h		;aa15
	ld l,a			;aa17
	ld a,(0d04dh)		;aa18   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	cp 003h		;aa1b   ; ¿en el green?
	jr z,distancia_en_el_green		;aa1d
	ld h,l			;aa1f
	ld e,002h		;aa20   ; en el campo, el doble
	call multiplica		;aa22   ; H por E
	ret			;aa25
distancia_en_el_green:
	ld c,002h		;aa26   ; en el green, media unidad
	call divide		;aa28   ; HL entre C
	ld h,000h		;aa2b
	ret			;aa2d
a_quien_le_toca_2:
	pop af			;aa2e
	ld (0d04dh),a		;aa2f   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	pop af			;aa32
	ld (0d013h),a		;aa33   ; a quien le toca
	ld ix,0d004h		;aa36   ; los golpes del primero en este hoyo
	ld bc,09d00h		;aa3a
	ld a,(0d013h)		;aa3d   ; a quien le toca
	cp 001h		;aa40   ; ¿el primero?
	jr z,pinta_el_viento		;aa42
	ld ix,0d00bh		;aa44   ; los golpes del segundo en este hoyo
	ld bc,0009dh		;aa48
pinta_el_viento:
	ld a,b			;aa4b
	ld hl,03ab4h		;aa4c   ; el dibujo del sprite 21
	call 0004dh		;aa4f   ; BIOS WRTVRM - Writes data in VRAM
	ld a,c			;aa52
	ld hl,03ad4h		;aa53   ; el dibujo del sprite 22
	call 0004dh		;aa56   ; BIOS WRTVRM - Writes data in VRAM
	ld a,(ix+001h)		;aa59
	cp 003h		;aa5c
	jr z,pinta_la_cuesta		;aa5e
	ld hl,0d016h		;aa60   ; hacia donde sopla el viento, de 1 a 8
	ld a,0b6h		;aa63
	push hl			;aa65
	push af			;aa66
	ld hl,0aac0h		;aa67
	jr el_recuadro		;aa6a
pinta_la_cuesta:
	ld hl,0d014h		;aa6c   ; hacia donde cae el green, de 1 a 8
	ld a,0d0h		;aa6f
	push hl			;aa71
	push af			;aa72
	ld hl,0aac4h		;aa73
el_recuadro:
	ld de,03a81h		;aa76
	ld bc,00004h		;aa79
	call 0005ch		;aa7c   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld b,003h		;aa7f
	ld hl,03aa0h		;aa81   ; el dibujo del sprite 21
otro_renglon:
	push bc			;aa84
	ld bc,00006h		;aa85
	push hl			;aa88
	ld a,019h		;aa89
	call 00056h		;aa8b   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;aa8e
	ld de,00020h		;aa8f   ; un renglon de la pantalla
	add hl,de			;aa92
	pop bc			;aa93
	djnz otro_renglon		;aa94
	pop af			;aa96
	ld hl,03ac3h		;aa97   ; el dibujo del sprite 22
	call 0004dh		;aa9a   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;aa9d
	push hl			;aa9e
	ld a,(hl)			;aa9f
	dec a			;aaa0
	ld b,000h		;aaa1
	ld c,a			;aaa3
	ld hl,0aac8h		;aaa4
	add hl,bc			;aaa7
	ld c,(hl)			;aaa8
	ld hl,03aa1h		;aaa9   ; el dibujo del sprite 21
	add hl,bc			;aaac
	ld b,0c4h		;aaad
	add a,b			;aaaf
	call 0004dh		;aab0   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;aab3
	inc hl			;aab4
	ld a,(hl)			;aab5
	ld b,0a0h		;aab6
	add a,b			;aab8
	ld hl,03ac2h		;aab9   ; el dibujo del sprite 22
	call 0004dh		;aabc   ; BIOS WRTVRM - Writes data in VRAM
	ret			;aabf

; ----------------------------------------------------------------------
; DATOS flecha_del_viento_y_del_green
;   0xaac0..0xaac8  (8 bytes)
DATA_flecha_del_viento_y_del_green:
	defb 0c0h,0b2h,0b7h,0adh,0bch,0b5h,0b8h,0b9h	; aac0  ........

; ----------------------------------------------------------------------
; DATOS donde_va_esa_flecha
;   0xaac8..0xaad0  (8 bytes)
DATA_donde_va_esa_flecha:
	defb 001h,000h,020h,040h,041h,043h,023h,003h	; aac8  .. @AC#.

; ======================================================================
; CODIGO 0xaad0..0xad40  (624 bytes)
; ======================================================================


letrero_que_parpadea:
	ld b,003h		;aad0
otro_parpadeo:
	push bc			;aad2
	xor a			;aad3
	ld bc,00008h		;aad4
	ld hl,03af5h		;aad7   ; el dibujo del sprite 23
	push bc			;aada
	push hl			;aadb
	call 00056h		;aadc   ; BIOS FILVRM - Fills VRAM with value
	call espera_de_una		;aadf   ; un momento
	ld hl,(0d028h)		;aae2   ; el letrero que se pinta
	pop de			;aae5
	pop bc			;aae6
	call 0005ch		;aae7   ; BIOS LDIRVM - Block transfers to VRAM from memory
	call espera_de_dos		;aaea
	pop bc			;aaed
	djnz otro_parpadeo		;aaee
	ret			;aaf0
pinta_un_numero:
	ld hl,(0d021h)		;aaf1   ; el numero que se pinta
	ld a,(0d020h)		;aaf4   ; con cuantas cifras
	cp 001h		;aaf7   ; ¿una cifra?
	jr z,saca_unidades		;aaf9
	cp 002h		;aafb   ; ¿dos?
	jr z,dos_cifras		;aafd
	ld hl,(0d021h)		;aaff   ; el numero que se pinta
	ld de,00064h		;ab02
	call 00020h		;ab05   ; BIOS DCOMPR - Compares HL with DE
	jr nc,saca_centenas		;ab08
	call pinta_un_cero		;ab0a
dos_cifras:
	ld de,0000ah		;ab0d
	call 00020h		;ab10   ; BIOS DCOMPR - Compares HL with DE
	jr nc,saca_decenas		;ab13
	call pinta_un_cero		;ab15
	jr saca_unidades		;ab18
saca_centenas:
	ld de,00064h		;ab1a
	call saca_una_cifra		;ab1d
saca_decenas:
	ld de,0000ah		;ab20
	call saca_una_cifra		;ab23
saca_unidades:
	ld de,00001h		;ab26
	call saca_una_cifra		;ab29
	ret			;ab2c
saca_una_cifra:
	xor a			;ab2d
	and a			;ab2e
	ld hl,(0d021h)		;ab2f   ; el numero que se pinta
otra_resta_2:
	inc a			;ab32
	sbc hl,de		;ab33
	jr nc,otra_resta_2		;ab35
	add hl,de			;ab37
	ld (0d021h),hl		;ab38   ; el numero que se pinta
	dec a			;ab3b
	ld b,0a0h		;ab3c
	add a,b			;ab3e
pinta_una_cifra:
	ld hl,(0d023h)		;ab3f   ; donde se pinta
	push hl			;ab42
	call 0004dh		;ab43   ; BIOS WRTVRM - Writes data in VRAM
	pop hl			;ab46
	inc hl			;ab47
	ld (0d023h),hl		;ab48   ; donde se pinta
	ret			;ab4b
pinta_un_cero:
	push hl			;ab4c
	xor a			;ab4d
	call pinta_una_cifra		;ab4e
	pop hl			;ab51
	ret			;ab52
parpadea_la_bola:
	push af			;ab53
	push bc			;ab54
	push de			;ab55
	push hl			;ab56
	push ix		;ab57
	push iy		;ab59
	ld de,(0d082h)		;ab5b   ; lo que falta para que parpadee la bola
	dec de			;ab5f
	ld hl,00500h		;ab60
	call 00020h		;ab63   ; BIOS DCOMPR - Compares HL with DE
	jr nc,cuenta		;ab66
	ld de,00500h		;ab68
cuenta:
	ld (0d082h),de		;ab6b   ; lo que falta para que parpadee la bola
	ld a,e			;ab6f
	or a			;ab70
	jr nz,ya		;ab71
	ld a,d			;ab73
	or a			;ab74
	jr z,enciendela		;ab75
	cp 002h		;ab77
	jr nz,ya		;ab79
	ld a,0d0h		;ab7b   ; empieza en 208
	ld (0d01fh),a		;ab7d   ; la linea de la bola en la pantalla
	call altura_y_sombra		;ab80
	jr ya		;ab83
enciendela:
	call pinta_las_bolas		;ab85   ; La de cada uno y su sombra
	ld de,00600h		;ab88
	ld (0d082h),de		;ab8b   ; lo que falta para que parpadee la bola
ya:
	pop iy		;ab8f   ; como si no hubiera pasado nada
	pop ix		;ab91
	pop hl			;ab93
	pop de			;ab94
	pop bc			;ab95
	pop af			;ab96
	ret			;ab97
mira_las_tres_palancas:
	xor a			;ab98
	call 000d8h		;ab99   ; BIOS GTTRIG - Returns current trigger status
	or a			;ab9c
	jr nz,boton		;ab9d
	ld a,001h		;ab9f   ; el boton de la palanca 1
	call 000d8h		;aba1   ; BIOS GTTRIG - Returns current trigger status
	or a			;aba4
	jr nz,boton		;aba5
	ld a,002h		;aba7   ; el de la 2
	call 000d8h		;aba9   ; BIOS GTTRIG - Returns current trigger status
	or a			;abac
	jr nz,boton		;abad
	xor a			;abaf
	call 000d5h		;abb0   ; BIOS GTSTCK - Returns the joystick status
	or a			;abb3
	ret nz			;abb4
	ld a,001h		;abb5
	call 000d5h		;abb7   ; BIOS GTSTCK - Returns the joystick status
	or a			;abba
	ret nz			;abbb
	ld a,002h		;abbc
	call 000d5h		;abbe   ; BIOS GTSTCK - Returns the joystick status
	or a			;abc1
	ret nz			;abc2
	ld a,0ffh		;abc3
	ret			;abc5
mira_la_suya:		; A: 0, el boton; FFh, nada; o la direccion
	ld a,(0d0e9h)		;abc6   ; con que se juega ahora: 0 teclado, 1 y 2 mandos
	call 000d8h		;abc9   ; BIOS GTTRIG - Returns current trigger status
	or a			;abcc
	jr nz,boton		;abcd
	ld a,(0d0e9h)		;abcf   ; con que se juega ahora: 0 teclado, 1 y 2 mandos
	call 000d5h		;abd2   ; BIOS GTSTCK - Returns the joystick status
	or a			;abd5
	ret nz			;abd6
	ld a,0ffh		;abd7
	ret			;abd9
boton:
	xor a			;abda
	ret			;abdb
espera_corta:
	ld de,01000h		;abdc
	jr otra_vuelta		;abdf
espera_de_nueve:
	call espera_de_una		;abe1   ; un momento
espera_de_ocho:
	call espera_de_una		;abe4   ; un momento
	call espera_de_una		;abe7   ; un momento
	call espera_de_una		;abea   ; un momento
espera_de_cinco:
	call espera_de_una		;abed   ; un momento
	call espera_de_una		;abf0   ; un momento
	call espera_de_una		;abf3   ; un momento
espera_de_dos:
	call espera_de_una		;abf6   ; un momento
espera_de_una:
	ld de,04000h		;abf9
otra_vuelta:
	dec de			;abfc
	ld a,d			;abfd
	or e			;abfe
	jr nz,otra_vuelta		;abff
	ret			;ac01
a_quien_le_toca:		; "PLAYER 1"; con 99 golpes, se retira
	ld hl,03af5h		;ac02   ; el dibujo del sprite 23
	ld de,0b6cch		;ac05
	ld a,(0d013h)		;ac08   ; a quien le toca
	cp 001h		;ac0b   ; ¿el primero?
	jr z,ponlo_2		;ac0d
	ld de,0b6d5h		;ac0f
ponlo_2:
	push af			;ac12
	call letrero		;ac13   ; HL, a donde; DE, que dice, hasta FFh
	call espera_de_nueve		;ac16   ; un rato
	call espera_de_nueve		;ac19   ; un rato
	ld hl,0d004h		;ac1c   ; los golpes del primero en este hoyo
	pop af			;ac1f
	cp 001h		;ac20
	jr z,mira_si_se_retira		;ac22
	ld hl,0d00bh		;ac24   ; los golpes del segundo en este hoyo
mira_si_se_retira:
	ld a,(hl)			;ac27   ; los golpes del segundo en este hoyo
	cp 063h		;ac28
	ret c			;ac2a
	ld de,0b041h		;ac2b
	call toca_un_ruido		;ac2e   ; por la voz B
	call apunta_los_golpes		;ac31   ; En la tarjeta, y el letrero de como ha quedado
	ld a,001h		;ac34   ; empieza en 1
	ld (0d04eh),a		;ac36   ; 1, la bola ha entrado
	ret			;ac39
prepara_el_sonido:		; Cuelga la interrupcion
	di			;ac3a
	call 00090h		;ac3b   ; BIOS GICINI - Initialises PSG and sets initial value for the PLAY statement
	di			;ac3e
	xor a			;ac3f
	ld hl,0e400h		;ac40   ; por donde va la voz A
	ld de,0e401h		;ac43   ; por donde va la voz A
	ld bc,00100h		;ac46
	ld (hl),a			;ac49   ; por donde va la voz A
	ldir		;ac4a   ; 256 bytes
	ld ix,0fd9fh		;ac4c   ; el gancho de la interrupcion
	ld de,0ad44h		;ac50
	ld (ix+000h),0c3h		;ac53   ; un JP
	ld (ix+001h),e		;ac57   ; la voz: por donde va
	ld (ix+002h),d		;ac5a   ; la voz: la pila de repeticiones
	ld a,007h		;ac5d
	call 00096h		;ac5f   ; BIOS RDPSG - Reads value from PSG-register
	and 0c0h		;ac62
	or 038h		;ac64   ; sin ruido
	ld e,a			;ac66
	ld a,007h		;ac67
	call escribe_en_el_PSG		;ac69
	ld e,000h		;ac6c
	ld a,008h		;ac6e
	call escribe_en_el_PSG		;ac70
	inc a			;ac73
	call escribe_en_el_PSG		;ac74
	inc a			;ac77
	call escribe_en_el_PSG		;ac78
	ei			;ac7b
	ret			;ac7c
toca:		; HL, DE y BC, las voces; A, cuales, un bit cada una
	di			;ac7d
	push ix		;ac7e
	push bc			;ac80
	push de			;ac81
	push hl			;ac82
	ld c,a			;ac83
	ld a,(0e408h)		;ac84   ; las voces que suenan, un bit cada una
	or c			;ac87
	and 00fh		;ac88
	ex af,af'			;ac8a   ; lo guarda en los de repuesto
	xor a			;ac8b
	ld (0e408h),a		;ac8c   ; las voces que suenan, un bit cada una
	ld a,c			;ac8f
	bit 3,a		;ac90   ; ¿el ruido?
	jp nz,sin_ruido		;ac92
	and 007h		;ac95   ; de 0 a 7
	rla			;ac97
	rla			;ac98
	rla			;ac99
abre_las_voces:
	ld e,a			;ac9a
	ld a,007h		;ac9b
	call 00096h		;ac9d   ; BIOS RDPSG - Reads value from PSG-register
	or e			;aca0
	ld e,a			;aca1
	ld a,007h		;aca2   ; que voces suenan, y cual lleva ruido
	call 00093h		;aca4   ; BIOS WRTPSG - Writes data to PSG-register
	ld b,004h		;aca7
	ld iy,0e400h		;aca9   ; por donde va la voz A
otra_voz:
	pop hl			;acad
	rr c		;acae
	call c,empieza_una_voz		;acb0
	inc iy		;acb3
	inc iy		;acb5
	djnz otra_voz		;acb7
	ex af,af'			;acb9   ; y lo recupera
	ld (0e408h),a		;acba   ; las voces que suenan, un bit cada una
	ei			;acbd
	ret			;acbe
sin_ruido:
	ld a,038h		;acbf
	jr abre_las_voces		;acc1
empieza_una_voz:
	ld (iy+000h),l		;acc3   ; por donde va
	ld (iy+001h),h		;acc6
	ld a,004h		;acc9
	sub b			;accb
	ld d,a			;accc
	cp 003h		;accd
	jp z,valores_de_principio		;accf
	sla a		;acd2
	ld e,000h		;acd4
	call 00093h		;acd6   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;acd9
	call 00093h		;acda   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,d			;acdd
	add a,008h		;acde
	ld e,008h		;ace0
	call 00093h		;ace2   ; BIOS WRTPSG - Writes data to PSG-register
valores_de_principio:
	push hl			;ace5
	pop ix		;ace6
	ld de,00008h		;ace8
	add hl,de			;aceb
	ld (ix+002h),l		;acec   ; la pila de las repeticiones
	ld (ix+003h),h		;acef   ; la voz: la pila de repeticiones
	ld (ix+004h),001h		;acf2   ; que suene ya
	ld (ix+007h),000h		;acf6   ; sin subir ni bajar
	ld (ix+005h),03ch		;acfa   ; lo que dura
	ld (ix+006h),000h		;acfe   ; la forma de la envolvente
	ld a,c			;ad02
	bit 3,a		;ad03   ; ¿el ruido?
	ret nz			;ad05
	ld (ix+008h),001h		;ad06   ; en cuantas partes
	ret			;ad0a
calla:		; A, que voces
	di			;ad0b
	and 00fh		;ad0c
	ld d,a			;ad0e
	cpl			;ad0f   ; las que no estan apretadas, a cero
	ld hl,0e408h		;ad10   ; las voces que suenan, un bit cada una
	and (hl)			;ad13   ; las voces que suenan, un bit cada una
	ld (hl),a			;ad14   ; las voces que suenan, un bit cada una
	ld a,d			;ad15
	bit 3,a		;ad16   ; ¿el ruido?
	jr nz,calla_el_ruido		;ad18
	ld a,008h		;ad1a
	ld e,000h		;ad1c
	rr d		;ad1e
	call c,escribe_en_el_PSG		;ad20
	inc a			;ad23
	rr d		;ad24
	call c,escribe_en_el_PSG		;ad26
	inc a			;ad29
	rr d		;ad2a
	call c,escribe_en_el_PSG		;ad2c
	ei			;ad2f
	ret			;ad30
calla_el_ruido:
	ld a,007h		;ad31   ; el registro de la mezcla
	call lee_la_copia_del_PSG		;ad33
	or 038h		;ad36
	ld e,a			;ad38
	ld a,007h		;ad39
	call escribe_en_el_PSG		;ad3b
	ei			;ad3e
	ret			;ad3f

; ----------------------------------------------------------------------
; DATOS que_voces_suenan_sin_usar: LD A,(E408); RET. No la llama nadie
;   0xad40..0xad44  (4 bytes)
DATA_que_voces_suenan_sin_usar:
	defb 03ah,008h,0e4h,0c9h	; ad40

; ======================================================================
; CODIGO 0xad44..0xaf00  (444 bytes)
; ======================================================================


interrupcion:		; Las tres voces, una vez por cuadro
	di			;ad44
	push af			;ad45
	ld bc,00008h		;ad46
	ld d,001h		;ad49
	ld ix,(0e400h)		;ad4b   ; por donde va la voz A
	call una_voz		;ad4f
	ld bc,00209h		;ad52
	ld d,002h		;ad55
	ld ix,(0e402h)		;ad57   ; por donde va la voz B
	call una_voz		;ad5b
	ld bc,0040ah		;ad5e
	ld d,004h		;ad61
	ld ix,(0e404h)		;ad63   ; por donde va la voz C
	call una_voz		;ad67
	pop af			;ad6a
	ei			;ad6b
	ret			;ad6c
una_voz:
	ld a,(0e408h)		;ad6d   ; las voces que suenan, un bit cada una
	and d			;ad70
	ret z			;ad71
	dec (ix+004h)		;ad72   ; todavia dura
	ret nz			;ad75
	inc (ix+004h)		;ad76   ; la voz: lo que le queda a la nota
siguiente_orden:
	ld l,(ix+000h)		;ad79   ; por donde va
	ld h,(ix+001h)		;ad7c   ; la voz: por donde va
	push hl			;ad7f
	pop iy		;ad80
	ld a,(iy+000h)		;ad82   ; el byte que toca de la musica
	cp 060h		;ad85   ; una nota
	jp c,nota		;ad87
	cp 070h		;ad8a   ; el volumen
	jp c,volumen		;ad8c
	cp 080h		;ad8f   ; la envolvente
	jp c,forma_de_la_envolvente		;ad91
	jp z,silencio		;ad94   ; 80h, silencio
	cp 082h		;ad97   ; cuanto dura
	jp z,duracion		;ad99
	cp 084h		;ad9c   ; 83h, sube o baja el tono
	jp c,transporte		;ad9e
	jp z,periodo_de_la_envolvente		;ada1   ; 84h, el periodo de la envolvente
	cp 08ah		;ada4   ; en cuantas partes
	jp z,en_cuantas_partes		;ada6
	cp 08ch		;ada9   ; 8Bh, empieza una repeticion
	jp c,empieza_repeticion		;adab
	jp z,acaba_repeticion		;adae   ; 8Ch, acaba
	jp se_acabo_la_voz		;adb1
pasa_de_orden:
	inc iy		;adb4
apunta_por_donde_va:
	push iy		;adb6
	pop hl			;adb8
	ld (ix+000h),l		;adb9   ; la voz: por donde va
	ld (ix+001h),h		;adbc   ; la voz: por donde va
	jp siguiente_orden		;adbf
se_acabo_la_voz:
	ld a,c			;adc2
	ld e,000h		;adc3
	call escribe_en_el_PSG		;adc5
	ld a,d			;adc8
	bit 3,a		;adc9   ; ¿el ruido?
	jr nz,quita_el_ruido		;adcb
quita_su_bit:
	cpl			;adcd   ; las que no estan apretadas, a cero
	ld hl,0e408h		;adce   ; las voces que suenan, un bit cada una
	and (hl)			;add1   ; las voces que suenan, un bit cada una
	ld (hl),a			;add2   ; las voces que suenan, un bit cada una
	ret			;add3
quita_el_ruido:
	ld a,007h		;add4   ; el registro de la mezcla
	call lee_la_copia_del_PSG		;add6
	or 038h		;add9
	ld e,a			;addb
	ld a,007h		;addc
	call escribe_en_el_PSG		;adde
	ld a,d			;ade1
	jr quita_su_bit		;ade2
nota:
	add a,(ix+007h)		;ade4   ; lo que sube o baja el tono
	call tono_de_la_nota		;ade7
	ld e,l			;adea
	ld a,b			;adeb
	call escribe_en_el_PSG		;adec
	ld e,h			;adef
	inc a			;adf0
	call escribe_en_el_PSG		;adf1
cuanto_dura:
	ld a,(ix+005h)		;adf4   ; la voz: lo que dura
	ld e,(ix+008h)		;adf7   ; la voz: en cuantas partes
la_mitad:
	dec e			;adfa
	jr z,apunta_lo_que_dura		;adfb
	srl a		;adfd   ; entre 2
	jr la_mitad		;adff
apunta_lo_que_dura:
	ld (ix+004h),a		;ae01   ; lo que le queda
	ld e,(ix+006h)		;ae04   ; la forma de la envolvente
	ld a,00dh		;ae07
	call escribe_en_el_PSG		;ae09
	inc iy		;ae0c
	push iy		;ae0e
	pop hl			;ae10
	ld (ix+000h),l		;ae11   ; la voz: por donde va
	ld (ix+001h),h		;ae14   ; la voz: por donde va
	ret			;ae17
silencio:
	ld a,d			;ae18
	bit 3,a		;ae19   ; ¿el ruido?
	jp nz,cuanto_dura		;ae1b
	ld e,000h		;ae1e
	ld a,b			;ae20
	call escribe_en_el_PSG		;ae21
	inc a			;ae24
	call escribe_en_el_PSG		;ae25
	jp cuanto_dura		;ae28
volumen:
	sub 0c0h		;ae2b
	ld e,a			;ae2d
	ld a,c			;ae2e
	call escribe_en_el_PSG		;ae2f
	jp pasa_de_orden		;ae32   ; la orden siguiente
duracion:
	inc iy		;ae35
	ld a,(iy+000h)		;ae37   ; el byte que toca de la musica
	ld (ix+005h),a		;ae3a   ; la voz: lo que dura
	jp pasa_de_orden		;ae3d   ; la orden siguiente
transporte:
	inc iy		;ae40
	ld a,(iy+000h)		;ae42   ; el byte que toca de la musica
	ld (ix+007h),a		;ae45   ; la voz: lo que sube o baja el tono
	jp pasa_de_orden		;ae48   ; la orden siguiente
periodo_de_la_envolvente:
	inc iy		;ae4b
	ld e,(iy+000h)		;ae4d
	ld a,00bh		;ae50
	call escribe_en_el_PSG		;ae52
	inc iy		;ae55
	ld e,(iy+000h)		;ae57
	inc a			;ae5a
	call escribe_en_el_PSG		;ae5b
	jp pasa_de_orden		;ae5e   ; la orden siguiente
forma_de_la_envolvente:
	sub 0d0h		;ae61
	ld (ix+006h),a		;ae63   ; la voz: la forma de la envolvente
	ld e,a			;ae66
	ld a,00dh		;ae67
	call escribe_en_el_PSG		;ae69
	ld e,010h		;ae6c
	ld a,c			;ae6e
	call escribe_en_el_PSG		;ae6f
	jp pasa_de_orden		;ae72   ; la orden siguiente
en_cuantas_partes:
	inc iy		;ae75
	ld a,(iy+000h)		;ae77   ; el byte que toca de la musica
	ld (ix+008h),a		;ae7a   ; la voz: en cuantas partes
	jp pasa_de_orden		;ae7d   ; la orden siguiente
empieza_repeticion:
	push de			;ae80
	inc iy		;ae81
	ld a,(iy+000h)		;ae83   ; el byte que toca de la musica
	or a			;ae86
	jp nz,apunta_la_repeticion		;ae87
	dec a			;ae8a
apunta_la_repeticion:		; Por donde va y cuantas quedan, en su pila
	ld l,(ix+002h)		;ae8b   ; la voz: la pila de repeticiones
	ld h,(ix+003h)		;ae8e   ; la voz: la pila de repeticiones
	inc iy		;ae91
	push iy		;ae93
	pop de			;ae95
	inc hl			;ae96
	ld (hl),e			;ae97   ; el sitio
	inc hl			;ae98
	ld (hl),d			;ae99
	inc hl			;ae9a
	ld (hl),a			;ae9b   ; las veces
	ld (ix+002h),l		;ae9c   ; la voz: la pila de repeticiones
	ld (ix+003h),h		;ae9f   ; la voz: la pila de repeticiones
	pop de			;aea2
	jp apunta_por_donde_va		;aea3
acaba_repeticion:
	ld l,(ix+002h)		;aea6   ; la voz: la pila de repeticiones
	ld h,(ix+003h)		;aea9   ; la voz: la pila de repeticiones
	ld a,(hl)			;aeac   ; cuantas quedan
	or a			;aead
	jp z,ya_no_repite		;aeae
	cp 0ffh		;aeb1   ; sin fin
	jp z,una_vez_mas		;aeb3
	dec a			;aeb6
una_vez_mas:
	ld (hl),a			;aeb7
	dec hl			;aeb8
	ld a,(hl)			;aeb9   ; vuelve al principio de la repeticion
	dec hl			;aeba
	ld l,(hl)			;aebb
	ld h,a			;aebc
	push hl			;aebd
	pop iy		;aebe
	jp apunta_por_donde_va		;aec0
ya_no_repite:
	dec hl			;aec3   ; tres bytes menos en la pila
	dec hl			;aec4
	dec hl			;aec5
	ld (ix+002h),l		;aec6   ; la voz: la pila de repeticiones
	ld (ix+003h),h		;aec9   ; la voz: la pila de repeticiones
	jp pasa_de_orden		;aecc   ; la orden siguiente
tono_de_la_nota:		; A, de 0 a 95; HL, el tono
	push bc			;aecf
	ld bc,0000ch		;aed0
quita_octavas:
	cp c			;aed3   ; doce notas
	jp c,mira_la_tabla		;aed4
	sub c			;aed7
	inc b			;aed8   ; otra octava
	jr quita_octavas		;aed9
mira_la_tabla:
	ld hl,0af20h		;aedb   ; los tonos
	sla a		;aede   ; dos bytes cada uno
	add a,l			;aee0
	ld l,a			;aee1
	ld a,000h		;aee2
	adc a,h			;aee4
	ld h,a			;aee5
	ld a,(hl)			;aee6   ; los dos bytes del tono
	inc hl			;aee7
	ld h,(hl)			;aee8
	ld l,a			;aee9
	ld a,b			;aeea
	ld c,000h		;aeeb
por_cada_octava:		; La mitad
	or a			;aeed
	jr z,redondea		;aeee
	rr h		;aef0   ; entre dos
	rr l		;aef2
	rr c		;aef4
	dec a			;aef6
	jr por_cada_octava		;aef7
redondea:
	bit 7,c		;aef9   ; lo que se perdio al partir
	jr z,redondea_p1		;aefb
	inc hl			;aefd
redondea_p1:
	pop bc			;aefe
	ret			;aeff

; ----------------------------------------------------------------------
; DATOS dos_trozos_sin_usar: Abren el ruido de una voz. No los llama nadie
;   0xaf00..0xaf20  (32 bytes)
DATA_dos_trozos_sin_usar:
	defb 008h,03eh,007h,0cdh,050h,0afh,0b2h,05fh,03eh,007h,0cdh,038h,0afh,008h,008h,07ah	; af00  .>..P.._>..8...z
	defb 02fh,05fh,03eh,007h,0cdh,050h,0afh,0a3h,05fh,03eh,007h,0cdh,038h,0afh,008h,0c9h	; af10  /_>..P.._>..8...

; ----------------------------------------------------------------------
; DATOS tonos: Doce notas; las octavas, dividiendo por dos
;   0xaf20..0xaf38  (24 bytes)
DATA_tonos:
	defb 05dh,00dh,09ch,00ch,0e7h,00bh,03ch,00bh,09bh,00ah,002h,00ah,073h,009h,0ebh,008h	; af20  ].....<.....s...
	defb 06bh,008h,0f2h,007h,080h,007h,014h,007h	; af30  k.......

; ======================================================================
; CODIGO 0xaf38..0xaf5d  (37 bytes)
; ======================================================================


escribe_en_el_PSG:		; A, el registro; E, el valor. Guarda una copia
	push af			;af38
	push hl			;af39
	push de			;af3a
	push bc			;af3b
	call 00093h		;af3c   ; BIOS WRTPSG - Writes data to PSG-register
	pop bc			;af3f
	pop de			;af40
	pop hl			;af41
	pop af			;af42
	push hl			;af43
	push bc			;af44
	ld c,a			;af45
	ld b,000h		;af46
	ld hl,0e430h		;af48   ; copia de los registros del sonido
	add hl,bc			;af4b
	ld (hl),e			;af4c   ; copia de los registros del sonido
	pop bc			;af4d
	pop hl			;af4e
	ret			;af4f
lee_la_copia_del_PSG:
	push hl			;af50
	push bc			;af51
	ld c,a			;af52
	ld b,000h		;af53
	ld hl,0e430h		;af55   ; copia de los registros del sonido
	add hl,bc			;af58
	ld a,(hl)			;af59   ; copia de los registros del sonido
	pop bc			;af5a
	pop hl			;af5b
	ret			;af5c

; ----------------------------------------------------------------------
; DATOS musica_de_la_portada: Tres voces
;   0xaf5d..0xafe9  (140 bytes)
DATA_musica_de_la_portada:
	defb 08bh,000h,08ah,001h,071h,084h,0c4h,009h,082h,01ch,034h,082h,007h,037h,035h,082h	; af5d  ....q.....4..75.
	defb 01ch,032h,082h,007h,034h,032h,082h,02ah,030h,02bh,082h,01ch,034h,082h,007h,037h	; af6d  .2..42.*0+..4..7
	defb 035h,082h,01ch,032h,082h,007h,032h,034h,082h,046h,030h,082h,00eh,080h,08ch,08fh	; af7d  5..2..24.F0.....
	defb 08bh,000h,08ah,001h,071h,084h,0c4h,009h,082h,01ch,030h,082h,007h,034h,032h,082h	; af8d  ....q.....0..42.
	defb 01ch,02fh,082h,007h,030h,02fh,082h,02ah,02bh,028h,082h,01ch,030h,082h,007h,034h	; af9d  ./..0/.*+(..0..4
	defb 032h,082h,01ch,02fh,082h,007h,02fh,030h,082h,00eh,030h,02bh,028h,082h,01ch,024h	; afad  2../../0..0+(..$
	defb 082h,00eh,080h,08ch,08fh,08bh,000h,08ah,001h,071h,084h,0c4h,009h,082h,00eh,018h	; afbd  .........q......
	defb 01ch,01fh,017h,01ah,01fh,018h,01ch,01fh,018h,01ch,01fh,018h,01ch,01fh,017h,01ah	; afcd  ................
	defb 01fh,018h,01ch,01fh,082h,01ch,024h,082h,00eh,080h,08ch,08fh	; afdd  ......$.....

; ----------------------------------------------------------------------
; DATOS ruido_del_golpe
;   0xafe9..0xaff3  (10 bytes)
DATA_ruido_del_golpe:
	defb 071h,084h,0c4h,009h,08ah,001h,082h,010h,04ch,08fh	; afe9  q.......L.

; ----------------------------------------------------------------------
; DATOS ruido_de_la_bola_en_el_aire
;   0xaff3..0xb041  (78 bytes)
DATA_ruido_de_la_bola_en_el_aire:
	defb 08ah,001h,06ah,082h,002h,053h,052h,051h,050h,04fh,04eh,04dh,04ch,04bh,04ah,049h	; aff3  ..j..SRQPONMLKJI
	defb 048h,047h,046h,045h,044h,043h,042h,041h,040h,03fh,03eh,03dh,03ch,03bh,03ah,039h	; b003  HGFEDCBA@?>=<;:9
	defb 038h,037h,036h,035h,034h,033h,032h,031h,030h,02fh,02eh,02dh,02ch,02bh,02ah,029h	; b013  876543210/.-,+*)
	defb 028h,027h,026h,025h,024h,023h,022h,021h,020h,01fh,01eh,01dh,01ch,01bh,01ah,019h	; b023  ('&%$#"! .......
	defb 018h,017h,016h,015h,014h,013h,012h,011h,010h,00fh,00eh,00dh,00ch,08fh	; b033  ..............

; ----------------------------------------------------------------------
; DATOS ruido_de_elegir
;   0xb041..0xb04b  (10 bytes)
DATA_ruido_de_elegir:
	defb 07ch,084h,004h,000h,08ah,001h,082h,010h,052h,08fh	; b041  |.......R.

; ----------------------------------------------------------------------
; DATOS ruido_de_las_rocas
;   0xb04b..0xb055  (10 bytes)
DATA_ruido_de_las_rocas:
	defb 07ch,084h,020h,003h,08ah,001h,082h,010h,018h,08fh	; b04b  |. .......

; ----------------------------------------------------------------------
; DATOS ruido_del_agua
;   0xb055..0xb061  (12 bytes)
DATA_ruido_del_agua:
	defb 071h,084h,0dch,005h,08ah,001h,082h,004h,037h,02fh,01dh,08fh	; b055  q.......7/..

; ----------------------------------------------------------------------
; DATOS ruido_de_la_arena
;   0xb061..0xb06b  (10 bytes)
DATA_ruido_de_la_arena:
	defb 071h,084h,098h,03ah,08ah,001h,082h,028h,000h,08fh	; b061  q..:...(..

; ----------------------------------------------------------------------
; DATOS ruido_de_los_arboles
;   0xb06b..0xb075  (10 bytes)
DATA_ruido_de_los_arboles:
	defb 078h,084h,06eh,000h,08ah,001h,082h,010h,00ch,08fh	; b06b  x.n.......

; ----------------------------------------------------------------------
; DATOS musica_de_otro_hoyo: Tres voces
;   0xb075..0xb0c6  (81 bytes)
DATA_musica_de_otro_hoyo:
	defb 071h,084h,0d0h,007h,08ah,001h,082h,008h,080h,040h,03eh,039h,039h,082h,018h,03bh	; b075  q........@>99..;
	defb 082h,004h,03ch,080h,082h,018h,037h,082h,008h,030h,08fh,071h,084h,0d0h,007h,08ah	; b085  ..<...7..0.q....
	defb 001h,082h,008h,080h,03ch,03bh,035h,035h,082h,018h,037h,082h,004h,034h,080h,082h	; b095  ....<;55..7..4..
	defb 018h,037h,082h,008h,030h,08fh,071h,084h,0d0h,007h,08ah,001h,082h,008h,024h,080h	; b0a5  .7..0.q.......$.
	defb 029h,080h,023h,080h,029h,080h,082h,004h,028h,080h,082h,018h,02bh,082h,008h,028h	; b0b5  ).#.)...(...+..(
	defb 08fh	; b0c5

; ----------------------------------------------------------------------
; DATOS musica_de_hoyo_bajo_par: Voces A y B
;   0xb0c6..0xb0fb  (53 bytes)
DATA_musica_de_hoyo_bajo_par:
	defb 08ah,001h,06ch,082h,010h,02dh,028h,031h,02dh,034h,031h,039h,034h,031h,02dh,031h	; b0c6  ..l..-(1-41941-1
	defb 034h,039h,039h,08fh,08ah,001h,06ah,082h,008h,019h,01ah,01ch,01eh,020h,021h,019h	; b0d6  499...j...... !.
	defb 01ah,01ch,01eh,020h,021h,019h,01ah,01ch,01eh,020h,021h,019h,01ah,01ch,01eh,020h	; b0e6  ... !.... !.... 
	defb 021h,082h,020h,021h,08fh	; b0f6

; ----------------------------------------------------------------------
; DATOS ruido_de_entrar
;   0xb0fb..0xb109  (14 bytes)
DATA_ruido_de_entrar:
	defb 08ah,001h,071h,084h,0e8h,003h,082h,008h,03ch,03ch,082h,050h,080h,08fh	; b0fb  ..q.....<<.P..

; ----------------------------------------------------------------------
; DATOS musica_de_hoyo_bajo_par_C
;   0xb109..0xb11e  (21 bytes)
DATA_musica_de_hoyo_bajo_par_C:
	defb 08ah,001h,06ah,082h,010h,01ch,019h,021h,01ch,019h,01ch,019h,021h,01ch,021h,019h	; b109  ..j....!....!.!.
	defb 01ch,082h,020h,021h,08fh	; b119

; ----------------------------------------------------------------------
; DATOS ruido_del_palo
;   0xb11e..0xb132  (20 bytes)
DATA_ruido_del_palo:
	defb 08ah,001h,06ch,082h,002h,080h,080h,080h,080h,080h,080h,080h,02fh,02dh,02bh,029h	; b11e  ..l........./-+)
	defb 028h,026h,024h,08fh	; b12e

; ----------------------------------------------------------------------
; DATOS ruido_de_rodar
;   0xb132..0xb143  (17 bytes)
DATA_ruido_de_rodar:
	defb 08ah,001h,071h,084h,0e8h,003h,082h,008h,018h,082h,010h,080h,082h,008h,018h,018h	; b132  ..q.............
	defb 08fh	; b142

; ----------------------------------------------------------------------
; DATOS musica_de_par: Tres voces
;   0xb143..0xb170  (45 bytes)
DATA_musica_de_par:
	defb 08ah,001h,06ah,082h,008h,028h,027h,028h,02bh,02ah,02bh,082h,010h,030h,08fh,08ah	; b143  ..j..('(+*+..0..
	defb 001h,06ah,082h,008h,024h,023h,024h,028h,027h,028h,082h,010h,024h,08fh,08ah,001h	; b153  .j..$#$('(..$...
	defb 06ah,082h,008h,01fh,01eh,01fh,024h,023h,024h,082h,010h,028h,08fh	; b163  j.....$#$..(.

; ----------------------------------------------------------------------
; DATOS musica_de_sobre_par: Tres voces
;   0xb170..0xb185  (21 bytes)
DATA_musica_de_sobre_par:
	defb 08ah,001h,06ah,082h,020h,01fh,08fh,08ah,001h,06ah,082h,020h,019h,08fh,08ah,001h	; b170  ..j. ....j. ....
	defb 06ah,082h,020h,016h,08fh	; b180

; ======================================================================
; CODIGO 0xb185..0xb19a  (21 bytes)
; ======================================================================


prepara_el_video:
	ld c,080h		;b185
	ld hl,0b19ah		;b187
otro_registro:
	ld a,(hl)			;b18a
	ld b,a			;b18b
	push bc			;b18c
	call 00047h		;b18d   ; BIOS WRTVDP - Writes data in the VDP-register
	pop bc			;b190
	inc c			;b191
	inc hl			;b192
	ld a,088h		;b193   ; los ocho
	cp c			;b195
	jr z,$+12		;b196
	jr otro_registro		;b198

; ----------------------------------------------------------------------
; DATOS registros_del_video: Los ocho, para SCREEN 2
;   0xb19a..0xb1a2  (8 bytes)
DATA_registros_del_video:
	defb 002h,0e2h,00eh,0ffh,003h,076h,003h,000h	; b19a  .....v..

; ======================================================================
; CODIGO 0xb1a2..0xb290  (238 bytes)
; ======================================================================


carga_los_dibujos:
	call borra_la_pantalla		;b1a2
	ld hl,08b05h		;b1a5   ; dibujos de los caracteres
	ld de,00000h		;b1a8
	ld bc,00800h		;b1ab   ; un tercio de la pantalla
	call 0005ch		;b1ae   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,08b05h		;b1b1   ; dibujos de los caracteres
	ld de,00800h		;b1b4
	ld bc,00800h		;b1b7   ; un tercio de la pantalla
	call 0005ch		;b1ba   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,08b05h		;b1bd   ; dibujos de los caracteres
	ld de,01000h		;b1c0
	ld bc,00800h		;b1c3   ; un tercio de la pantalla
	call 0005ch		;b1c6   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld de,02000h		;b1c9
	call carga_los_colores		;b1cc
	ld de,02800h		;b1cf
	call carga_los_colores		;b1d2
	ld de,03000h		;b1d5
	call carga_los_colores		;b1d8
	ld hl,03b00h		;b1db   ; el dibujo del sprite 24
	ld bc,00500h		;b1de
	xor a			;b1e1
	call 00056h		;b1e2   ; BIOS FILVRM - Fills VRAM with value
	call haz_las_otras_flechas		;b1e5   ; De un cuarto de vuelta, las otras tres
	ld hl,0a057h		;b1e8
	ld de,01800h		;b1eb
	ld bc,000a0h		;b1ee
	call 0005ch		;b1f1   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0c500h		;b1f4
	ld de,018a0h		;b1f7
	ld bc,00400h		;b1fa
	call 0005ch		;b1fd   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0a115h		;b200
	ld de,01ca0h		;b203
	ld bc,000a0h		;b206
	call 0005ch		;b209   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld b,00ah		;b20c
	ld hl,03b03h		;b20e   ; el dibujo del sprite 24
	ld de,09ee8h		;b211   ; colores de los sprites
otro_color:
	call pon_uno_de_cada_cuatro		;b214   ; los sprites van de cuatro en cuatro bytes
	inc de			;b217
	djnz otro_color		;b218
	call quita_los_sprites		;b21a   ; ni hombre ni bichos
	call prepara_el_sonido		;b21d
	ld hl,0d000h		;b220   ; el record: golpes de los 18 hoyos
	ld de,0d001h		;b223   ; el record: golpes de los 18 hoyos
	ld bc,00cffh		;b226
	xor a			;b229
	ld (hl),a			;b22a   ; el record: golpes de los 18 hoyos
	ldir		;b22b   ; 3327 bytes
	ld hl,00048h		;b22d
	ld (0d000h),hl		;b230   ; el record: golpes de los 18 hoyos
	ret			;b233
carga_los_colores:
	push de			;b234
	ld hl,0919dh		;b235   ; colores de los primeros caracteres
	ld bc,000d0h		;b238
	call 0005ch		;b23b   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop bc			;b23e
	push bc			;b23f
	ld hl,000d0h		;b240
	add hl,bc			;b243
	ld b,0d8h		;b244
dos_colores:
	ld a,0b2h		;b246
	call 0004dh		;b248   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;b24b
	ld a,0a2h		;b24c
	call 0004dh		;b24e   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;b251
	djnz dos_colores		;b252
	ld de,0926dh		;b254   ; colores del campo
	ex de,hl			;b257
	ld bc,00280h		;b258
	call 0005ch		;b25b   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;b25e
	ld bc,00500h		;b25f
	add hl,bc			;b262
	ld bc,001f4h		;b263
	ld a,0f0h		;b266
	call 00056h		;b268   ; BIOS FILVRM - Fills VRAM with value
	ret			;b26b
pon_uno_de_cada_cuatro:
	push bc			;b26c
	ld a,(de)			;b26d
	call 0004dh		;b26e   ; BIOS WRTVRM - Writes data in VRAM
	ld bc,00004h		;b271
	add hl,bc			;b274
	pop bc			;b275
	ret			;b276
borra_la_pantalla:
	xor a			;b277
	ld hl,03800h		;b278   ; el dibujo del sprite 0
	ld bc,00300h		;b27b
	call 00056h		;b27e   ; BIOS FILVRM - Fills VRAM with value
	ret			;b281
quita_los_sprites:
	ld hl,03b00h		;b282   ; el dibujo del sprite 24
	ld de,0b290h		;b285
	ld b,020h		;b288
otro_sprite:
	call pon_uno_de_cada_cuatro		;b28a   ; los sprites van de cuatro en cuatro bytes
	djnz otro_sprite		;b28d
	ret			;b28f

; ----------------------------------------------------------------------
; DATOS fuera: D1h: un sprite que no se ve
;   0xb290..0xb291  (1 bytes)
DATA_fuera:
	defb 0d1h	; b290

; ======================================================================
; CODIGO 0xb291..0xb3ce  (317 bytes)
; ======================================================================


prepara_el_hoyo:
	ld hl,0d012h		;b291   ; el hoyo, de 1 a 18
	inc (hl)			;b294   ; el siguiente
	xor a			;b295   ; a cero
	ld (0d004h),a		;b296   ; los golpes del primero en este hoyo
	ld (0d00bh),a		;b299   ; los golpes del segundo en este hoyo
	ld (0d04eh),a		;b29c   ; 1, la bola ha entrado
	ld (0d006h),a		;b29f   ; 1, el primero ha acabado el hoyo
	ld (0d00dh),a		;b2a2   ; 1, el segundo ha acabado el hoyo
	ld (0d013h),a		;b2a5   ; a quien le toca
	inc a			;b2a8
	ld (0d005h),a		;b2a9   ; a que distancia ve el campo el primero: 1 entero, 2 mas cerca, 3 el green
	ld (0d00ch),a		;b2ac   ; a que distancia ve el campo el segundo
	ld a,(0d012h)		;b2af   ; el hoyo, de 1 a 18
	dec a			;b2b2
	sla a		;b2b3
	ld c,a			;b2b5
	ld b,000h		;b2b6
	push bc			;b2b8
	ld hl,09d05h		;b2b9   ; donde se sale
	ld a,(0d003h)		;b2bc   ; 1, el recorrido es el de la cinta
	cp 001h		;b2bf   ; ¿el de la cinta?
	jr nz,de_donde_se_sale		;b2c1
	ld hl,0ccd0h		;b2c3
de_donde_se_sale:
	add hl,bc			;b2c6
	push hl			;b2c7
	ld a,(hl)			;b2c8
	ld h,a			;b2c9
	ld e,020h		;b2ca   ; 32 unidades por punto
	call multiplica		;b2cc   ; H por E
	ld (0d007h),hl		;b2cf   ; donde esta la bola del primero, a lo ancho
	ld (0d00eh),hl		;b2d2   ; donde esta la bola del segundo, a lo ancho
	pop hl			;b2d5
	inc hl			;b2d6
	ld a,(hl)			;b2d7
	ld h,a			;b2d8
	ld e,020h		;b2d9   ; 32 unidades por punto
	call multiplica		;b2db   ; H por E
	ld (0d009h),hl		;b2de   ; donde esta la bola del primero, a lo alto
	ld (0d010h),hl		;b2e1   ; donde esta la bola del segundo, a lo alto
	call borra_el_campo		;b2e4
	ld b,004h		;b2e7
	ld hl,03a80h		;b2e9   ; el dibujo del sprite 20
	ld de,0b3f0h		;b2ec
otro_recuadro:
	push bc			;b2ef
	ld bc,00006h		;b2f0
	call pon_un_trozo		;b2f3
	inc de			;b2f6
	ld bc,00004h		;b2f7
	call pon_un_trozo		;b2fa
	inc de			;b2fd
	ld bc,00004h		;b2fe
	call pon_un_trozo		;b301
	inc de			;b304
	ld bc,00006h		;b305
	call pon_un_trozo		;b308
	inc de			;b30b
	ld bc,0000ch		;b30c
	call pon_un_trozo		;b30f
	inc de			;b312
	pop bc			;b313
	djnz otro_recuadro		;b314
	ld hl,0b3ceh		;b316
	ld de,03a95h		;b319
	ld bc,00008h		;b31c
	call 0005ch		;b31f   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0b3d6h		;b322
	ld de,03ab5h		;b325
	ld bc,0000bh		;b328
	call 0005ch		;b32b   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld a,(0d002h)		;b32e   ; cuantos juegan
	cp 001h		;b331   ; ¿juega uno solo?
	jr z,numero_y_par		;b333
	ld hl,0b3e1h		;b335
	ld de,03ad5h		;b338
	ld bc,0000bh		;b33b
	call 0005ch		;b33e   ; BIOS LDIRVM - Block transfers to VRAM from memory
numero_y_par:
	ld hl,0b3ech		;b341
	ld de,03a86h		;b344
	ld bc,00004h		;b347
	call 0005ch		;b34a   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld a,(0d012h)		;b34d   ; el hoyo, de 1 a 18
	ld l,a			;b350
	ld h,000h		;b351
	push hl			;b353
	ld (0d021h),hl		;b354   ; el numero que se pinta
	ld hl,03a96h		;b357   ; el dibujo del sprite 20
	ld (0d023h),hl		;b35a   ; donde se pinta
	ld a,002h		;b35d   ; empieza en 2
	ld (0d020h),a		;b35f   ; con cuantas cifras
	call pinta_un_numero		;b362   ; con las cifras de D020
	pop hl			;b365
	dec hl			;b366
	ld bc,09d29h		;b367   ; el par
	add hl,bc			;b36a
	ld a,(hl)			;b36b
	ld b,0a0h		;b36c
	add a,b			;b36e
	ld hl,03a9eh		;b36f   ; el dibujo del sprite 20
	call 0004dh		;b372   ; BIOS WRTVRM - Writes data in VRAM
	call monta_el_hoyo		;b375   ; De piezas de 4 por 4; las del cartucho o las de la cinta
	pop bc			;b378
	ld hl,09c9dh		;b379   ; donde esta la bandera
	add hl,bc			;b37c
	ld a,(hl)			;b37d
	ld (0d019h),a		;b37e   ; la columna de la bandera, en puntos
	push af			;b381
	inc hl			;b382
	ld a,(hl)			;b383
	ld (0d01ah),a		;b384   ; la linea de la bandera, en puntos
	ld e,a			;b387
	pop af			;b388
	ld hl,0c000h		;b389   ; el mapa del hoyo, caracter a caracter
	call casilla_de_un_sitio		;b38c   ; HL mas A y E
	ld (hl),002h		;b38f
	ld hl,0b075h		;b391
	ld de,0b090h		;b394
	ld bc,0b0abh		;b397
	call toca_tres_voces		;b39a   ; la musica
	ret			;b39d
pon_un_trozo:
	push bc			;b39e
	ld a,(de)			;b39f
	call 00056h		;b3a0   ; BIOS FILVRM - Fills VRAM with value
	pop bc			;b3a3
	add hl,bc			;b3a4
	ret			;b3a5
borra_el_campo:
	xor a			;b3a6
	ld hl,03800h		;b3a7   ; el dibujo del sprite 0
	ld bc,00280h		;b3aa
	call 00056h		;b3ad   ; BIOS FILVRM - Fills VRAM with value
	ret			;b3b0
casilla_de_un_sitio:		; HL mas A y E
	push hl			;b3b1
	srl a		;b3b2   ; entre 8
	srl a		;b3b4
	srl a		;b3b6
	ld c,a			;b3b8
	ld b,000h		;b3b9
	push bc			;b3bb
	ld a,e			;b3bc
	srl a		;b3bd   ; entre 8
	srl a		;b3bf
	srl a		;b3c1
	ld h,a			;b3c3
	ld e,020h		;b3c4   ; 32 unidades por punto
	call multiplica		;b3c6   ; H por E
	pop bc			;b3c9
	add hl,bc			;b3ca
	pop bc			;b3cb
	add hl,bc			;b3cc
	ret			;b3cd

; ----------------------------------------------------------------------
; DATOS letreros_del_marcador: "PAR", "P1", "P2" y "CLUB"
;   0xb3ce..0xb3f0  (34 bytes)
DATA_letreros_del_marcador:
	defb 063h,000h,000h,000h,000h,0b9h,0aah,0bbh,0b9h,0a1h,000h,000h,000h,0cfh,000h,000h	; b3ce  c...............
	defb 000h,000h,0b6h,0b9h,0a2h,000h,000h,000h,0cfh,000h,000h,000h,000h,0b6h,0ach,0b5h	; b3de  ................
	defb 0beh,0abh	; b3ee

; ----------------------------------------------------------------------
; DATOS recuadros_del_marcador
;   0xb3f0..0xb404  (20 bytes)
DATA_recuadros_del_marcador:
	defb 000h,000h,05ch,000h,000h,019h,09bh,050h,000h,000h,019h,09bh,050h,000h,000h,019h	; b3f0  ..\....P....P...
	defb 09bh,050h,0d1h,000h	; b400

; ======================================================================
; CODIGO 0xb404..0xb462  (94 bytes)
; ======================================================================


portada:
	call quita_los_sprites		;b404   ; ni hombre ni bichos
	call borra_la_pantalla		;b407
	ld a,001h		;b40a   ; empieza en 1
	ld (0d012h),a		;b40c   ; el hoyo, de 1 a 18
	call monta_el_hoyo		;b40f   ; el primer hoyo, de fondo
	ld bc,00280h		;b412
	ld de,03800h		;b415
	ld hl,0c000h		;b418   ; el mapa del hoyo, caracter a caracter
	call 0005ch		;b41b   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0af5dh		;b41e
	ld de,0af8dh		;b421
	ld bc,0afc2h		;b424
	call toca_tres_voces		;b427   ; la musica
	ld de,0b462h		;b42a
otra_bola:		; Las letras de GOLF, bola a bola
	ld a,(de)			;b42d
	cp 0ffh		;b42e
	jr z,letreros		;b430
	ld c,a			;b432
	inc de			;b433
	ld a,(de)			;b434
	ld b,a			;b435
	inc de			;b436
	call sitio_en_la_pantalla		;b437   ; de columna y renglon a direccion
	ld a,09ch		;b43a
	call 0004dh		;b43c   ; BIOS WRTVRM - Writes data in VRAM
	push de			;b43f
	call espera_de_una		;b440   ; un momento
	pop de			;b443
	jr otra_bola		;b444   ; Las letras de GOLF, bola a bola
letreros:
	ld de,0b4dfh		;b446
	ld hl,0388bh		;b449   ; el dibujo del sprite 4
	call letrero		;b44c   ; HL, a donde; DE, que dice, hasta FFh
	ld de,0b4c7h		;b44f
	ld hl,03a25h		;b452   ; el dibujo del sprite 17
	call letrero		;b455   ; HL, a donde; DE, que dice, hasta FFh
	ld hl,0160ah		;b458   ; en los dibujos de los caracteres, tercio 3
	ld (0d077h),hl		;b45b   ; la distancia a lo ancho, o donde va un letrero
	call espera_un_boton		;b45e   ; "PUSH BUTTON", parpadeando. Apunta quien ha apretado
	ret			;b461

; ----------------------------------------------------------------------
; DATOS rotulo_GOLF: Columna y linea de cada bola
;   0xb462..0xb4c7  (101 bytes)
DATA_rotulo_GOLF:
	defb 008h,007h,007h,006h,006h,006h,005h,007h,005h,008h,005h,009h,005h,00ah,005h,00bh	; b462  ................
	defb 006h,00ch,007h,00ch,008h,00bh,008h,00ah,008h,009h,007h,009h,00dh,006h,00ch,006h	; b472  ................
	defb 00bh,007h,00bh,008h,00bh,009h,00bh,00ah,00bh,00bh,00ch,00ch,00dh,00ch,00eh,00bh	; b482  ................
	defb 00eh,00ah,00eh,009h,00eh,008h,00eh,007h,011h,006h,011h,007h,011h,008h,011h,009h	; b492  ................
	defb 011h,00ah,011h,00bh,011h,00ch,012h,00ch,013h,00ch,014h,00ch,017h,006h,018h,006h	; b4a2  ................
	defb 019h,006h,01ah,006h,017h,007h,017h,008h,017h,009h,017h,00ah,017h,00bh,017h,00ch	; b4b2  ................
	defb 018h,009h,019h,009h,0ffh	; b4c2

; ----------------------------------------------------------------------
; DATOS letreros_de_la_portada: "COPYRIGHT 1984 BY ASCII" y "QUEEN'S"
;   0xb4c7..0xb4e9  (34 bytes)
DATA_letreros_de_la_portada:
	defb 0ach,0b8h,0b9h,0c2h,0bbh,0b2h,0b0h,0b1h,0bdh,000h,0a1h,0a9h,0a8h,0a4h,000h,0abh	; b4c7  ................
	defb 0c2h,000h,0aah,0bch,0ach,0b2h,0b2h,0ffh,000h,0bah,0beh,0aeh,0aeh,0b7h,0d2h,0bch	; b4d7  ................
	defb 000h,0ffh	; b4e7

; ======================================================================
; CODIGO 0xb4e9..0xb66b  (386 bytes)
; ======================================================================


menu:
	call borra_los_letreros		;b4e9
	call espera_de_cinco		;b4ec   ; un rato
	xor a			;b4ef
	ld hl,0d004h		;b4f0   ; los golpes del primero en este hoyo
	ld de,0d005h		;b4f3   ; a que distancia ve el campo el primero: 1 entero, 2 mas cerca, 3 el green
	ld bc,000ffh		;b4f6
	ld (hl),a			;b4f9   ; los golpes del primero en este hoyo
	ldir		;b4fa   ; 255 bytes
uno_o_dos:
	ld hl,0b68dh		;b4fc   ; "ONE PLAYER"
	ld de,0b699h		;b4ff   ; "TWO PLAYER"
	call elige_entre_dos		;b502
	cp 000h		;b505   ; ha apretado la L
	jr nz,con_que_juega_cada_uno		;b507
	call calla_todo		;b509   ; silencio
	call lee_un_recorrido		;b50c   ; 756 bytes: 18 hoyos y de donde se sale en cada uno
	jr uno_o_dos		;b50f
con_que_juega_cada_uno:
	ld (0d002h),a		;b511   ; cuantos juegan
	push af			;b514
	call borra_los_letreros		;b515
	call espera_de_cinco		;b518   ; un rato
	ld de,0b041h		;b51b
	call toca_un_ruido		;b51e   ; por la voz B
	ld de,0b6cch		;b521   ; "PLAYER 1"
	ld hl,03aach		;b524   ; el dibujo del sprite 21
	call letrero		;b527   ; HL, a donde; DE, que dice, hasta FFh
	ld hl,0160ah		;b52a   ; en los dibujos de los caracteres, tercio 3
	ld (0d077h),hl		;b52d   ; la distancia a lo ancho, o donde va un letrero
	call espera_un_boton		;b530   ; "PUSH BUTTON", parpadeando. Apunta quien ha apretado
	ld a,(0d0e9h)		;b533   ; con que se juega ahora: 0 teclado, 1 y 2 mandos
	ld (0d0e7h),a		;b536   ; con que juega el primero
	call borra_los_letreros		;b539
	call espera_de_cinco		;b53c   ; un rato
	pop af			;b53f
	cp 002h		;b540
	ret nz			;b542
	ld de,0b041h		;b543
	call toca_un_ruido		;b546   ; por la voz B
	ld de,0b6d5h		;b549   ; "PLAYER 2"
	ld hl,03aach		;b54c   ; el dibujo del sprite 21
	call letrero		;b54f   ; HL, a donde; DE, que dice, hasta FFh
	call espera_un_boton		;b552   ; "PUSH BUTTON", parpadeando. Apunta quien ha apretado
	ld a,(0d0e9h)		;b555   ; con que se juega ahora: 0 teclado, 1 y 2 mandos
	ld (0d0e8h),a		;b558   ; con que juega el segundo
	call espera_de_cinco		;b55b   ; un rato
	ret			;b55e
borra_los_letreros:
	xor a			;b55f
	ld bc,00080h		;b560
	ld hl,03a80h		;b563   ; el dibujo del sprite 20
	call 00056h		;b566   ; BIOS FILVRM - Fills VRAM with value
	ret			;b569
elige_entre_dos:
	push de			;b56a
	push hl			;b56b
	call borra_los_letreros		;b56c
	pop de			;b56f
	ld hl,03aaah		;b570   ; el dibujo del sprite 21
	call letrero		;b573   ; HL, a donde; DE, que dice, hasta FFh
	pop de			;b576
	ld hl,03acah		;b577   ; el dibujo del sprite 22
	call letrero		;b57a   ; HL, a donde; DE, que dice, hasta FFh
	push af			;b57d
	jr el_de_arriba		;b57e
mira_y_espera:
	call mira_las_tres_palancas		;b580
	or a			;b583
	jr z,elegido		;b584
	cp 001h		;b586
	jr z,el_de_arriba		;b588
	cp 005h		;b58a
	jr z,el_de_abajo		;b58c
	ld a,004h		;b58e   ; la cuarta fila del teclado
	call 00141h		;b590   ; BIOS SNSMAT - Returns the value of the specified line from the keyboard matrix
	xor 0fdh		;b593   ; la L
	jr z,la_L		;b595   ; Sin que lo diga en ningun sitio, lee un recorrido de una cinta
	jr mira_y_espera		;b597
el_de_arriba:
	pop af			;b599
	ld a,001h		;b59a
	push af			;b59c
	ld bc,0ca00h		;b59d
	jr pon_la_flecha		;b5a0
el_de_abajo:
	pop af			;b5a2
	ld a,002h		;b5a3
	push af			;b5a5
	ld bc,000cah		;b5a6
	jr pon_la_flecha		;b5a9
elegido:
	pop af			;b5ab
	ret			;b5ac
la_L:		; Sin que lo diga en ningun sitio, lee un recorrido de una cinta
	pop af			;b5ad
	xor a			;b5ae
	ret			;b5af
pon_la_flecha:
	ld a,b			;b5b0
	ld hl,03aa9h		;b5b1   ; el dibujo del sprite 21
	call 0004dh		;b5b4   ; BIOS WRTVRM - Writes data in VRAM
	ld a,c			;b5b7
	ld hl,03ac9h		;b5b8   ; el dibujo del sprite 22
	call 0004dh		;b5bb   ; BIOS WRTVRM - Writes data in VRAM
	jr mira_y_espera		;b5be
lee_un_recorrido:		; 756 bytes: 18 hoyos y de donde se sale en cada uno
	ld a,001h		;b5c0   ; empieza en 1
	ld (0d003h),a		;b5c2   ; 1, el recorrido es el de la cinta
	call borra_los_letreros		;b5c5
	ld de,0b6a5h		;b5c8   ; "TAPE SET"
	ld hl,03aach		;b5cb   ; el dibujo del sprite 21
	call letrero		;b5ce   ; HL, a donde; DE, que dice, hasta FFh
	call espera_de_dos		;b5d1
busca_en_la_cinta:
	ld hl,0160ah		;b5d4   ; en los dibujos de los caracteres, tercio 3
	ld (0d077h),hl		;b5d7   ; la distancia a lo ancho, o donde va un letrero
	call espera_un_boton		;b5da   ; "PUSH BUTTON", parpadeando. Apunta quien ha apretado
	call borra_los_letreros		;b5dd
	ld de,0b6aeh		;b5e0   ; "NOW READING"
	ld hl,03aaah		;b5e3   ; el dibujo del sprite 21
	call letrero		;b5e6   ; HL, a donde; DE, que dice, hasta FFh
	ld a,001h		;b5e9
	call 000f3h		;b5eb   ; BIOS STMOTR - Sets the cassette motor action | en marcha el motor
	call 000e1h		;b5ee   ; BIOS TAPION - Reads the header block after turning the cassette motor on | busca la cabecera
	jr c,error_de_cinta		;b5f1   ; "TAPE READ ERROR", y vuelta a empezar
	ld b,006h		;b5f3
	ld hl,0d0efh		;b5f5   ; el nombre de lo que hay en la cinta
lee_el_nombre:
	push bc			;b5f8
	push hl			;b5f9
	call 000e4h		;b5fa   ; BIOS TAPIN - Reads data from the tape
	pop hl			;b5fd
	pop bc			;b5fe
	jr c,error_de_cinta		;b5ff   ; "TAPE READ ERROR", y vuelta a empezar
	ld (hl),a			;b601
	inc hl			;b602
	djnz lee_el_nombre		;b603
	xor a			;b605
	call 000f3h		;b606   ; BIOS STMOTR - Sets the cassette motor action
	ld (hl),0ffh		;b609
	ld b,004h		;b60b
	ld hl,0b66bh		;b60d   ; "GOLF"
	ld de,0d0efh		;b610   ; el nombre de lo que hay en la cinta
compara_el_nombre:
	ld a,(de)			;b613
	cp (hl)			;b614
	jr nz,error_de_cinta		;b615   ; "TAPE READ ERROR", y vuelta a empezar
	inc de			;b617
	inc hl			;b618
	djnz compara_el_nombre		;b619
	ld hl,03acah		;b61b   ; el dibujo del sprite 22
	ld de,0b66fh		;b61e   ; "FOUND"
	call letrero		;b621   ; HL, a donde; DE, que dice, hasta FFh
	ld hl,03ad0h		;b624   ; el dibujo del sprite 22
	ld de,0d0efh		;b627   ; el nombre de lo que hay en la cinta
	call letrero		;b62a   ; HL, a donde; DE, que dice, hasta FFh
	ld a,001h		;b62d
	call 000f3h		;b62f   ; BIOS STMOTR - Sets the cassette motor action
	call 000e1h		;b632   ; BIOS TAPION - Reads the header block after turning the cassette motor on
	jr c,error_de_cinta		;b635   ; "TAPE READ ERROR", y vuelta a empezar
	ld hl,0ca00h		;b637   ; donde va
	ld bc,002f4h		;b63a
lee_otro_byte:
	push bc			;b63d
	push hl			;b63e
	call 000e4h		;b63f   ; BIOS TAPIN - Reads data from the tape
	pop hl			;b642
	pop bc			;b643
	jr c,error_de_cinta		;b644   ; "TAPE READ ERROR", y vuelta a empezar
	ld (hl),a			;b646
	inc hl			;b647
	dec bc			;b648
	ld a,b			;b649
	or c			;b64a
	jr nz,lee_otro_byte		;b64b
	call 000e7h		;b64d   ; BIOS TAPIOF - Stops reading from the tape
	xor a			;b650
	call 000f3h		;b651   ; BIOS STMOTR - Sets the cassette motor action
	ret			;b654
error_de_cinta:		; "TAPE READ ERROR", y vuelta a empezar
	xor a			;b655
	call 000f3h		;b656   ; BIOS STMOTR - Sets the cassette motor action
	ld de,0b6bbh		;b659
	ld hl,03aa8h		;b65c   ; el dibujo del sprite 21
	call letrero		;b65f   ; HL, a donde; DE, que dice, hasta FFh
	ld de,0b041h		;b662
	call toca_un_ruido		;b665   ; por la voz B
	jp busca_en_la_cinta		;b668

; ----------------------------------------------------------------------
; DATOS letreros_del_menu_y_de_la_cinta: "GOLF", "FOUND", "NORMAL PLAY",
;   "COURSE LOAD", "ONE PLAYER", "TWO PLAYER", "TAPE SET", "NOW READING",
;   "TAPE READ ERROR"...
;   0xb66b..0xb6de  (115 bytes)
DATA_letreros_del_menu_y_de_la_cinta:
	defb 0b0h,0b8h,0b5h,0afh,0afh,0b8h,0beh,0b7h,0adh,0ffh,0b7h,0b8h,0bbh,0b6h,0aah,0b5h	; b66b  ................
	defb 000h,0b9h,0b5h,0aah,0c2h,0ffh,0ach,0b8h,0beh,0bbh,0bch,0aeh,000h,0b5h,0b8h,0aah	; b67b  ................
	defb 0adh,0ffh,000h,0b8h,0b7h,0aeh,000h,0b9h,0b5h,0aah,0c2h,0aeh,0bbh,0ffh,000h,0bdh	; b68b  ................
	defb 0c0h,0b8h,000h,0b9h,0b5h,0aah,0c2h,0aeh,0bbh,0ffh,0bdh,0aah,0b9h,0aeh,000h,0bch	; b69b  ................
	defb 0aeh,0bdh,0ffh,09dh,0b7h,0b8h,0c0h,000h,0bbh,0aeh,0aah,0adh,0b2h,0b7h,0b0h,0ffh	; b6ab  ................
	defb 09dh,0bdh,0aah,0b9h,0aeh,000h,0bbh,0aeh,0aah,0adh,000h,0aeh,0bbh,0bbh,0b8h,0bbh	; b6bb  ................
	defb 0ffh,0b9h,0b5h,0aah,0c2h,0aeh,0bbh,000h,0a1h,0ffh,0b9h,0b5h,0aah,0c2h,0aeh,0bbh	; b6cb  ................
	defb 000h,0a2h,0ffh	; b6db

; ======================================================================
; CODIGO 0xb6de..0xb71b  (61 bytes)
; ======================================================================


sortea_el_viento:		; Y la cuesta del green
	call de_0_a_7		;b6de   ; Con el registro R
	inc a			;b6e1
	ld (0d014h),a		;b6e2   ; hacia donde cae el green, de 1 a 8
	call de_0_a_7		;b6e5   ; Con el registro R
	and 003h		;b6e8   ; la cuesta, hasta cuatro
	inc a			;b6ea
	ld (0d015h),a		;b6eb   ; cuanto cae el green, de 1 a 4
	call de_0_a_7		;b6ee   ; Con el registro R
	inc a			;b6f1
	ld (0d016h),a		;b6f2   ; hacia donde sopla el viento, de 1 a 8
	call de_0_a_7		;b6f5   ; Con el registro R
	ld (0d018h),a		;b6f8   ; cuanto sopla el viento, de 0 a 7
	inc a			;b6fb
	ld (0d017h),a		;b6fc   ; no lo lee nadie
	ret			;b6ff
de_0_a_7:		; Con el registro R
	ld a,r		;b700
	and 007h		;b702   ; de 0 a 7
	ret			;b704
cae_en_la_arena:
	ld de,0b061h		;b705
	call toca_un_ruido		;b708   ; por la voz B
	ld hl,0b71bh		;b70b
	ld (0d028h),hl		;b70e   ; el letrero que se pinta
	call letrero_que_parpadea		;b711   ; tres veces
	ld hl,00104h		;b714   ; casi se para
	call frena		;b717   ; H y L, cuanto queda de cada 256
	ret			;b71a

; ----------------------------------------------------------------------
; DATOS letrero_BUNKER
;   0xb71b..0xb723  (8 bytes)
DATA_letrero_BUNKER:
	defb 000h,0abh,0beh,0b7h,0b4h,0aeh,0bbh,000h	; b71b  ........

; ======================================================================
; CODIGO 0xb723..0xb78b  (104 bytes)
; ======================================================================


hierba_alta:
	ld hl,00203h		;b723
	call frena		;b726   ; H y L, cuanto queda de cada 256
	ret			;b729
choca:
	ld a,d			;b72a
	cp 001h		;b72b   ; ¿1?
	jr nz,contra_las_rocas		;b72d
	ld de,0b06bh		;b72f
	call toca_un_ruido		;b732   ; por la voz B
	ld hl,00102h		;b735
	call frena		;b738   ; H y L, cuanto queda de cada 256
	jr rebota_a_un_lado		;b73b   ; El que salga
contra_las_rocas:
	ld de,0b04bh		;b73d
	call toca_un_ruido		;b740   ; por la voz B
	ld hl,00203h		;b743
	call frena		;b746   ; H y L, cuanto queda de cada 256
rebota_a_un_lado:		; El que salga
	ld hl,0d02dh		;b749   ; el cuadrante hacia donde va la bola
	ld a,(hl)			;b74c   ; el cuadrante hacia donde va la bola
	push af			;b74d
	ld a,r		;b74e
	cp 04fh		;b750
	jr nc,rebota_al_otro		;b752
	pop af			;b754
	dec a			;b755
	cp 000h		;b756
	jr nz,apunta_el_rebote		;b758
	ld a,004h		;b75a
	jr apunta_el_rebote		;b75c
rebota_al_otro:
	pop af			;b75e
	inc a			;b75f
	cp 005h		;b760
	jr nz,apunta_el_rebote		;b762
	ld a,001h		;b764
apunta_el_rebote:
	ld (hl),a			;b766
	ld a,002h		;b767   ; empieza en 2
	ld (0d041h),a		;b769   ; 1, se ha salido del campo; 2, acaba de chocar
	ret			;b76c
fuera_de_limites_2:		; "OB", y un golpe mas
	ld de,0b041h		;b76d
	call toca_un_ruido		;b770   ; por la voz B
	ld hl,0b78bh		;b773
	ld (0d028h),hl		;b776   ; el letrero que se pinta
	call letrero_que_parpadea		;b779   ; tres veces
un_golpe_mas:
	ld a,(0d013h)		;b77c   ; a quien le toca
	ld hl,0d004h		;b77f   ; los golpes del primero en este hoyo
	cp 001h		;b782   ; ¿el primero?
	jr z,sumalo		;b784
	ld hl,0d00bh		;b786   ; los golpes del segundo en este hoyo
sumalo:
	inc (hl)			;b789   ; los golpes del segundo en este hoyo
	ret			;b78a

; ----------------------------------------------------------------------
; DATOS letrero_OB: "OB OB"
;   0xb78b..0xb793  (8 bytes)
DATA_letrero_OB:
	defb 000h,0b8h,0abh,000h,0b8h,0abh,000h,000h	; b78b  ........

; ======================================================================
; CODIGO 0xb793..0xb8f0  (349 bytes)
; ======================================================================


cae_al_agua:		; "POND": un golpe mas, y sale de la orilla
	ld de,0b055h		;b793
	call toca_un_ruido		;b796   ; por la voz B
	ld a,0d0h		;b799   ; empieza en 208
	ld (0d01fh),a		;b79b   ; la linea de la bola en la pantalla
	call altura_y_sombra		;b79e
	ld hl,0b8f0h		;b7a1
	ld (0d028h),hl		;b7a4   ; el letrero que se pinta
	call letrero_que_parpadea		;b7a7   ; tres veces
	call un_golpe_mas		;b7aa   ; de castigo
	ld a,(0d013h)		;b7ad   ; a quien le toca
	cp 001h		;b7b0   ; ¿el primero?
	jr nz,la_del_segundo		;b7b2
	ld hl,(0d007h)		;b7b4   ; donde esta la bola del primero, a lo ancho
	ld de,(0d009h)		;b7b7   ; donde esta la bola del primero, a lo alto
	jr vuelve_por_donde_vino		;b7bb
la_del_segundo:
	ld hl,(0d00eh)		;b7bd   ; donde esta la bola del segundo, a lo ancho
	ld de,(0d010h)		;b7c0   ; donde esta la bola del segundo, a lo alto
vuelve_por_donde_vino:
	ld a,001h		;b7c4   ; empieza en 1
	ld (0d02dh),a		;b7c6   ; el cuadrante hacia donde va la bola
	ld c,020h		;b7c9   ; 32 unidades por punto
	call divide		;b7cb   ; HL entre C
	ld a,l			;b7ce
	ld (0d07bh),a		;b7cf   ; lo que separa la bola del principio, a lo ancho
	ld (0d0e5h),a		;b7d2   ; la velocidad a lo ancho, para comparar
	ex de,hl			;b7d5
	call divide		;b7d6   ; HL entre C
	ld a,l			;b7d9
	ld (0d0e6h),a		;b7da   ; la velocidad a lo alto, para comparar
	ld hl,(0d046h)		;b7dd   ; donde esta la bola, a lo alto
	call divide		;b7e0   ; HL entre C
	sub l			;b7e3
	jp p,y_a_lo_ancho		;b7e4
	neg		;b7e7   ; cambia de signo
	ld hl,0d02dh		;b7e9   ; el cuadrante hacia donde va la bola
	dec (hl)			;b7ec   ; el cuadrante hacia donde va la bola
y_a_lo_ancho:
	ld (0d07ch),a		;b7ed   ; lo que separa la bola del principio, a lo alto
	ld hl,(0d044h)		;b7f0   ; donde esta la bola, a lo ancho
	call divide		;b7f3   ; HL entre C
	ld a,(0d07bh)		;b7f6   ; lo que separa la bola del principio, a lo ancho
	sub l			;b7f9
	jp p,estaba_al_otro_lado		;b7fa
	neg		;b7fd   ; cambia de signo
	push af			;b7ff
	ld b,002h		;b800
	ld a,(0d02dh)		;b802   ; el cuadrante hacia donde va la bola
	add a,b			;b805
	ld (0d02dh),a		;b806   ; el cuadrante hacia donde va la bola
	pop af			;b809
	jr cual_es_mayor		;b80a
estaba_al_otro_lado:
	push af			;b80c
	ld b,001h		;b80d
	ld a,(0d02dh)		;b80f   ; el cuadrante hacia donde va la bola
	or a			;b812   ; ¿ninguno?
	jr z,apunta_el_lado		;b813
	ld b,004h		;b815
apunta_el_lado:
	ld a,b			;b817
	ld (0d02dh),a		;b818   ; el cuadrante hacia donde va la bola
	pop af			;b81b
cual_es_mayor:
	ld (0d07bh),a		;b81c   ; lo que separa la bola del principio, a lo ancho
	ld b,a			;b81f
	xor a			;b820   ; a cero
	ld (0d07dh),a		;b821   ; cuando se para la bola, o cual es mayor
	ld a,(0d07ch)		;b824   ; lo que separa la bola del principio, a lo alto
	cp b			;b827
	jr c,cuantos_pasos		;b828
	ld hl,0d07dh		;b82a   ; cuando se para la bola, o cual es mayor
	inc (hl)			;b82d   ; cuando se para la bola, o cual es mayor
cuantos_pasos:
	call el_mayor		;b82e
	ld b,a			;b831
otro_paso_atras:
	push bc			;b832
	call a_puntos_de_la_pantalla		;b833   ; donde se ve
	call el_mayor		;b836
	ld c,a			;b839
	sub b			;b83a
	call paso_menor		;b83b
	ld e,a			;b83e
	call el_menor		;b83f
	ld h,a			;b842
	call multiplica		;b843   ; H por E
	call divide		;b846   ; HL entre C
	ld a,l			;b849
	call paso_mayor		;b84a
	call pon_los_signos		;b84d
	ld a,(0d01bh)		;b850   ; la columna de la bola, en puntos
	ld bc,(0d048h)		;b853   ; el paso a lo ancho, con signo
	add a,c			;b857
	ld (0d01bh),a		;b858   ; la columna de la bola, en puntos
	cp 0f8h		;b85b
	jr nc,no_encuentra_orilla		;b85d
	cp 008h		;b85f
	jr c,no_encuentra_orilla		;b861
	ld a,(0d01ch)		;b863   ; la linea de la bola, en puntos
	ld bc,(0d04ah)		;b866   ; el paso a lo alto, con signo
	add a,c			;b86a
	ld (0d01ch),a		;b86b   ; la linea de la bola, en puntos
	cp 0a0h		;b86e
	jr nc,no_encuentra_orilla		;b870
	call que_pisa_la_bola		;b872   ; D, la clase: 1 arbol, 2 y 3 rocas, 4 y 5 fuera, 7 agua, 8 arena, 9 hierba alta, 10 calle
	pop bc			;b875
	ld a,007h		;b876
	cp d			;b878
	jr nz,ha_salido_del_agua		;b879
	djnz otro_paso_atras		;b87b
no_encuentra_orilla:
	pop bc			;b87d
	ld a,(0d0e5h)		;b87e   ; la velocidad a lo ancho, para comparar
	ld (0d01bh),a		;b881   ; la columna de la bola, en puntos
	ld a,(0d0e6h)		;b884   ; la velocidad a lo alto, para comparar
	ld (0d01ch),a		;b887   ; la linea de la bola, en puntos
ha_salido_del_agua:
	ld hl,(0d01bh)		;b88a   ; la columna de la bola, en puntos
	call a_sitio_del_campo		;b88d
	ld (0d044h),hl		;b890   ; donde esta la bola, a lo ancho
	ld hl,(0d01ch)		;b893   ; la linea de la bola, en puntos
	call a_sitio_del_campo		;b896
	ld (0d046h),hl		;b899   ; donde esta la bola, a lo alto
	ret			;b89c
a_sitio_del_campo:
	ld c,008h		;b89d
	ld h,000h		;b89f
	call divide		;b8a1   ; HL entre C
	ld e,008h		;b8a4
	ld h,l			;b8a6
	call multiplica		;b8a7   ; H por E
	ld a,004h		;b8aa
	ld e,020h		;b8ac   ; 32 unidades por punto
	add a,l			;b8ae
	ld h,a			;b8af
	call multiplica		;b8b0   ; H por E
	ret			;b8b3
el_menor:
	ld a,(0d07bh)		;b8b4   ; lo que separa la bola del principio, a lo ancho
	ld d,a			;b8b7
	ld a,(0d07dh)		;b8b8   ; cuando se para la bola, o cual es mayor
	or a			;b8bb   ; ¿cual es mayor?
	jr nz,el_de_lo_ancho		;b8bc
	jr el_de_lo_alto		;b8be
el_mayor:
	ld a,(0d07bh)		;b8c0   ; lo que separa la bola del principio, a lo ancho
	ld d,a			;b8c3
	ld a,(0d07dh)		;b8c4   ; cuando se para la bola, o cual es mayor
	or a			;b8c7   ; ¿cual es mayor?
	jr z,el_de_lo_ancho		;b8c8
el_de_lo_alto:
	ld a,(0d07ch)		;b8ca   ; lo que separa la bola del principio, a lo alto
	ret			;b8cd
el_de_lo_ancho:
	ld a,d			;b8ce
	ret			;b8cf
paso_mayor:
	push af			;b8d0
	ld a,(0d07dh)		;b8d1   ; cuando se para la bola, o cual es mayor
	or a			;b8d4   ; ¿cual es mayor?
	jr z,apuntalo_a_lo_alto		;b8d5
	jr apuntalo_a_lo_ancho		;b8d7
paso_menor:
	push af			;b8d9
	ld a,(0d07dh)		;b8da   ; cuando se para la bola, o cual es mayor
	or a			;b8dd   ; ¿cual es mayor?
	jr nz,apuntalo_a_lo_alto		;b8de
apuntalo_a_lo_ancho:
	pop af			;b8e0
	ld h,000h		;b8e1
	ld l,a			;b8e3
	ld (0d03dh),hl		;b8e4   ; lo que avanza a lo ancho
	ret			;b8e7
apuntalo_a_lo_alto:
	pop af			;b8e8
	ld h,000h		;b8e9
	ld l,a			;b8eb
	ld (0d03fh),hl		;b8ec   ; lo que avanza a lo alto
	ret			;b8ef

; ----------------------------------------------------------------------
; DATOS letrero_POND
;   0xb8f0..0xb8f8  (8 bytes)
DATA_letrero_POND:
	defb 000h,0b9h,0b8h,0b7h,0adh,000h,000h,000h	; b8f0  ........

; ======================================================================
; CODIGO 0xb8f8..0xbb07  (527 bytes)
; ======================================================================


a_puntos_de_la_pantalla:
	ld hl,(0d044h)		;b8f8   ; donde esta la bola, a lo ancho
	call entre_32		;b8fb   ; de campo a puntos
	ld (0d01bh),a		;b8fe   ; la columna de la bola, en puntos
	ld hl,(0d046h)		;b901   ; donde esta la bola, a lo alto
	call entre_32		;b904   ; de campo a puntos
	ld (0d01ch),a		;b907   ; la linea de la bola, en puntos
	ret			;b90a
entre_32:
	ld c,020h		;b90b   ; 32 unidades por punto
	call divide		;b90d   ; HL entre C
	ld a,l			;b910
	ret			;b911
tarjeta:
	call borra_la_pantalla		;b912
	call quita_los_sprites		;b915   ; ni hombre ni bichos
	ld bc,00004h		;b918
	ld de,0bb07h		;b91b
	call letrero_en		;b91e   ; C y B, la columna y el renglon
	ld bc,00202h		;b921
	ld de,0bb12h		;b924
	call letrero_en		;b927   ; C y B, la columna y el renglon
	ld bc,00211h		;b92a
	ld de,0bb12h		;b92d
	call letrero_en		;b930   ; C y B, la columna y el renglon
	ld bc,01605h		;b933
	ld de,0bb20h		;b936
	call letrero_en		;b939   ; C y B, la columna y el renglon
	ld bc,01614h		;b93c
	ld de,0bb20h		;b93f
	call letrero_en		;b942   ; C y B, la columna y el renglon
	ld bc,0170dh		;b945
	ld de,0bb30h		;b948
	call letrero_en		;b94b   ; C y B, la columna y el renglon
	ld a,0ceh		;b94e
	ld bc,0000dh		;b950
	ld hl,03862h		;b953   ; el dibujo del sprite 3
	call 00056h		;b956   ; BIOS FILVRM - Fills VRAM with value
	ld a,0ceh		;b959
	ld bc,0000dh		;b95b
	ld hl,03871h		;b95e   ; el dibujo del sprite 3
	call 00056h		;b961   ; BIOS FILVRM - Fills VRAM with value
	ld a,0ceh		;b964
	ld bc,0000dh		;b966
	ld hl,03aa2h		;b969   ; el dibujo del sprite 21
	call 00056h		;b96c   ; BIOS FILVRM - Fills VRAM with value
	ld a,0ceh		;b96f
	ld bc,0000dh		;b971
	ld hl,03ab1h		;b974   ; el dibujo del sprite 21
	call 00056h		;b977   ; BIOS FILVRM - Fills VRAM with value
	ld a,002h		;b97a   ; empieza en 2
	ld (0d020h),a		;b97c   ; con cuantas cifras
	ld c,002h		;b97f
	ld de,00000h		;b981
	call una_columna_de_la_tarjeta		;b984
	ld c,005h		;b987
	ld de,09d29h		;b989   ; el par
	call una_columna_de_la_tarjeta		;b98c
	ld c,009h		;b98f
	ld de,0d053h		;b991   ; la tarjeta del primero
	call una_columna_de_la_tarjeta		;b994
	ld a,(0d002h)		;b997   ; cuantos juegan
	cp 002h		;b99a   ; ¿juegan dos?
	jr nz,los_totales		;b99c
	ld c,00dh		;b99e
	ld de,0d065h		;b9a0   ; la tarjeta del segundo
	call una_columna_de_la_tarjeta		;b9a3
los_totales:
	call sumas_de_nueve		;b9a6
	ld hl,00011h		;b9a9
	ld (0d077h),hl		;b9ac   ; la distancia a lo ancho, o donde va un letrero
	ld a,003h		;b9af   ; empieza en 3
	ld (0d020h),a		;b9b1   ; con cuantas cifras
	ld a,(0d012h)		;b9b4   ; el hoyo, de 1 a 18
	ld b,a			;b9b7
	ld a,001h		;b9b8
	ld hl,03af7h		;b9ba   ; el dibujo del sprite 23
	ld (0d023h),hl		;b9bd   ; donde se pinta
	call por_encima_o_por_debajo		;b9c0   ; Del par, hasta este hoyo
	ld a,(0d002h)		;b9c3   ; cuantos juegan
	cp 002h		;b9c6   ; ¿juegan dos?
	jp nz,espera_un_boton		;b9c8   ; "PUSH BUTTON", parpadeando. Apunta quien ha apretado
	ld a,(0d012h)		;b9cb   ; el hoyo, de 1 a 18
	ld b,a			;b9ce
	ld a,002h		;b9cf
	ld hl,03afbh		;b9d1   ; el dibujo del sprite 23
	ld (0d023h),hl		;b9d4   ; donde se pinta
	call por_encima_o_por_debajo		;b9d7   ; Del par, hasta este hoyo
	jp espera_un_boton		;b9da   ; "PUSH BUTTON", parpadeando. Apunta quien ha apretado
una_columna_de_la_tarjeta:
	ld b,012h		;b9dd
otro_hoyo_2:
	push bc			;b9df
	ld a,013h		;b9e0   ; 19 menos lo que queda: el hoyo
	sub b			;b9e2
	push af			;b9e3
	ld b,002h		;b9e4
	cp 00ah		;b9e6
	jr c,primera_mitad		;b9e8
	sub 009h		;b9ea
primera_mitad:
	sla a		;b9ec
	add a,b			;b9ee   ; dos renglones por hoyo
	ld b,a			;b9ef
	pop af			;b9f0
	cp 00ah		;b9f1   ; la segunda vuelta
	jr c,su_sitio		;b9f3
	push af			;b9f5
	ld a,00fh		;b9f6   ; quince columnas mas alla
	add a,c			;b9f8
	ld c,a			;b9f9
	pop af			;b9fa
su_sitio:
	call sitio_en_la_pantalla		;b9fb   ; de columna y renglon a direccion
	ld (0d023h),hl		;b9fe   ; donde se pinta
	ld b,a			;ba01
	ld a,d			;ba02
	or e			;ba03
	ld a,b			;ba04
	jr z,hay_numero		;ba05
	ld a,(de)			;ba07
	inc de			;ba08
hay_numero:
	cp 000h		;ba09
	jr z,al_siguiente		;ba0b
	ld h,000h		;ba0d
	ld l,a			;ba0f
	ld (0d021h),hl		;ba10   ; el numero que se pinta
	push de			;ba13
	call pinta_un_numero		;ba14   ; con las cifras de D020
	pop de			;ba17
al_siguiente:
	pop bc			;ba18
	djnz otro_hoyo_2		;ba19
	ret			;ba1b
sumas_de_nueve:
	ld a,003h		;ba1c   ; empieza en 3
	ld (0d020h),a		;ba1e   ; con cuantas cifras
	ld hl,0d053h		;ba21   ; la tarjeta del primero
	ld bc,01608h		;ba24
	call suma_nueve_hoyos		;ba27
	ld hl,0d05ch		;ba2a   ; la tarjeta del primero
	ld bc,01617h		;ba2d
	call suma_nueve_hoyos		;ba30
	ld a,(0d002h)		;ba33   ; cuantos juegan
	cp 002h		;ba36   ; ¿juegan dos?
	ret nz			;ba38
	ld hl,0d065h		;ba39   ; la tarjeta del segundo
	ld bc,0160ch		;ba3c
	call suma_nueve_hoyos		;ba3f
	ld hl,0d06eh		;ba42   ; la tarjeta del segundo
	ld bc,0161bh		;ba45
	call suma_nueve_hoyos		;ba48
	ret			;ba4b
suma_nueve_hoyos:
	push bc			;ba4c
	ld b,009h		;ba4d
	ld de,00000h		;ba4f
otro_sumando:
	ld a,(hl)			;ba52
	add a,e			;ba53
	ld e,a			;ba54
	jr nc,sigue_sumando		;ba55
	inc d			;ba57
sigue_sumando:
	inc hl			;ba58
	djnz otro_sumando		;ba59
	ld hl,003e7h		;ba5b
	call 00020h		;ba5e   ; BIOS DCOMPR - Compares HL with DE
	jr nc,no_mas_de_999		;ba61
	ex de,hl			;ba63
no_mas_de_999:
	ld (0d021h),de		;ba64   ; el numero que se pinta
	pop bc			;ba68
	call sitio_en_la_pantalla		;ba69   ; de columna y renglon a direccion
	ld (0d023h),hl		;ba6c   ; donde se pinta
	call pinta_un_numero		;ba6f   ; con las cifras de D020
	ret			;ba72
por_encima_o_por_debajo:		; Del par, hasta este hoyo
	push bc			;ba73
	ld hl,00000h		;ba74
	ld de,0d053h		;ba77   ; la tarjeta del primero
	cp 001h		;ba7a
	jr z,los_suyos		;ba7c
	ld de,0d065h		;ba7e   ; la tarjeta del segundo
los_suyos:
	call suma_hoyos		;ba81
	pop bc			;ba84
	push hl			;ba85
	ld hl,00000h		;ba86
	ld de,09d29h		;ba89   ; el par
	call suma_hoyos		;ba8c
	pop de			;ba8f
	ex de,hl			;ba90
	or a			;ba91   ; sin acarreo, para restar
	sbc hl,de		;ba92   ; golpes menos par
	jr c,por_debajo		;ba94
	ld (0d021h),hl		;ba96   ; el numero que se pinta
	push hl			;ba99
	ld hl,(0d023h)		;ba9a   ; donde se pinta
	push hl			;ba9d
	call pinta_un_numero		;ba9e   ; con las cifras de D020
	pop hl			;baa1
	pop bc			;baa2
	dec hl			;baa3
	ld a,c			;baa4
	cp 063h		;baa5
	jr nc,un_mas		;baa7
	inc hl			;baa9
	cp 009h		;baaa
	jr nc,un_mas		;baac
	inc hl			;baae
un_mas:
	ld a,0cch		;baaf
	call 0004dh		;bab1   ; BIOS WRTVRM - Writes data in VRAM
	ret			;bab4
por_debajo:
	ex de,hl			;bab5
	ld hl,00000h		;bab6
	or a			;bab9   ; sin acarreo, para restar
	sbc hl,de		;baba
	ld (0d021h),hl		;babc   ; el numero que se pinta
	push hl			;babf
	ld hl,(0d023h)		;bac0   ; donde se pinta
	push hl			;bac3
	call pinta_un_numero		;bac4   ; con las cifras de D020
	pop hl			;bac7
	pop bc			;bac8
	dec hl			;bac9
	ld a,c			;baca
	cp 063h		;bacb
	jr nc,un_menos		;bacd
	inc hl			;bacf
	cp 009h		;bad0
	jr nc,un_menos		;bad2
	inc hl			;bad4
un_menos:
	ld a,0cdh		;bad5
	call 0004dh		;bad7   ; BIOS WRTVRM - Writes data in VRAM
	ret			;bada
suma_hoyos:
	ld a,(de)			;badb
	add a,l			;badc
	ld l,a			;badd
	jr nc,sin_acarreo		;bade
	inc h			;bae0
sin_acarreo:
	inc de			;bae1
	djnz suma_hoyos		;bae2
	ret			;bae4
letrero_en:		; C y B, la columna y el renglon
	call sitio_en_la_pantalla		;bae5   ; de columna y renglon a direccion
letrero:		; HL, a donde; DE, que dice, hasta FFh
	ld b,0ffh		;bae8
otra_letra:
	ld a,(de)			;baea
	cp b			;baeb
	ret z			;baec
	call 0004dh		;baed   ; BIOS WRTVRM - Writes data in VRAM
	inc de			;baf0
	inc hl			;baf1
	jr otra_letra		;baf2
sitio_en_la_pantalla:
	push bc			;baf4
	push de			;baf5
	ld hl,03800h		;baf6   ; el dibujo del sprite 0
	ld de,00020h		;baf9   ; 32 bytes
	or a			;bafc   ; sin acarreo, para restar
	sbc hl,de		;bafd
	inc b			;baff
otro_renglon_2:
	add hl,de			;bb00   ; renglon a renglon
	djnz otro_renglon_2		;bb01
	add hl,bc			;bb03   ; y la columna
	pop de			;bb04
	pop bc			;bb05
	ret			;bb06

; ----------------------------------------------------------------------
; DATOS letreros_de_la_tarjeta: "YOUR SCORE", "PAR", "P1", "P2", "36", "PUSH
;   BUTTON" y "POINT NOW"
;   0xbb07..0xbb3a  (51 bytes)
DATA_letreros_de_la_tarjeta:
	defb 0c2h,0b8h,0beh,0bbh,000h,0bch,0ach,0b8h,0bbh,0aeh,0ffh,063h,000h,0b9h,0aah,0bbh	; bb07  ...........c....
	defb 000h,000h,0b9h,0a1h,000h,000h,0b9h,0a2h,0ffh,0a3h,0a6h,0ffh,0b9h,0beh,0bch,0b1h	; bb17  ................
	defb 000h,000h,0abh,0beh,0bdh,0bdh,0b8h,0b7h,0ffh,0b9h,0b8h,0b2h,0b7h,0bdh,000h,0b7h	; bb27  ................
	defb 0b8h,0c0h,0ffh	; bb37

; ======================================================================
; CODIGO 0xbb3a..0xbc7a  (320 bytes)
; ======================================================================


final_de_la_partida:		; El total y el record
	call borra_la_pantalla		;bb3a
	call quita_los_sprites		;bb3d   ; ni hombre ni bichos
	call espera_de_ocho		;bb40
	ld a,003h		;bb43   ; empieza en 3
	ld (0d020h),a		;bb45   ; con cuantas cifras
	ld ix,0d04fh		;bb48   ; el total del primero
	ld de,0d053h		;bb4c   ; la tarjeta del primero
	call suma_los_18		;bb4f
	ld a,(0d002h)		;bb52   ; cuantos juegan
	cp 001h		;bb55   ; juega uno solo: se salta el record
	jr z,pinta_los_totales		;bb57
	ld ix,0d051h		;bb59   ; el total del segundo
	ld de,0d065h		;bb5d   ; la tarjeta del segundo
	call suma_los_18		;bb60
	ld hl,(0d04fh)		;bb63   ; el total del primero
	ld de,(0d051h)		;bb66   ; el total del segundo
	call 00020h		;bb6a   ; BIOS DCOMPR - Compares HL with DE
	jr c,el_mejor_de_los_dos		;bb6d
	ex de,hl			;bb6f
el_mejor_de_los_dos:
	ld de,(0d000h)		;bb70   ; el record: golpes de los 18 hoyos
	call 00020h		;bb74   ; BIOS DCOMPR - Compares HL with DE
	jr c,apunta_el_record		;bb77   ; Solo si juegan dos
	ex de,hl			;bb79
apunta_el_record:		; Solo si juegan dos
	ld (0d000h),hl		;bb7a   ; el record: golpes de los 18 hoyos
pinta_los_totales:
	ld de,0bc7ah		;bb7d
	ld hl,03848h		;bb80   ; "YOUR TOTAL SCORE"
	call letrero		;bb83   ; HL, a donde; DE, que dice, hasta FFh
	ld de,0bc8bh		;bb86
	ld hl,038a6h		;bb89   ; "HI-SCORE"
	call letrero		;bb8c   ; HL, a donde; DE, que dice, hasta FFh
	ld de,0bc94h		;bb8f
	ld hl,038e6h		;bb92   ; el dibujo del sprite 7
	call letrero		;bb95   ; HL, a donde; DE, que dice, hasta FFh
	ld de,0bca6h		;bb98
	ld hl,039cch		;bb9b   ; el dibujo del sprite 14
	call letrero		;bb9e   ; HL, a donde; DE, que dice, hasta FFh
	ld b,005h		;bba1
	ld ix,0d000h		;bba3   ; el record: golpes de los 18 hoyos
	call pinta_un_total		;bba7   ; Y lo que se separa de 72
	ld b,007h		;bbaa
	ld ix,0d04fh		;bbac   ; el total del primero
	call pinta_un_total		;bbb0   ; Y lo que se separa de 72
	ld a,(0d002h)		;bbb3   ; cuantos juegan
	cp 001h		;bbb6   ; ¿juega uno solo?
	jr z,espera_el_boton_2		;bbb8
	ld de,0bc9dh		;bbba
	ld hl,03926h		;bbbd   ; el dibujo del sprite 9
	call letrero		;bbc0   ; HL, a donde; DE, que dice, hasta FFh
	ld b,009h		;bbc3
	ld ix,0d051h		;bbc5   ; el total del segundo
	call pinta_un_total		;bbc9   ; Y lo que se separa de 72
espera_el_boton_2:
	ld hl,0110ah		;bbcc   ; en los dibujos de los caracteres, tercio 3
	ld (0d077h),hl		;bbcf   ; la distancia a lo ancho, o donde va un letrero
	jp espera_un_boton		;bbd2   ; "PUSH BUTTON", parpadeando. Apunta quien ha apretado
suma_los_18:
	ld hl,00000h		;bbd5
	ld b,012h		;bbd8
otro_hoyo_3:
	ld a,(de)			;bbda
	add a,l			;bbdb
	ld l,a			;bbdc
	jr nc,sin_acarreo_2		;bbdd
	inc h			;bbdf
sin_acarreo_2:
	inc de			;bbe0
	djnz otro_hoyo_3		;bbe1
	ld (ix+000h),l		;bbe3
	ld (ix+001h),h		;bbe6
	ret			;bbe9
pinta_un_total:		; Y lo que se separa de 72
	ld l,(ix+000h)		;bbea
	ld h,(ix+001h)		;bbed
	ld (0d021h),hl		;bbf0   ; el numero que se pinta
	push hl			;bbf3
	ld c,011h		;bbf4
	call sitio_en_la_pantalla		;bbf6   ; de columna y renglon a direccion
	ld (0d023h),hl		;bbf9   ; donde se pinta
	push bc			;bbfc
	call pinta_un_numero		;bbfd   ; con las cifras de D020
	pop bc			;bc00
	pop hl			;bc01
	ld de,00048h		;bc02   ; 72: el par del campo
	or a			;bc05   ; sin acarreo, para restar
	sbc hl,de		;bc06
	jr z,igual_que_el_par		;bc08
	jr c,por_debajo_2		;bc0a
	ld (0d021h),hl		;bc0c   ; el numero que se pinta
	ld a,0cch		;bc0f
	jr pinta_la_diferencia		;bc11
igual_que_el_par:
	ld (0d021h),hl		;bc13   ; el numero que se pinta
	xor a			;bc16
	jr pinta_la_diferencia		;bc17
por_debajo_2:
	ld a,h			;bc19
	cpl			;bc1a   ; las que no estan apretadas, a cero
	ld h,a			;bc1b
	ld a,l			;bc1c
	cpl			;bc1d   ; las que no estan apretadas, a cero
	ld l,a			;bc1e
	inc hl			;bc1f
	ld (0d021h),hl		;bc20   ; el numero que se pinta
	ld a,0cdh		;bc23
pinta_la_diferencia:
	ld c,015h		;bc25
	call sitio_en_la_pantalla		;bc27   ; de columna y renglon a direccion
	call 0004dh		;bc2a   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;bc2d
	ld (0d023h),hl		;bc2e   ; donde se pinta
	call pinta_un_numero		;bc31   ; con las cifras de D020
	ret			;bc34
espera_un_boton:		; "PUSH BUTTON", parpadeando. Apunta quien ha apretado
	ld de,0ffffh		;bc35
otra_mirada:
	ld b,003h		;bc38
otro_mando:
	push bc			;bc3a
	push de			;bc3b
	ld a,b			;bc3c
	dec a			;bc3d
	ld (0d0e9h),a		;bc3e   ; con que se juega ahora: 0 teclado, 1 y 2 mandos
	call mira_la_suya		;bc41   ; A: 0, el boton; FFh, nada; o la direccion
	pop de			;bc44
	pop bc			;bc45
	or a			;bc46
	ret z			;bc47
	djnz otro_mando		;bc48
	inc de			;bc4a
	ld a,e			;bc4b
	or a			;bc4c
	jr nz,otra_mirada		;bc4d
	ld a,d			;bc4f
	cp 00ch		;bc50   ; ¿12?
	jr z,espera_un_boton		;bc52   ; "PUSH BUTTON", parpadeando. Apunta quien ha apretado
	or a			;bc54
	jr z,borra_el_letrero		;bc55
	cp 004h		;bc57
	jr nz,otra_mirada		;bc59
	ld bc,(0d077h)		;bc5b   ; la distancia a lo ancho, o donde va un letrero
	ld de,0bb23h		;bc5f
	call letrero_en		;bc62   ; C y B, la columna y el renglon
	ld de,00600h		;bc65
	jr otra_mirada		;bc68
borra_el_letrero:
	xor a			;bc6a
	ld bc,(0d077h)		;bc6b   ; la distancia a lo ancho, o donde va un letrero
	call sitio_en_la_pantalla		;bc6f   ; de columna y renglon a direccion
	ld bc,0000ch		;bc72
	call 00056h		;bc75   ; BIOS FILVRM - Fills VRAM with value
	jr otra_mirada		;bc78

; ----------------------------------------------------------------------
; DATOS letreros_del_final: "YOUR TOTAL SCORE", "HI-SCORE", "PLAYER-1",
;   "PLAYER-2" y "PLAY OUT"
;   0xbc7a..0xbcaf  (53 bytes)
DATA_letreros_del_final:
	defb 0c2h,0b8h,0beh,0bbh,000h,0bdh,0b8h,0bdh,0aah,0b5h,000h,0bch,0ach,0b8h,0bbh,0aeh	; bc7a  ................
	defb 0ffh,0b1h,0b2h,0cdh,0bch,0ach,0b8h,0bbh,0aeh,0ffh,0b9h,0b5h,0aah,0c2h,0aeh,0bbh	; bc8a  ................
	defb 0cdh,0a1h,0ffh,0b9h,0b5h,0aah,0c2h,0aeh,0bbh,0cdh,0a2h,0ffh,0b9h,0b5h,0aah,0c2h	; bc9a  ................
	defb 000h,0b8h,0beh,0bdh,0ffh	; bcaa

; ======================================================================
; CODIGO 0xbcaf..0xbdab  (252 bytes)
; ======================================================================


prepara_el_turno:		; Juega el que esta mas lejos
	ld a,(0d002h)		;bcaf   ; cuantos juegan
	cp 001h		;bcb2   ; ¿juega uno solo?
	jr z,juega_el_primero		;bcb4
	ld a,(0d006h)		;bcb6   ; 1, el primero ha acabado el hoyo
	cp 001h		;bcb9   ; ¿ha acabado el primero?
	jr z,juega_el_segundo		;bcbb
	ld a,(0d00dh)		;bcbd   ; 1, el segundo ha acabado el hoyo
	cp 001h		;bcc0   ; ¿ha acabado el segundo?
	jr z,juega_el_primero		;bcc2
	ld a,002h		;bcc4   ; empieza en 2
	ld (0d013h),a		;bcc6   ; a quien le toca
	ld a,(0d00ch)		;bcc9   ; a que distancia ve el campo el segundo
	call distancia_en_metros		;bccc
	push hl			;bccf
	ld a,001h		;bcd0   ; empieza en 1
	ld (0d013h),a		;bcd2   ; a quien le toca
	ld a,(0d005h)		;bcd5   ; a que distancia ve el campo el primero: 1 entero, 2 mas cerca, 3 el green
	call distancia_en_metros		;bcd8
	pop de			;bcdb
	call 00020h		;bcdc   ; BIOS DCOMPR - Compares HL with DE | quien esta mas lejos
	jr c,juega_el_segundo		;bcdf
juega_el_primero:
	ld a,(0d0e7h)		;bce1   ; con que juega el primero
	ld (0d0e9h),a		;bce4   ; con que se juega ahora: 0 teclado, 1 y 2 mandos
	ld a,001h		;bce7
	ld hl,0d004h		;bce9   ; los golpes del primero en este hoyo
	jr carga_sus_datos		;bcec
juega_el_segundo:
	ld a,(0d0e8h)		;bcee   ; con que juega el segundo
	ld (0d0e9h),a		;bcf1   ; con que se juega ahora: 0 teclado, 1 y 2 mandos
	ld a,002h		;bcf4
	ld hl,0d00bh		;bcf6   ; los golpes del segundo en este hoyo
carga_sus_datos:
	ld (0d013h),a		;bcf9   ; a quien le toca
	inc (hl)			;bcfc   ; los golpes del segundo en este hoyo
	inc hl			;bcfd
	ld a,(hl)			;bcfe
	ld (0d04dh),a		;bcff   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	inc hl			;bd02
	call lee_dos_bytes		;bd03
	ld (0d044h),bc		;bd06   ; donde esta la bola, a lo ancho
	call lee_dos_bytes		;bd0a
	ld (0d046h),bc		;bd0d   ; donde esta la bola, a lo alto
	xor a			;bd11   ; a cero
	ld (0d043h),a		;bd12   ; la altura de la bola
	ld de,09eedh		;bd15
	ld a,(0d013h)		;bd18   ; a quien le toca
	cp 001h		;bd1b   ; ¿el primero?
	jr z,color_de_su_ropa		;bd1d
	ld de,09ef2h		;bd1f
color_de_su_ropa:
	ld b,005h		;bd22
	ld hl,03b17h		;bd24   ; el dibujo del sprite 24
otro_color_2:
	call pon_uno_de_cada_cuatro		;bd27   ; los sprites van de cuatro en cuatro bytes
	inc de			;bd2a
	djnz otro_color_2		;bd2b
	ld a,003h		;bd2d   ; empieza en 3
	ld (0d034h),a		;bd2f   ; por donde va el palo, de 1 a 9
	call pinta_a_la_golfista		;bd32
	ld hl,03ac7h		;bd35   ; el dibujo del sprite 22
	ld bc,0bdabh		;bd38
	ld a,(0d04dh)		;bd3b   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	cp 003h		;bd3e   ; ¿en el green?
	jr z,letras_del_palo		;bd40
	ld bc,0bdadh		;bd42
letras_del_palo:
	ld a,(bc)			;bd45
	call 0004dh		;bd46   ; BIOS WRTVRM - Writes data in VRAM
	inc bc			;bd49
	inc hl			;bd4a
	ld a,(bc)			;bd4b
	call 0004dh		;bd4c   ; BIOS WRTVRM - Writes data in VRAM
	ld a,001h		;bd4f   ; empieza en 1
	ld (0d02ah),a		;bd51   ; hacia donde apunta, de 1 a 64
	ld a,(0d04dh)		;bd54   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	cp 003h		;bd57   ; ¿en el green?
	jr z,recuadro_del_putt		;bd59
	ld de,0bdafh		;bd5b
	call pinta_un_recuadro		;bd5e
	call pinta_la_flecha		;bd61
	ret			;bd64
recuadro_del_putt:
	ld de,0bdb3h		;bd65
	call pinta_un_recuadro		;bd68
	call apunta_en_el_green		;bd6b   ; Una cruz alrededor de la bola
	ld hl,03acbh		;bd6e   ; el dibujo del sprite 22
	ld a,(0d013h)		;bd71   ; a quien le toca
	cp 001h		;bd74   ; ¿el primero?
	jr z,para_el_primero		;bd76
	ld a,09eh		;bd78
	call 0004dh		;bd7a   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;bd7d
	ld a,09fh		;bd7e
	call 0004dh		;bd80   ; BIOS WRTVRM - Writes data in VRAM
	ret			;bd83
para_el_primero:
	ld a,070h		;bd84
	call 0004dh		;bd86   ; BIOS WRTVRM - Writes data in VRAM
	inc hl			;bd89
	ld a,071h		;bd8a
	call 0004dh		;bd8c   ; BIOS WRTVRM - Writes data in VRAM
	ret			;bd8f
pinta_un_recuadro:
	ld b,004h		;bd90
	ld hl,03a8ah		;bd92   ; el dibujo del sprite 20
otro_renglon_3:
	push bc			;bd95
	ld a,(de)			;bd96
	ld bc,00004h		;bd97
	call 00056h		;bd9a   ; BIOS FILVRM - Fills VRAM with value
	inc de			;bd9d
	ld bc,00020h		;bd9e   ; un renglon de la pantalla
	add hl,bc			;bda1
	pop bc			;bda2
	djnz otro_renglon_3		;bda3
	ret			;bda5
lee_dos_bytes:
	inc hl			;bda6
	ld c,(hl)			;bda7
	inc hl			;bda8
	ld b,(hl)			;bda9
	ret			;bdaa

; ----------------------------------------------------------------------
; DATOS recuadro_del_palo: Para el putt y para los demas
;   0xbdab..0xbdb7  (12 bytes)
DATA_recuadro_del_palo:
	defb 0b9h,0bdh,0c0h,0a1h,05ch,050h,050h,050h,001h,018h,018h,018h	; bdab  ....\PPP....

; ======================================================================
; CODIGO 0xbdb7..0xbe97  (224 bytes)
; ======================================================================


distancia_hasta_el_hoyo:		; La raiz de la suma de los cuadrados
	push ix		;bdb7
	ld hl,0d077h		;bdb9   ; la distancia a lo ancho, o donde va un letrero
	push hl			;bdbc
	ld hl,0d007h		;bdbd   ; donde esta la bola del primero, a lo ancho
	ld a,(0d013h)		;bdc0   ; a quien le toca
	cp 001h		;bdc3   ; ¿el primero?
	jr z,y_la_linea		;bdc5
	ld hl,0d00eh		;bdc7   ; donde esta la bola del segundo, a lo ancho
y_la_linea:
	push hl			;bdca
	ld hl,0d019h		;bdcb   ; la columna de la bandera, en puntos
	call resta_y_sin_signo		;bdce
	ld hl,0d079h		;bdd1   ; la distancia a lo alto
	push hl			;bdd4
	ld hl,0d009h		;bdd5   ; donde esta la bola del primero, a lo alto
	ld a,(0d013h)		;bdd8   ; a quien le toca
	cp 001h		;bddb   ; ¿el primero?
	jr z,los_cuadrados		;bddd
	ld hl,0d010h		;bddf   ; donde esta la bola del segundo, a lo alto
los_cuadrados:
	push hl			;bde2
	ld hl,0d01ah		;bde3   ; la linea de la bandera, en puntos
	call resta_y_sin_signo		;bde6
	ld a,(0d077h)		;bde9   ; la distancia a lo ancho, o donde va un letrero
	ld h,a			;bdec
	ld e,a			;bded
	call multiplica		;bdee   ; al cuadrado
	ld (0d077h),hl		;bdf1   ; la distancia a lo ancho, o donde va un letrero
	ld a,(0d079h)		;bdf4   ; la distancia a lo alto
	ld h,a			;bdf7
	ld e,a			;bdf8
	call multiplica		;bdf9   ; H por E
	ld d,h			;bdfc
	ld e,l			;bdfd
	ld hl,(0d077h)		;bdfe   ; la distancia a lo ancho, o donde va un letrero
	add hl,de			;be01
	call raiz_cuadrada		;be02   ; y la raiz
	ld a,l			;be05
	sla a		;be06   ; por dos: metros
	ld (0d01dh),a		;be08   ; lo que falta hasta el hoyo
	pop ix		;be0b
	ret			;be0d
resta_y_sin_signo:
	pop ix		;be0e
	ld e,(hl)			;be10
	ld d,000h		;be11
	sla e		;be13
	rl d		;be15
	sla e		;be17
	rl d		;be19
	ld hl,00001h		;be1b
	add hl,de			;be1e
	ex de,hl			;be1f
	pop iy		;be20
	ld l,(iy+000h)		;be22
	ld h,(iy+001h)		;be25
	sra h		;be28   ; entre 2
	rr l		;be2a
	sra h		;be2c   ; entre 2
	rr l		;be2e
	sra h		;be30   ; entre 2
	rr l		;be32
	or a			;be34   ; sin acarreo, para restar
	sbc hl,de		;be35
	jr nc,segun_la_vista_2		;be37
	ld a,h			;be39
	cpl			;be3a   ; las que no estan apretadas, a cero
	ld h,a			;be3b
	ld a,l			;be3c
	cpl			;be3d   ; las que no estan apretadas, a cero
	ld l,a			;be3e
	inc hl			;be3f
segun_la_vista_2:
	ld a,(0d04dh)		;be40   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	ld b,a			;be43
	ld a,003h		;be44
	sub b			;be46
	jr z,apuntala		;be47
	ld b,a			;be49
la_mitad_otra_vez:
	srl h		;be4a   ; entre 2
	rr l		;be4c
	djnz la_mitad_otra_vez		;be4e
apuntala:
	ld a,l			;be50
	srl a		;be51   ; entre 2
	pop hl			;be53
	ld (hl),a			;be54
	push ix		;be55
	ret			;be57
pinta_el_campo:
	ld a,(0d04dh)		;be58   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	cp 001h		;be5b   ; ¿el campo entero?
	jr z,el_campo_entero		;be5d
	ld hl,03800h		;be5f   ; el dibujo del sprite 0
	ld bc,00280h		;be62
	ld a,018h		;be65
	call 00056h		;be67   ; BIOS FILVRM - Fills VRAM with value
	ld de,0d019h		;be6a   ; la columna de la bandera, en puntos
	ld hl,09ce1h		;be6d   ; donde empieza el green a lo ancho
	call resta_el_borde		;be70
	ld c,a			;be73
	ld b,000h		;be74
	push bc			;be76
	ld de,0d01ah		;be77   ; la linea de la bandera, en puntos
	ld hl,09cf3h		;be7a   ; donde empieza el green a lo alto
	call resta_el_borde		;be7d
	ld h,a			;be80
	ld e,020h		;be81   ; 32 unidades por punto
	call multiplica		;be83   ; H por E
	pop bc			;be86
	add hl,bc			;be87
	ld bc,03800h		;be88
	add hl,bc			;be8b
	ld a,003h		;be8c
	call 0004dh		;be8e   ; BIOS WRTVRM - Writes data in VRAM
	ret			;be91
el_campo_entero:
	ld hl,0c000h		;be92   ; el mapa del hoyo, caracter a caracter
	jr $+5		;be95

; ----------------------------------------------------------------------
; DATOS resto_suelto_2
;   0xbe97..0xbe9a  (3 bytes)
DATA_resto_suelto_2:
	defb 021h,080h,0c2h	; be97

; ======================================================================
; CODIGO 0xbe9a..0xbee3  (73 bytes)
; ======================================================================


el_campo_entero_p1:
	ld de,03800h		;be9a
	ld bc,00280h		;be9d
	call 0005ch		;bea0   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ret			;bea3
resta_el_borde:
	push de			;bea4
	ld a,(0d012h)		;bea5   ; el hoyo, de 1 a 18
	dec a			;bea8
	ld c,a			;bea9
	ld b,000h		;beaa
	add hl,bc			;beac
	ld b,(hl)			;bead   ; donde empieza el green de este hoyo
	pop hl			;beae
	ld a,(hl)			;beaf
	sub b			;beb0
	ret			;beb1
que_vista_le_toca:		; El green, si esta cerca; si no, el campo entero
	ld hl,(0d044h)		;beb2   ; donde esta la bola, a lo ancho
	ld de,00040h		;beb5
	and a			;beb8
	sbc hl,de		;beb9
	ld de,09ce1h		;bebb   ; donde empieza el green a lo ancho
	ex de,hl			;bebe
	ld bc,00380h		;bebf
	call esta_dentro		;bec2
	jr c,campo_entero		;bec5
	ld hl,(0d046h)		;bec7   ; donde esta la bola, a lo alto
	ld de,00010h		;beca
	and a			;becd
	sbc hl,de		;bece
	ld de,09cf3h		;bed0   ; donde empieza el green a lo alto
	ex de,hl			;bed3
	ld bc,00260h		;bed4
	call esta_dentro		;bed7
	jr c,campo_entero		;beda
	ld a,003h		;bedc
	jp apunta_la_vista		;bede
campo_entero:
	jr $+37		;bee1

; ----------------------------------------------------------------------
; DATOS vista_intermedia_sin_usar: Miraba si la bola cabia en la vista 2. Un
;   salto pasa por encima
;   0xbee3..0xbf06  (35 bytes)
DATA_vista_intermedia_sin_usar:
	defb 021h,0c1h,09ch,0edh,05bh,044h,0d0h,001h,000h,002h,0cdh,036h,0bfh,038h,014h,021h	; bee3  !...[D.....6.8.!
	defb 0d1h,09ch,0edh,05bh,046h,0d0h,001h,040h,001h,0cdh,036h,0bfh,038h,005h,03eh,002h	; bef3  ...[F..@..6.8.>.
	defb 0c3h,008h,0bfh	; bf03

; ======================================================================
; CODIGO 0xbf06..0xbf92  (140 bytes)
; ======================================================================


vista_1:
	ld a,001h		;bf06   ; empieza en 1
apunta_la_vista:
	ld (0d04dh),a		;bf08   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	ret			;bf0b
guarda_sus_datos:
	call que_vista_le_toca		;bf0c   ; El green, si esta cerca; si no, el campo entero
	ld ix,0d005h		;bf0f   ; a que distancia ve el campo el primero: 1 entero, 2 mas cerca, 3 el green
	ld a,(0d013h)		;bf13   ; a quien le toca
	cp 001h		;bf16   ; ¿el primero?
	jr z,los_de_este		;bf18
	ld ix,0d00ch		;bf1a   ; a que distancia ve el campo el segundo
los_de_este:
	ld hl,(0d044h)		;bf1e   ; donde esta la bola, a lo ancho
	ld (ix+002h),l		;bf21   ; el jugador: su bola, a lo ancho
	ld (ix+003h),h		;bf24   ; el jugador: su bola, a lo ancho
	ld hl,(0d046h)		;bf27   ; donde esta la bola, a lo alto
	ld (ix+004h),l		;bf2a   ; el jugador: su bola, a lo alto
	ld (ix+005h),h		;bf2d   ; el jugador: su bola, a lo alto
	ld a,(0d04dh)		;bf30   ; a que distancia se ve el campo: 1 entero, 2 mas cerca, 3 el green
	ld (ix+000h),a		;bf33   ; el jugador: a que distancia ve el campo
esta_dentro:
	push bc			;bf36
	push de			;bf37
	call por_32		;bf38
	pop hl			;bf3b
	call 00020h		;bf3c   ; BIOS DCOMPR - Compares HL with DE
	pop bc			;bf3f
	ret c			;bf40
	ex de,hl			;bf41
	add hl,bc			;bf42
	call 00020h		;bf43   ; BIOS DCOMPR - Compares HL with DE
	ret			;bf46
por_32:
	ld a,(0d012h)		;bf47   ; el hoyo, de 1 a 18
	dec a			;bf4a
	ld c,a			;bf4b
	ld b,000h		;bf4c
	add hl,bc			;bf4e
	ld h,(hl)			;bf4f
	ld e,020h		;bf50   ; 32 unidades por punto
	call multiplica		;bf52   ; H por E
	ex de,hl			;bf55
	ret			;bf56
toca_tres_voces:
	ld (0d085h),hl		;bf57   ; la musica: voz A
	ld (0d0a5h),de		;bf5a   ; la musica: voz B
	ld (0d0c5h),bc		;bf5e   ; la musica: voz C
	ld hl,0d085h		;bf62   ; la musica: voz A
	ld de,0d0a5h		;bf65   ; la musica: voz B
	ld bc,0d0c5h		;bf68   ; la musica: voz C
	ld a,007h		;bf6b   ; las tres voces
	call toca		;bf6d
	ret			;bf70
calla_todo:
	ld hl,0d085h		;bf71   ; la musica: voz A
	ld de,0d0a5h		;bf74   ; la musica: voz B
	ld bc,0d0c5h		;bf77   ; la musica: voz C
	ld a,007h		;bf7a   ; las tres voces
	call calla		;bf7c
	ret			;bf7f
toca_un_ruido:
	push de			;bf80
	call calla_todo		;bf81   ; silencio
	pop de			;bf84
	ld (0d0a5h),de		;bf85   ; la musica: voz B
	ld a,002h		;bf89
	ld de,0d0a5h		;bf8b   ; la musica: voz B
	call toca		;bf8e
	ret			;bf91

; ----------------------------------------------------------------------
; DATOS relleno: 84h y 00h
;   0xbf92..0xc000  (110 bytes)
DATA_relleno:
	defb 084h,000h,084h,000h,084h,000h,084h,000h,084h,000h,084h,000h,084h,000h,084h,000h	; bf92  ................
	defb 084h,000h,084h,000h,084h,000h,084h,000h,084h,000h,084h,000h,084h,000h,084h,000h	; bfa2  ................
	defb 084h,000h,084h,000h,084h,000h,084h,000h,084h,000h,084h,000h,084h,000h,084h,000h	; bfb2  ................
	defb 084h,000h,084h,000h,084h,000h,084h,000h,084h,000h,084h,000h,084h,000h,084h,000h	; bfc2  ................
	defb 084h,000h,084h,000h,084h,000h,084h,000h,084h,000h,084h,000h,084h,000h,084h,000h	; bfd2  ................
	defb 084h,000h,084h,000h,084h,000h,084h,000h,084h,000h,084h,000h,084h,000h,084h,000h	; bfe2  ................
	defb 084h,000h,084h,000h,084h,000h,084h,000h,084h,000h,084h,000h,084h,000h	; bff2  ..............
