; Far calls to another bank

MACRO? farcall ; bank, address
	assert !(\1 & $8000), "cannot `farcall \1` in RAM"
	rst FarCall
	dwb \1, BANK(\1)
ENDM

MACRO? farjp ; bank, address
	assert !(\1 & $8000), "cannot `farjp \1` in RAM"
	rst FarCall
	dwb \1 | $8000, BANK(\1)
ENDM

DEF callfar EQUS "farcall"

MACRO homecall
	ldh a, [hROMBank]
	push af
	ld a, BANK(\1)
	rst Bankswitch
	call \1
	pop af
	rst Bankswitch
ENDM
