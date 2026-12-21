.text
.org 0
b runtime_init
.word 0x20
.org 0x20
.ascii "MOD0"
.word 0x2000-0x20
.word 0x3080-0x20
.word 0x3080-0x20
.word 0,0,0
.org 0x100
runtime_init:
stp x29,x30,[sp,#-80]!
stp x19,x20,[sp,#16]
stp x21,x22,[sp,#32]
stp x23,x24,[sp,#48]
stp x25,x26,[sp,#64]
adr x9, runtime_init
sub x9,x9,#0x100
add x9,x9,#3,lsl #12
mov w10,#1
str w10,[x9]
movz x9, #16576
movk x9, #85, lsl #16
movk x9, #112, lsl #32
movk x9, #0, lsl #48
ldr w10,[x9]
movz w11, #1023
movk w11, #53511, lsl #16
cmp w10,w11
b.ne finish
movz x9, #580
movk x9, #32, lsl #16
movk x9, #112, lsl #32
movk x9, #0, lsl #48
ldr w10,[x9]
movz w11, #4072
movk w11, #64540, lsl #16
cmp w10,w11
b.ne finish
movz x9, #40236
movk x9, #31, lsl #16
movk x9, #112, lsl #32
movk x9, #0, lsl #48
ldr w10,[x9]
movz w11, #6470
movk w11, #37888, lsl #16
cmp w10,w11
b.ne finish
movz x9, #16612
movk x9, #85, lsl #16
movk x9, #112, lsl #32
movk x9, #0, lsl #48
ldr w10,[x9]
movz w11, #46224
movk w11, #38896, lsl #16
cmp w10,w11
b.ne finish
movz x9, #1092
movk x9, #32, lsl #16
movk x9, #112, lsl #32
movk x9, #0, lsl #48
ldr w10,[x9]
movz w11, #50175
movk w11, #53505, lsl #16
cmp w10,w11
b.ne finish
movz x9, #45064
movk x9, #220, lsl #16
movk x9, #112, lsl #32
movk x9, #0, lsl #48
ldr w10,[x9]
movz w11, #31741
movk w11, #43454, lsl #16
cmp w10,w11
b.ne finish
movz x9, #45008
movk x9, #31, lsl #16
movk x9, #112, lsl #32
movk x9, #0, lsl #48
ldr w10,[x9]
movz w11, #31741
movk w11, #43452, lsl #16
cmp w10,w11
b.ne finish
movz x9, #5728
movk x9, #32, lsl #16
movk x9, #112, lsl #32
movk x9, #0, lsl #48
ldr w10,[x9]
movz w11, #33791
movk w11, #53505, lsl #16
cmp w10,w11
b.ne finish
movz x9, #5468
movk x9, #24, lsl #16
movk x9, #112, lsl #32
movk x9, #0, lsl #48
ldr w10,[x9]
movz w11, #59037
movk w11, #37889, lsl #16
cmp w10,w11
b.ne finish
movz x9, #9292
movk x9, #32, lsl #16
movk x9, #112, lsl #32
movk x9, #0, lsl #48
ldr w10,[x9]
movz w11, #64645
movk w11, #38911, lsl #16
cmp w10,w11
b.ne finish
movz x9, #4900
movk x9, #24, lsl #16
movk x9, #112, lsl #32
movk x9, #0, lsl #48
ldr w10,[x9]
movz w11, #33791
movk w11, #53506, lsl #16
cmp w10,w11
b.ne finish
movz x9, #16548
movk x9, #35, lsl #16
movk x9, #112, lsl #32
movk x9, #0, lsl #48
ldr w10,[x9]
movz w11, #33791
movk w11, #53504, lsl #16
cmp w10,w11
b.ne finish
movz x9, #6948
movk x9, #24, lsl #16
movk x9, #112, lsl #32
movk x9, #0, lsl #48
ldr w10,[x9]
movz w11, #51552
movk w11, #37890, lsl #16
cmp w10,w11
b.ne finish
movz x19, #0
movk x19, #61440, lsl #16
movk x19, #112, lsl #32
movk x19, #0, lsl #48
mov x0,x19
movz w1, #32769
movk w1, #65535, lsl #16
movz x2, #16384
movk x2, #85, lsl #16
movk x2, #112, lsl #32
movk x2, #0, lsl #48
mov x3,#0x1000
svc #0x74
cbnz w0,finish
movz x20, #4096
movk x20, #61440, lsl #16
movk x20, #112, lsl #32
movk x20, #0, lsl #48
mov x0,x20
movz w1, #32769
movk w1, #65535, lsl #16
movz x2, #0
movk x2, #32, lsl #16
movk x2, #112, lsl #32
movk x2, #0, lsl #48
mov x3,#0x1000
svc #0x74
cbnz w0,finish
movz x21, #8192
movk x21, #61440, lsl #16
movk x21, #112, lsl #32
movk x21, #0, lsl #48
mov x0,x21
movz w1, #32769
movk w1, #65535, lsl #16
adr x2, runtime_init
sub x2,x2,#0x100
add x2,x2,#1,lsl #12
mov x3,#0x1000
svc #0x74
cbnz w0,finish
movz x22, #12288
movk x22, #61440, lsl #16
movk x22, #112, lsl #32
movk x22, #0, lsl #48
mov x0,x22
movz w1, #32769
movk w1, #65535, lsl #16
movz x2, #45056
movk x2, #220, lsl #16
movk x2, #112, lsl #32
movk x2, #0, lsl #48
mov x3,#0x1000
svc #0x74
cbnz w0,finish
movz x23, #16384
movk x23, #61440, lsl #16
movk x23, #112, lsl #32
movk x23, #0, lsl #48
mov x0,x23
movz w1, #32769
movk w1, #65535, lsl #16
movz x2, #40960
movk x2, #31, lsl #16
movk x2, #112, lsl #32
movk x2, #0, lsl #48
mov x3,#0x1000
svc #0x74
cbnz w0,finish
movz x24, #20480
movk x24, #61440, lsl #16
movk x24, #112, lsl #32
movk x24, #0, lsl #48
mov x0,x24
movz w1, #32769
movk w1, #65535, lsl #16
movz x2, #4096
movk x2, #32, lsl #16
movk x2, #112, lsl #32
movk x2, #0, lsl #48
mov x3,#0x1000
svc #0x74
cbnz w0,finish
movz x25, #24576
movk x25, #61440, lsl #16
movk x25, #112, lsl #32
movk x25, #0, lsl #48
mov x0,x25
movz w1, #32769
movk w1, #65535, lsl #16
movz x2, #4096
movk x2, #24, lsl #16
movk x2, #112, lsl #32
movk x2, #0, lsl #48
mov x3,#0x1000
svc #0x74
cbnz w0,finish
movz x26, #28672
movk x26, #61440, lsl #16
movk x26, #112, lsl #32
movk x26, #0, lsl #48
mov x0,x26
movz w1, #32769
movk w1, #65535, lsl #16
movz x2, #16384
movk x2, #35, lsl #16
movk x2, #112, lsl #32
movk x2, #0, lsl #48
mov x3,#0x1000
svc #0x74
cbnz w0,finish
adr x10,mega_wrapper
movz x11, #16576
movk x11, #85, lsl #16
movk x11, #112, lsl #32
movk x11, #0, lsl #48
sub x10,x10,x11
asr x10,x10,#2
and w9,w10,#0x3ffffff
movz w11, #0
movk w11, #5120, lsl #16
orr w9,w9,w11
str w9,[x19,#192]
adr x10,timer_wrapper
movz x11, #580
movk x11, #32, lsl #16
movk x11, #112, lsl #32
movk x11, #0, lsl #48
sub x10,x10,x11
asr x10,x10,#2
and w9,w10,#0x3ffffff
movz w11, #0
movk w11, #5120, lsl #16
orr w9,w9,w11
str w9,[x20,#580]
adr x10,no_cost
movz x11, #45064
movk x11, #220, lsl #16
movk x11, #112, lsl #32
movk x11, #0, lsl #48
sub x10,x10,x11
asr x10,x10,#2
and w9,w10,#0x3ffffff
movz w11, #0
movk w11, #5120, lsl #16
orr w9,w9,w11
str w9,[x22,#8]
adr x10,gate_wrapper
movz x11, #45008
movk x11, #31, lsl #16
movk x11, #112, lsl #32
movk x11, #0, lsl #48
sub x10,x10,x11
asr x10,x10,#2
and w9,w10,#0x3ffffff
movz w11, #0
movk w11, #5120, lsl #16
orr w9,w9,w11
str w9,[x23,#4048]
adr x10,optional_wrapper
movz x11, #5728
movk x11, #32, lsl #16
movk x11, #112, lsl #32
movk x11, #0, lsl #48
sub x10,x10,x11
asr x10,x10,#2
and w9,w10,#0x3ffffff
movz w11, #0
movk w11, #5120, lsl #16
orr w9,w9,w11
str w9,[x24,#1632]
adr x10,reason_wrapper
movz x11, #4900
movk x11, #24, lsl #16
movk x11, #112, lsl #32
movk x11, #0, lsl #48
sub x10,x10,x11
asr x10,x10,#2
and w9,w10,#0x3ffffff
movz w11, #0
movk w11, #5120, lsl #16
orr w9,w9,w11
str w9,[x25,#804]
adr x10,other_mega_wrapper
movz x11, #16548
movk x11, #35, lsl #16
movk x11, #112, lsl #32
movk x11, #0, lsl #48
sub x10,x10,x11
asr x10,x10,#2
and w9,w10,#0x3ffffff
movz w11, #0
movk w11, #5120, lsl #16
orr w9,w9,w11
str w9,[x26,#164]
movz w9, #1023
movk w9, #53511, lsl #16
str w9,[x21,#1792]
adr x10,original_mega
add x10,x10,#4
movz x11, #16580
movk x11, #85, lsl #16
movk x11, #112, lsl #32
movk x11, #0, lsl #48
sub x10,x11,x10
asr x10,x10,#2
and w9,w10,#0x3ffffff
movz w11, #0
movk w11, #5120, lsl #16
orr w9,w9,w11
str w9,[x21,#1796]
movz w9, #4072
movk w9, #64540, lsl #16
str w9,[x21,#1808]
adr x10,original_add
add x10,x10,#4
movz x11, #584
movk x11, #32, lsl #16
movk x11, #112, lsl #32
movk x11, #0, lsl #48
sub x10,x11,x10
asr x10,x10,#2
and w9,w10,#0x3ffffff
movz w11, #0
movk w11, #5120, lsl #16
orr w9,w9,w11
str w9,[x21,#1812]
movz w9, #31741
movk w9, #43454, lsl #16
str w9,[x21,#1824]
adr x10,original_cost
add x10,x10,#4
movz x11, #45068
movk x11, #220, lsl #16
movk x11, #112, lsl #32
movk x11, #0, lsl #48
sub x10,x11,x10
asr x10,x10,#2
and w9,w10,#0x3ffffff
movz w11, #0
movk w11, #5120, lsl #16
orr w9,w9,w11
str w9,[x21,#1828]
movz w9, #31741
movk w9, #43452, lsl #16
str w9,[x21,#1840]
adr x10,original_gate
add x10,x10,#4
movz x11, #45012
movk x11, #31, lsl #16
movk x11, #112, lsl #32
movk x11, #0, lsl #48
sub x10,x11,x10
asr x10,x10,#2
and w9,w10,#0x3ffffff
movz w11, #0
movk w11, #5120, lsl #16
orr w9,w9,w11
str w9,[x21,#1844]
movz w9, #33791
movk w9, #53505, lsl #16
str w9,[x21,#1856]
adr x10,original_optional
add x10,x10,#4
movz x11, #5732
movk x11, #32, lsl #16
movk x11, #112, lsl #32
movk x11, #0, lsl #48
sub x10,x11,x10
asr x10,x10,#2
and w9,w10,#0x3ffffff
movz w11, #0
movk w11, #5120, lsl #16
orr w9,w9,w11
str w9,[x21,#1860]
movz w9, #33791
movk w9, #53506, lsl #16
str w9,[x21,#1872]
adr x10,original_reason
add x10,x10,#4
movz x11, #4904
movk x11, #24, lsl #16
movk x11, #112, lsl #32
movk x11, #0, lsl #48
sub x10,x11,x10
asr x10,x10,#2
and w9,w10,#0x3ffffff
movz w11, #0
movk w11, #5120, lsl #16
orr w9,w9,w11
str w9,[x21,#1876]
movz w9, #33791
movk w9, #53504, lsl #16
str w9,[x21,#1888]
adr x10,original_other
add x10,x10,#4
movz x11, #16552
movk x11, #35, lsl #16
movk x11, #112, lsl #32
movk x11, #0, lsl #48
sub x10,x11,x10
asr x10,x10,#2
and w9,w10,#0x3ffffff
movz w11, #0
movk w11, #5120, lsl #16
orr w9,w9,w11
str w9,[x21,#1892]
mov x0,x21
movz w1, #32769
movk w1, #65535, lsl #16
adr x2, runtime_init
sub x2,x2,#0x100
add x2,x2,#1,lsl #12
mov x3,#0x1000
svc #0x75
mov x0,x26
movz w1, #32769
movk w1, #65535, lsl #16
movz x2, #16384
movk x2, #35, lsl #16
movk x2, #112, lsl #32
movk x2, #0, lsl #48
mov x3,#0x1000
svc #0x75
mov x0,x25
movz w1, #32769
movk w1, #65535, lsl #16
movz x2, #4096
movk x2, #24, lsl #16
movk x2, #112, lsl #32
movk x2, #0, lsl #48
mov x3,#0x1000
svc #0x75
mov x0,x24
movz w1, #32769
movk w1, #65535, lsl #16
movz x2, #4096
movk x2, #32, lsl #16
movk x2, #112, lsl #32
movk x2, #0, lsl #48
mov x3,#0x1000
svc #0x75
mov x0,x23
movz w1, #32769
movk w1, #65535, lsl #16
movz x2, #40960
movk x2, #31, lsl #16
movk x2, #112, lsl #32
movk x2, #0, lsl #48
mov x3,#0x1000
svc #0x75
mov x0,x22
movz w1, #32769
movk w1, #65535, lsl #16
movz x2, #45056
movk x2, #220, lsl #16
movk x2, #112, lsl #32
movk x2, #0, lsl #48
mov x3,#0x1000
svc #0x75
mov x0,x20
movz w1, #32769
movk w1, #65535, lsl #16
movz x2, #0
movk x2, #32, lsl #16
movk x2, #112, lsl #32
movk x2, #0, lsl #48
mov x3,#0x1000
svc #0x75
mov x0,x19
movz w1, #32769
movk w1, #65535, lsl #16
movz x2, #16384
movk x2, #85, lsl #16
movk x2, #112, lsl #32
movk x2, #0, lsl #48
mov x3,#0x1000
svc #0x75
adr x9, runtime_init
sub x9,x9,#0x100
add x9,x9,#3,lsl #12
mov w10,#2
str w10,[x9]
finish:
ldp x25,x26,[sp,#64]
ldp x23,x24,[sp,#48]
ldp x21,x22,[sp,#32]
ldp x19,x20,[sp,#16]
ldp x29,x30,[sp],#80
ret
bl mega_wrapper
bl timer_wrapper
bl no_cost
bl gate_wrapper
bl optional_wrapper
bl original_mega
bl original_add
bl original_cost
bl original_gate
bl original_optional
bl reason_wrapper
bl original_reason
bl other_mega_wrapper
bl original_other
.org 0x1000
mega_wrapper:
movz x9, #50124
movk x9, #84, lsl #16
movk x9, #112, lsl #32
movk x9, #0, lsl #48
cmp x30,x9
b.ne original_mega_jump
stp x29,x30,[sp,#-96]!
stp x19,x20,[sp,#16]
stp x21,x22,[sp,#32]
mov x19,x0
mov w20,wzr
mov w21,#0xff
mov w22,wzr
str xzr,[sp,#48]
adr x9, runtime_init
sub x9,x9,#0x100
add x9,x9,#3,lsl #12
ldr w10,[x9,#4]
add w10,w10,#1
str w10,[x9,#4]
str x19,[x9,#24]
ldr x10,[x19,#0x190]
str x10,[x9,#64]
ldr w10,[x19,#0x1a8]
str w10,[x9,#16]
ldr x0,[x19,#0x190]
ldrb w9,[x0,#0x68]
cbz w9,cleanup
ldrb w10,[x0,#0x60]
ldrb w21,[x0,#0xd0]
cmp w21,w10
b.hs cleanup
mov w1,w21
add x8,sp,#48
ldr x9,[x0]
ldr x16,[x9,#0x90]
blr x16
ldr x0,[sp,#48]
cbz x0,cleanup
movz x16, #16420
movk x16, #35, lsl #16
movk x16, #112, lsl #32
movk x16, #0, lsl #48
blr x16
and w20,w0,#1
mov w22,#1
cleanup:
add x0,sp,#48
movz x16, #27312
movk x16, #85, lsl #16
movk x16, #112, lsl #32
movk x16, #0, lsl #48
blr x16
adr x9, runtime_init
sub x9,x9,#0x100
add x9,x9,#3,lsl #12
str w20,[x9,#56]
str w21,[x9,#60]
cbz w20,inactive
ldr w10,[x9,#8]
add w10,w10,#1
str w10,[x9,#8]
str w21,[x9,#40]
mrs x10,tpidr_el0
str x10,[x9,#48]
mov w10,#1
str w10,[x9,#44]
mov x0,x19
mov w1,#1
movz x16, #9256
movk x16, #32, lsl #16
movk x16, #112, lsl #32
movk x16, #0, lsl #48
blr x16
adr x9, runtime_init
sub x9,x9,#0x100
add x9,x9,#3,lsl #12
str wzr,[x9,#44]
ldr w10,[x9,#12]
add w10,w10,#1
str w10,[x9,#12]
mov w0,#1
ldp x21,x22,[sp,#32]
ldp x19,x20,[sp,#16]
ldp x29,x30,[sp],#96
ret
inactive:
// Only a resolved, valid selected party member may receive initial energy.
cbz w22,initial_energy_done
ldr w10,[x19,#0x1ac]
ubfx w11,w10,#23,#8
cmp w11,#255
b.eq initial_energy_done
ldr s0,[x19,#0x1ac]
fcmp s0,#0.0
b.le initial_energy_done
ldr w10,[x19,#0x1a8]
ubfx w11,w10,#23,#8
cmp w11,#255
b.eq initial_energy_done
ldr s1,[x19,#0x1a8]
fcmp s1,s0
b.ge initial_energy_done
mrs x10,nzcv
str x10,[sp,#64]
mov x0,x19
movz x16,#1092
movk x16,#32,lsl #16
movk x16,#112,lsl #32
movk x16,#0,lsl #48
blr x16
ldr x10,[sp,#64]
msr nzcv,x10
initial_energy_done:
mov x0,x19
ldp x21,x22,[sp,#32]
ldp x19,x20,[sp,#16]
ldp x29,x30,[sp],#96
original_mega_jump:
adr x16,original_mega
br x16
.org 0x1480
no_cost:
adr x9, runtime_init
sub x9,x9,#0x100
add x9,x9,#3,lsl #12
ldr x10,[x9,#64]
ldr x11,[x0,#0x190]
cmp x11,x10
b.ne original_cost_jump
ldr w10,[x9,#32]
add w10,w10,#1
str w10,[x9,#32]
ret
original_cost_jump:
adr x16,original_cost
br x16
.org 0x1500
gate_wrapper:
movz x9, #5472
movk x9, #24, lsl #16
movk x9, #112, lsl #32
movk x9, #0, lsl #48
cmp x30,x9
b.ne original_gate_jump
adr x9, runtime_init
sub x9,x9,#0x100
add x9,x9,#3,lsl #12
ldr x10,[x9,#64]
ldr x11,[x0,#0x190]
cmp x11,x10
b.ne original_gate_jump
mov w0,wzr
ret
original_gate_jump:
adr x16,original_gate
br x16
.org 0x1600
optional_wrapper:
movz x9, #9296
movk x9, #32, lsl #16
movk x9, #112, lsl #32
movk x9, #0, lsl #48
cmp x30,x9
b.ne original_optional_jump
adr x9, runtime_init
sub x9,x9,#0x100
add x9,x9,#3,lsl #12
ldr x10,[x9,#24]
cmp x0,x10
b.ne original_optional_jump
ldr w10,[x9,#44]
cbz w10,original_optional_jump
mrs x10,tpidr_el0
ldr x11,[x9,#48]
cmp x10,x11
b.ne original_optional_jump
ldr w0,[x9,#40]
orr x0,x0,#0x100000000
ret
original_optional_jump:
adr x16,original_optional
br x16
.org 0x1680
other_mega_wrapper:
movz x9, #6952
movk x9, #24, lsl #16
movk x9, #112, lsl #32
movk x9, #0, lsl #48
cmp x30,x9
b.ne original_other_jump
adr x9, runtime_init
sub x9,x9,#0x100
add x9,x9,#3,lsl #12
ldr w10,[x9,#72]
cbz w10,original_other_jump
mrs x10,tpidr_el0
ldr x11,[x9,#80]
cmp x10,x11
b.ne original_other_jump
mov w0,wzr
ret
original_other_jump:
adr x16,original_other
br x16
.org 0x1700
original_mega:
.space 8
.org 0x1710
original_add:
.space 8
.org 0x1720
original_cost:
.space 8
.org 0x1730
original_gate:
.space 8
.org 0x1740
original_optional:
.space 8
.org 0x1750
original_reason:
.space 8
.org 0x1760
original_other:
.space 8
.org 0x1800
reason_wrapper:
stp x29,x30,[sp,#-48]!
str x19,[sp,#16]
mov x19,x0
adr x9, runtime_init
sub x9,x9,#0x100
add x9,x9,#3,lsl #12
ldr w10,[x9,#72]
str w10,[sp,#24]
ldr x10,[x9,#80]
str x10,[sp,#32]
str wzr,[sp,#40]
mrs x11,tpidr_el0
ldr w12,[sp,#24]
cbz w12,reason_context_mutate
cmp x10,x11
b.ne reason_call_original
reason_context_mutate:
mov w12,#1
str w12,[sp,#40]
str wzr,[x9,#72]
movz x11, #16616
movk x11, #85, lsl #16
movk x11, #112, lsl #32
movk x11, #0, lsl #48
cmp x30,x11
b.ne reason_call_original
ldr x10,[x9,#64]
ldr x11,[x0,#0x190]
cmp x11,x10
b.ne reason_call_original
mrs x10,tpidr_el0
str x10,[x9,#80]
mov w10,#1
str w10,[x9,#72]
reason_call_original:
adr x16,original_reason
blr x16
adr x9, runtime_init
sub x9,x9,#0x100
add x9,x9,#3,lsl #12
ldr w12,[sp,#40]
cbz w12,reason_context_restored
ldr w10,[sp,#24]
str w10,[x9,#72]
ldr x10,[sp,#32]
str x10,[x9,#80]
reason_context_restored:
ldr x10,[sp,#8]
movz x11, #16616
movk x11, #85, lsl #16
movk x11, #112, lsl #32
movk x11, #0, lsl #48
cmp x10,x11
b.ne reason_done
ldr x10,[x9,#64]
ldr x11,[x19,#0x190]
cmp x11,x10
b.ne reason_done
str w0,[x9,#36]
reason_done:
ldr x19,[sp,#16]
ldp x29,x30,[sp],#48
ret
.org 0x1c00
timer_wrapper:
movz x9, #40240
movk x9, #31, lsl #16
movk x9, #112, lsl #32
movk x9, #0, lsl #48
cmp x30,x9
b.ne original_add_jump
adr x9, runtime_init
sub x9,x9,#0x100
add x9,x9,#3,lsl #12
ldr x10,[x9,#64]
ldr x11,[x0,#0x190]
cmp x11,x10
b.ne original_add_jump
ldr w10,[x9,#20]
add w10,w10,#1
str w10,[x9,#20]
ldr s0,[x0,#0x1a8]
fcmp s0,#0.0
b.ne timer_done
ldr s0,[x0,#0x1ac]
fcmp s0,#0.0
b.le timer_done
stp x0,x30,[sp,#-16]!
movz x16, #1092
movk x16, #32, lsl #16
movk x16, #112, lsl #32
movk x16, #0, lsl #48
blr x16
adr x9, runtime_init
sub x9,x9,#0x100
add x9,x9,#3,lsl #12
ldr w10,[x9,#88]
add w10,w10,#1
str w10,[x9,#88]
ldp x0,x30,[sp],#16
timer_done:
ret
original_add_jump:
adr x16,original_add
br x16
.org 0x1d00
