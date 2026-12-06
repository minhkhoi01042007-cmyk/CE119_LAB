        .data
pairs:  .word 0x7FFFFFFF, 0x00000001
        .word 0xFFFFFFFF, 0x00000001
        .word 0x80000000, 0x80000000
        .word 0x00000001, 0x00000002
        .word 0x5A5A5A5A, 0xA5A5A5A6      

        .text
        .globl main
main:
        la    $s0, pairs
        li    $s1, 5                
loop:
        lw    $a0, 0($s0)
        lw    $a1, 4($s0)
        jal   add_flags
        move  $a0, $v0              
        move  $a1, $v1              
        jal   print_pair
        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        bne   $s1, $zero, loop
        li    $v0, 10
        syscall

add_flags:
        addu  $v0, $a0, $a1         # S = A + B
        sltu  $t0, $v0, $a0         # C = (S < A) khong dau
        xor   $t1, $a0, $v0         # bit31 = (dau A != dau S)
        xor   $t2, $a1, $v0         # bit31 = (dau B != dau S)
        and   $t1, $t1, $t2         # bit31 = 1 neu A,B cung dau va S khac dau
        srl   $t1, $t1, 31          # V
        sll   $t1, $t1, 1           # 2V
        or    $v1, $t0, $t1         # C + 2V
        jr    $ra

print_pair:
        move  $t9, $a1
        li    $v0, 34               # in so nguyen dang hex
        syscall
        li    $a0, 32               # dau cach
        li    $v0, 11
        syscall
        move  $a0, $t9
        li    $v0, 34
        syscall
        li    $a0, 10               # xuong dong
        li    $v0, 11
        syscall
        jr    $ra