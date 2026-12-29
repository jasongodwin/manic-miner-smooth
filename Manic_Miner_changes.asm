; MANIC MINER (Software Projects release): faster drawing, no tearing, twice as many pictures.
; Patches the 32K code block. The rules of the game are untouched.
; To build: save the tape's 32768-byte code block as mm.bin beside this file, then run
; sjasmplus mmx.asm   which writes the changed block to mmx.bin
; PASSES below is the number of TV frames in one turn of the game. 4 is the original pace.
	DEVICE ZXSPECTRUM48
	ORG 32768
	INCBIN "mm.bin"
CAVERN	equ 33799
CH	equ 3
HD	equ 9
PASSES	equ 4		; TV frames for one turn of the main loop, as the original
WORK	equ $60		; high bytes: working picture, empty cavern, screen
EMPTY	equ $70
; ---------------------------------------------------------------- patches
	ORG 34483
	call NEWCAV	; was CALL 35451: draw the empty cavern
	ORG 34629
	jp TOP		; was the two LDIRs that wipe the picture
	ORG 34728
	jp 34739	; was the LDIR to the screen
	ORG 34766
	jp SHOWALL	; was the LDIR of the colours
	ORG 34896
	jp NOTE		; the tune is now played in the spare time
	ORG 35776
	jp CRUMBLE	; a crumbling floor: one more cell to show
	ORG 36342
	call HGUARD	; horizontal guardians
	ORG 36755
	jp GOTITEM	; an item has been collected
	ORG 36790
	call DITEM	; draw an item
	ORG 36842
	jp PORTAL
	ORG 36863
	jp SPRITE	; every other sprite
SPLOOP:	bit 0,c		; the original loop, a little shorter
	ld a,(de)
	jr z,.a
	and (hl)
	ret nz
	ld a,(de)
	or (hl)
.a	ld (hl),a
	inc l
	inc de
	bit 0,c
	ld a,(de)
	jr z,.b
	and (hl)
	ret nz
	ld a,(de)
	or (hl)
.b	ld (hl),a
	dec l
	inc de
	inc h
	ld a,h
	and 7
	call z,NEXTR
	djnz SPLOOP
	xor a
	ret
	ASSERT $ <= 36915
	ORG 37541
	jp WILLY
; ---------------------------------------------------------------- first gap
	ORG 37719
GAPA:
NEWCAV:	ld a,1
	ld (FULL),a
	ld a,17
	ld (DLY),a
	ld a,CH
	ld (CHANCES),a
	ld a,$94
	ld i,a
	im 2
	jp 35451
NOTE:	add hl,de	; the note to play while we wait
	ld a,(hl)
	ld (NOTEV),a
	jp 34917
; every sprite the game draws is noted, then drawn as before
HGUARD:	ld a,9		; bit 0 blend, bit 3 may be shown half-way across
	jr SPR1
SPRITE:	ld a,h
	and $f0
	cp WORK
	jr nz,DRAW2	; the little Willys at the bottom go straight to the screen
	ld a,c
SPR1:	call LOG
DRAW2:	ld b,16		; the original routine, with its collision test
	jp SPLOOP
PORTAL:	ld a,(32911)
	ld (hl),a
	inc hl
	ld (hl),a
	ld de,31
	add hl,de
	ld (hl),a
	inc hl
	ld (hl),a
	ld de,32912
	ld hl,(32946)
	ld a,4		; never moves
	ld c,0
	jr SPR1
GOTITEM:
	ld (iy+0),0
	ld l,(iy+1)	; show the hole where it was
	ld h,(iy+3)
	call CELL
	jp 36793
CRUMBLE:
	ld c,l
	ld a,h
	add a,27
	or 7
	ld b,a
	push hl
	ld l,c
	and $f8
	ld h,a
	call CELL
	pop hl
	jp 35783
DITEM:	push de
	ex de,hl
	ld a,6		; an 8 x 8 item
	call LOG
	ex de,hl
	pop de
	jp 37600
	DISPLAY "gap A ends ",/D,$
	ASSERT $ <= $9400
; ---------------------------------------------------------------- interrupts
	ORG $9400
	DUP 257
	db $95
	EDUP
TICK:	db 0
FULL:	db 0
NOTEV:	db 0
NLOG:	db 0		; sprites drawn this turn
NOLD:	db 0		; and last turn
NCELL:	db 0
DLY:	db 0
CHANCES: db 0
NREC:	db 0		; rectangles now in the working picture
NSCR:	db 0		; and on the screen
CELLS:	ds 8
RECS:	ds 48+12	; 3 bytes each: shape, address
SCRS:	ds 48+12
	ASSERT $ <= $9595
	ORG $9595
ISR:	push af
	ld a,(TICK)
	inc a
	ld (TICK),a
	pop af
	ei
	ret
; ---------------------------------------------------------------- the lists
; note a sprite: A = kind, HL = place, DE = picture
LOG:	push hl
	push de
	push bc
	push hl
	push de
	ld e,a
	ld a,(NLOG)
	ld l,a
	inc a
	ld (NLOG),a
	ld a,l
	add a,a
	add a,a
	add a,l
LOGP:	ld hl,LOGA	; swaps between LOGA and LOGB
	add a,l
	ld l,a
	ld (hl),e
	inc l
	pop de
	pop bc
	ld (hl),c
	inc l
	ld (hl),b
	inc l
	ld (hl),e
	inc l
	ld (hl),d
	dec l
	dec l
	dec l
	dec l
	ld a,(hl)
	ld l,c
	ld h,b
	call RECT
	pop bc
	pop de
	pop hl
	ret
; note the rectangle it covers. A = kind, HL = place
RECT:	ex de,hl
	bit 1,a
	ld b,$81	; one cell, never moves
	jr nz,.k
	bit 2,a
	ld b,$82	; two wide, never moves
	jr nz,.k
	ld b,2
.k	ld a,b
RECTB:	ld b,a		; shape in A, place in DE
	ld a,(NREC)
	ld c,a
	inc a
	ld (NREC),a
	ld a,c
	add a,a
	add a,c
	ld hl,RECS
	add a,l
	ld l,a
	ld (hl),b
	inc l
	ld (hl),e
	inc l
	ld (hl),d
	ret
; note a cell of the empty cavern that has changed. HL = place, in any of the three
CELL:	ld a,h
	and $0f
	or EMPTY
	ld h,a
	ex de,hl
	ld hl,NCELL
	ld a,(hl)
	cp 4
	ret nc
	inc (hl)
	add a,a
	ld hl,CELLS
	add a,l
	ld l,a
	ld (hl),e
	inc l
	ld (hl),d
	ret
WILLY:	ld b,16		; A = his column and 31 is worked out as the original does
	ld a,(32876)
	and 31
	ld c,a
	ld a,(ix+0)
	or c
	ld l,a
	ld h,(ix+1)
	ld a,9
	call LOG
	jp 37549
; ---------------------------------------------------------------- copying
; 16 lines from HL to DE, 2 or 3 bytes wide (A). Crosses rows by itself.
COPY16:	ld c,a
	ld a,h
	and 7
	jr nz,.odd
	call .row
	call DOWNC
.row	push bc
	push hl
	push de
.c	push hl
	push de
	call ONECELL
	pop de
	pop hl
	inc l
	inc e
	dec c
	jr nz,.c
	pop de
	pop hl
	pop bc
	ret
.odd	ld b,16
	ld a,c
	cp 3
	jr z,.l3
.l2	ld a,(hl)
	ld (de),a
	inc l
	inc e
	ld a,(hl)
	ld (de),a
	dec l
	dec e
	inc h
	inc d
	ld a,h
	and 7
	jr z,.n2
	djnz .l2
	ret
.n2	call DOWN
	djnz .l2
	ret
.l3	ld a,(hl)
	ld (de),a
	inc l
	inc e
	ld a,(hl)
	ld (de),a
	inc l
	inc e
	ld a,(hl)
	ld (de),a
	dec l
	dec l
	dec e
	dec e
	inc h
	inc d
	ld a,h
	and 7
	jr z,.n3
	djnz .l3
	ret
.n3	call DOWN
	djnz .l3
	ret
DOWNC:	ld a,l		; one character row down, from the top of a cell
	add a,32
	ld l,a
	ld e,a
	ret nc
	ld a,h
	add a,8
	ld h,a
	ld a,d
	add a,8
	ld d,a
	ret
DOWN:	ld a,l
	add a,32
	ld l,a
	ld e,a
	ret c
	ld a,h
	sub 8
	ld h,a
	ld a,d
	sub 8
	ld d,a
	ret
ONECELL:
	DUP 7
	ld a,(hl)
	ld (de),a
	inc h
	inc d
	EDUP
	ld a,(hl)
	ld (de),a
	ret
; go through B rectangles at HL, copying each from page +C to page +C-D
EACH:	ld a,(NRTMP)
	or a
	ret z
	ld b,a
EACHR:	ld a,(hl)
	inc hl
	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	push hl
	push bc
OFFS:	ld bc,0		; B added to make the source, C to make the target
	ld l,e
	push af
	ld a,d
	add a,b
	ld h,a
	ld a,d
	add a,c
	ld d,a
	pop af
	bit 7,a		; things that never move
	jr z,EACHGO
SKIPST:	jr EACHGO		; ... are skipped when showing (patched)
	jr EACHNX
EACHGO:	and $7f
	dec a
	jr nz,EACHB
	call ONECELL
	jr EACHNX
EACHB:	inc a
	call COPY16
EACHNX:	pop bc
	pop hl
	djnz EACHR
	ret
; the cells and conveyor, from HL's picture. A = source page offset from empty, C = target offset
EXTRAS:	ld (.o1+1),a
	ld a,c
	ld (.o2+1),a
	ld a,(NCELL)
	or a
	jr z,.kong
	ld b,a
	ld hl,CELLS
	call .list
.kong	ld a,(CAVERN)
	cp 7
	jr z,.kk
	cp 11
	jr nz,.conv
.kk	ld b,6		; the Kong Beast's switches, wall and floor
	ld hl,KONG
	call .list
.conv	ld hl,(32880)
	ld a,(32882)
	ld c,a
	ld b,0
	call .row
	ld hl,(32880)
	inc h
	inc h
.row	push bc
	call .addr
	ldir
	pop bc
	ret
.list	ld e,(hl)
	inc hl
	ld d,(hl)
	inc hl
	push hl
	push bc
	ex de,hl
	call .addr
	call ONECELL
	pop bc
	pop hl
	djnz .list
	ret
.addr	ld e,l
	ld a,h
.o2	add a,0
	ld d,a
	ld a,h
.o1	add a,0
	ld h,a
	ret
KONG:	dw $7006,$7012,$7871,$7891,$704f,$7050
; ---- rub out everything in the working picture
WIPE:	ld a,(NREC)
	ld (NRTMP),a
	ld hl,(EMPTY-WORK)*256	; from the empty cavern
	ld (OFFS+1),hl
	ld a,EACHGO-SKIPST-2
	ld (SKIPST+1),a
	xor a
	ld (NREC),a
	ld hl,RECS
	call EACH
	xor a
	ld c,(WORK-EMPTY)&$ff
	jp EXTRAS
; ---- show what is in the working picture, and what it replaces
SHOW:	ld hl,($40-WORK)&$ff
	ld (OFFS+1),hl
	xor a
	ld (SKIPST+1),a
	ld a,(NSCR)
	ld (NRTMP),a
	or a
	jr z,.nonew
	ld b,a
	ld hl,SCRS
	ld de,RECS
.cmp	ld a,(de)
	cp (hl)		; as wide?
	jr c,.no
	inc e
	inc l
	ld a,(de)
	cp (hl)
	inc e
	inc l
	ld a,(de)
	jr nz,.no2
	cp (hl)
	jr nz,.no2
	dec l
	dec l
	ld (hl),$81	; covered: treat it as something that never moves
	inc l
	inc l
	jr .no2
.no	inc e
	inc l
	inc e
	inc l
.no2	inc e
	inc l
	djnz .cmp
.nonew	ld hl,SCRS
	call EACH
	ld a,(NREC)
	ld (NRTMP),a
	ld (NSCR),a
	ld hl,RECS
	call EACH
	ld hl,RECS
	ld de,SCRS
	ld bc,60
	ldir
	ld a,(WORK-EMPTY)&$ff
	ld c,($40-EMPTY)&$ff
	call EXTRAS
SHOWEND: ret
; ---------------------------------------------------------------- the stack at work
; 512 colours, 16 at a time: POP eight registers' worth, PUSH them back elsewhere.
; H = source page, D = target page
COLOURS:
	ld a,(LATE)
	or a
	jp nz,SLOWC
	di
	ld (CSP+1),sp
	ld b,8
	xor a
CLOOP:	ld (CKB+1),bc
	ld (CKH+1),hl
	ld (CKD+1),de
	ld c,a
	ld a,h
	ld (S0+2),a
	ld (S1+2),a
	ld (S2+2),a
	ld (S3+2),a
	ld a,d
	ld (U0+2),a
	ld (U1+2),a
	ld (U2+2),a
	ld a,c
	add a,64
	ld a,d
	adc a,0
	ld (U3+2),a
	ld a,c
	ld (S0+1),a
	add a,16
	ld (U0+1),a
	ld (S1+1),a
	add a,16
	ld (U1+1),a
	ld (S2+1),a
	add a,16
	ld (U2+1),a
	ld (S3+1),a
	add a,16
	ld (U3+1),a
	ld (CKA+1),a
S0:	ld sp,0
	pop af
	pop bc
	pop de
	pop hl
	exx
	ex af,af'
	pop af
	pop bc
	pop de
	pop hl
U0:	ld sp,0
	push hl
	push de
	push bc
	push af
	exx
	ex af,af'
	push hl
	push de
	push bc
	push af
S1:	ld sp,0
	pop af
	pop bc
	pop de
	pop hl
	exx
	ex af,af'
	pop af
	pop bc
	pop de
	pop hl
U1:	ld sp,0
	push hl
	push de
	push bc
	push af
	exx
	ex af,af'
	push hl
	push de
	push bc
	push af
S2:	ld sp,0
	pop af
	pop bc
	pop de
	pop hl
	exx
	ex af,af'
	pop af
	pop bc
	pop de
	pop hl
U2:	ld sp,0
	push hl
	push de
	push bc
	push af
	exx
	ex af,af'
	push hl
	push de
	push bc
	push af
S3:	ld sp,0
	pop af
	pop bc
	pop de
	pop hl
	exx
	ex af,af'
	pop af
	pop bc
	pop de
	pop hl
U3:	ld sp,0
	push hl
	push de
	push bc
	push af
	exx
	ex af,af'
	push hl
	push de
	push bc
	push af
CKB:	ld bc,0
CKH:	ld hl,0
CKD:	ld de,0
CKA:	ld a,0
	or a
	jr nz,.s
	inc h
	inc d
.s	dec b
	jp nz,CLOOP
CSP:	ld sp,0
	ei
	ret
; running late: a copy that can be interrupted
SLOWC:	ld bc,512
	ld l,0
	ld e,l
.l	DUP 8
	ldi
	EDUP
	jp pe,.l
	ret
LATE:	db 0
NRTMP:	db 0
; ---------------------------------------------------------------- the new order of things
TOP:	ld h,24064/256	; colours of the empty cavern
	ld d,23552/256
	call COLOURS
	ld a,(FULL)
	or a
	jr z,.w
	ld hl,EMPTY*256	; a new cavern: this once, copy it all
	ld de,WORK*256
	ld bc,4096
	ldir
	xor a
	ld (NREC),a
	ld (NSCR),a
	ld (NLOG),a
	jr .s
.w	call WIPE
.s	xor a
	ld (NCELL),a
	ld a,(NLOG)	; this turn's list becomes last turn's
	ld (NOLD),a
	xor a
	ld (NLOG),a
	ld hl,(LOGP+1)
	ld (OLDP+1),hl
	ld a,l
	xor $80
	ld l,a
	ld a,h
	xor 7
	ld h,a
	ld (LOGP+1),hl
	jp 34651
SHOWALL:
	ld a,(FULL)
	or a
	jr z,.go
	ld hl,WORK*256
	ld de,$4000
	ld bc,4096
	ldir
	call SHOWN
	xor a
	ld (FULL),a
	call SCOL
	jr .fin
.go	ld a,(32875)	; he has just died: show it as it is
	inc a
	jr z,.last
	ld a,(DLY)	; behind? then do without the half-way picture
	or a
	ld a,(TICK)
	jr z,.z
	dec a
.z	cp PASSES/2
	jr nc,.last
	call WIPE	; the half-way picture
	ld a,1
	call REDRAW
	ld a,PASSES/2
	call WAIT
	call SCOL
	call SHOW
	call WIPE	; then the real one
	xor a
	call REDRAW
.last	ld a,PASSES
	call WAIT
	xor a
	ld (TICK),a
	call SCOL
	call SHOW
.fin	xor a
	ld (NOTEV),a
	jp 34777
SHOWN:	xor a
	ld (TICK),a
	ld a,(NREC)	; remember what is on the screen
	ld (NSCR),a
	ld hl,RECS
	ld de,SCRS
	ld bc,60
	ldir
	ret
SCOL:	ld h,23552/256
	ld d,$58
	jp COLOURS
; ---- until frame A, play the note, or just wait
WAIT:	ld h,a
	ei
	ld a,(TICK)
	cp h
	jr c,.ok
	ld a,1		; late: copy without DI, or we could miss a frame,
	ld (LATE),a	; and if it keeps happening, start at the top of the frame
	ret nz
	ld d,HD
	bit 2,h		; the half-way picture can take what time is left
	ld a,(DLY)
	jr z,.d
	push hl
	ld hl,CHANCES
	dec (hl)
	pop hl
	jr nz,.d
	xor a
	ld (DLY),a
.d	or a
	jr nz,.go
	ret
.ok	xor a
	ld (LATE),a
	ld a,(DLY)	; once that frame starts, let the beam cross the cavern as well
	ld d,a
.go	ld a,(NOTEV)
	ld l,a
	ld e,a
	or a
	jr z,.s
	ld a,24
.s	ld (.x+1),a	; no note: the same loop, in silence
	ld a,(32883)
	ld c,a
.b	ld b,64
.o	ld a,c
	out (254),a
	dec e
	jr nz,.n
	ld e,l
	ld a,c
.x	xor 24
	ld c,a
.n	djnz .o
	ld a,(TICK)
	cp h
	jr c,.b
	ld a,d
	or a
	ret z
	dec d
	jr .b
; ---- draw this turn's list again. A = 1: half-way between last turn and this
REDRAW:	ld (HALFWAY),a
	ld a,(NLOG)
	or a
	ret z
	ld b,a
	ld hl,(LOGP+1)
OLDP:	ld de,LOGB
.l	push bc
	push hl
	push de
	call ONESPR
	pop de
	pop hl
	ld bc,5
	add hl,bc
	ex de,hl
	add hl,bc
	ex de,hl
	pop bc
	djnz .l
	ret
; one sprite, straight or half-way. HL = this turn's note, DE = last turn's
ONESPR:	push hl
	pop ix
	push de
	pop iy
	ld l,(ix+1)
	ld h,(ix+2)
	ld e,(ix+3)
	ld d,(ix+4)
	ld a,(ix+0)
	bit 1,a
	jr z,.spr
	call RECTK	; an item: 8 lines, written over what is there
	ld b,8
	ld hl,32948
	ex de,hl
	ld l,(ix+1)
	ld h,(ix+2)
.it	ld a,(de)
	ld (hl),a
	inc de
	inc h
	djnz .it
	ret
.spr	rra		; blend, or write over?
	ld a,$b6	; OR (HL)
	jr c,.or
	xor a
.or	ld (OR1),a
	ld (OR2),a
	ld a,(HALFWAY)
	or a
	jr z,.plain
	ld a,(ix+0)
	cp (iy+0)
	jr nz,.plain
	and 4
	jr nz,.plain
	call ACROSS	; how far has it moved sideways? in steps of two pixels
	ld c,a
	push hl
	push de
	ld l,(iy+1)
	ld h,(iy+2)
	ld e,(iy+3)
	call ACROSS
	sub c
	ld c,a		; old - new
	inc a
	cp 3
	jr nc,.far
	call DEPTH	; and up or down?
	ld b,a
	ld l,(ix+1)
	ld h,(ix+2)
	call DEPTH
	sub b
	jr nc,.dn
	neg
	cp 17
	jr nc,.far
	srl a
	neg
	jr .mid
.dn	cp 17
	jr nc,.far
	srl a
.mid	add a,b		; the height half-way
	ld b,a
	and 7
	or WORK
	ld h,a
	ld a,b
	rra
	rra
	rra
	and 8
	or h
	ld h,a
	ld a,b
	add a,a
	add a,a
	and $e0
	ld b,a
	ld a,(ix+1)
	and 31
	or b
	ld l,a
	pop de
	pop af
	ld a,c
	or a
	jr z,.plain
	jp m,.left
	jr .right
.far	pop de
	pop hl
.plain	ld a,(ix+0)
	call RECTK
	ld b,16
.p	ld a,(de)
	inc de
OR1:	or (hl)
	ld (hl),a
	inc l
	ld a,(de)
	inc de
OR2:	or (hl)
	ld (hl),a
	dec l
	call NEXTL
	djnz ONESPR.p
	ret
; it moved right, so half-way is one pixel further left
ONESPR.left:
	dec l
	call RECT3
	ld b,16
.l	ld a,(de)
	inc de
	ld c,a
	ld a,(de)
	inc de
	add a,a
	rl c
	ld (T3),a
	ld a,0
	adc a,a
	call PUT3
	djnz .l
	ret
ONESPR.right:
	call RECT3
	ld b,16
.l	ld a,(de)
	inc de
	srl a
	ld c,a
	ld a,(de)
	inc de
	rra
	push af
	ld a,0
	rra
	ld (T3),a
	pop af
	ld (.m+1),a
	ld a,c
.m	ld c,0
	call PUT3
	djnz .l
	ret
; three bytes: A, C, then T3; then down a line
PUT3:	or (hl)
	ld (hl),a
	inc l
	ld a,c
	or (hl)
	ld (hl),a
	inc l
	ld a,(T3)
	or (hl)
	ld (hl),a
	dec l
	dec l
NEXTL:	inc h
	ld a,h
	and 7
	ret nz
NEXTR:	ld a,l
	add a,32
	ld l,a
	ret c
	ld a,h
	sub 8
	ld h,a
	ret
T3:	db 0
RECTK:	push hl
	push de
	call RECT
	pop de
	pop hl
	ret
RECT3:	push hl
	push de
	ex de,hl
	ld a,3
	call RECTB
	pop de
	pop hl
	ret
; place across in steps of 2 pixels: column * 4 + picture, for things that walk
ACROSS:	bit 3,(ix+0)
	ld a,l
	jr z,.c
	and 31
	add a,a
	add a,a
	ld b,a
	ld a,e
	rlca
	rlca
	rlca
	and 3
	add a,b
	ret
.c	and 31
	add a,a		; others: any move sideways is too far
	add a,a
	add a,a
	ret
DEPTH:	ld a,h
	and 8
	add a,a
	add a,a
	add a,a
	ld e,a
	ld a,l
	and $e0
	rrca
	rrca
	or e
	ld e,a
	ld a,h
	and 7
	or e
	ret
HALFWAY: db 0
	DISPLAY "code ends ",/D,$
	ASSERT $ <= $9bb0
LOGA equ $9bb0
LOGB equ $9c30
	SAVEBIN "mmx.bin",32768,32768
