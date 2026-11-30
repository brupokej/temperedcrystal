; These functions preserve all registers (a, bc, de, hl) unless otherwise stated.
; Functions that rely on "following" data access it via their return address on
; the stack, and update the return address to point past the data.

; In home/header.asm:
; FarCall::
;     dec sp ; push space for the return bank
; ; Stack layout:
; ; +1 pointer to function address and bank followed by return location
; ; +0 nothing
;     call _RstFarCall
; ; Stack layout:
; ; +1 return address
; ; +0 return bank
;     jmp _ReturnFarCall

_RstFarCall::
; Call the following dab pointer.
; Preserves af, bc, de, hl.
	dec sp ; push space for the target function pointer
	dec sp ; 'dec sp' preserves flags, unlike 'add sp, -2'
	push af
	push de
	push hl

; Stack layout:
; +11 pointer to dab pointer followed by return location
; +10 nothing
; +8  after 'call .do_farcall'
; +6  nothing
; +4  saved af
; +2  saved de
; +0  saved hl

; Write return bank to sp+10
	ld hl, sp + 10
	ldh a, [hROMBank]
	ld [hli], a

; Get function bank and address in a:de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [hli] ; LOW(function address)
	ld e, a
	ld a, [hli] ; HIGH(function address)
	ld d, a
	add a ; set carry if farjp
	ld a, [hli] ; function bank
	rst Bankswitch
	jr nc, .not_farjp
	res 7, d ; d has HIGH(function address), with the 'jump' flag bit cleared
	ld hl, DoNothing ; farjp is really a call and then jump to DoNothing
.not_farjp

; Write function pointer to sp+6
	push hl
	ld hl, sp + 8
	ld a, e
	ld [hli], a
	ld [hl], d
	pop de

; Update sp+11 pointer to be actual return location
	ld hl, sp + 11
	ld a, e
	ld [hli], a
	ld [hl], d

; Stack layout:
; +11 return address
; +10 return bank
; +8  after 'call .do_farcall'
; +6  target function
; +4  saved af
; +2  saved de
; +0  saved hl

; Restore registers and "return" to the target function
	pop hl
	pop de
	pop af
	ret

FarCall_hl::
; Call a:hl.
	and a ; clear carry (signal to call hl not de)
	; fallthrough

_DoFarCall:
	dec sp ; push space for the return bank
	push hl
	push af
; Stack layout:
; +5 return address
; +4 nothing
; +2 saved hl
; +0 saved af
; Write return bank to sp+0
	ldh a, [hROMBank]
	ld hl, sp + 4
	ld [hl], a
	pop af
	rst Bankswitch
	pop hl
; Stack layout:
; +1 return address
; +0 return bank
	jr nc, .call_hl
	call _de_
	jr _ReturnFarCall
.call_hl
	call _hl_
; fallthrough

_ReturnFarCall:
	push af
	push hl
; Stack layout:
; +5 return address
; +4 return bank
; +2 saved af
; +0 saved hl
	ld hl, sp + 4
	ld a, [hl]
	rst Bankswitch
	pop hl
	pop af
	inc sp
	ret

FarCall_de::
; Call a:de.
	scf ; set carry (signal to call de not hl)
	jr _DoFarCall
