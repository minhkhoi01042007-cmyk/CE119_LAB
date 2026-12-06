       .data
tests:  .word 0xFFFFFFFF, 0xFFFFFFFF
        .word 0x80000000, 0x80000000
        .word 0x7FFFFFFF, 0x80000000
        .word 25520888, 25520888          # N x N
        .word -25520888, 25520888         # (-N) x N
lb1:     .asciiz "multu_sw: "
lb2:     .asciiz "multu   : "
lb3:     .asciiz "mult_sw : "
lb4:     .asciiz "mult    : "
        .text
        .globl main
main:
        la    $s0, tests
        li    $s1, 5
t_loop:
        lw    $s2, 0($s0)           # A
        lw    $s3, 4($s0)           # B
        # --- multu_sw
        la    $a0, lb1
        li    $v0, 4
        syscall
        move  $a0, $s2
        move  $a1, $s3
        jal   multu_sw
        move  $a0, $v1              # cao
        move  $a1, $v0              # thap
        jal   print_pair
        # --- multu (phan cung)
        la    $a0, lb2
        li    $v0, 4
        syscall
        multu $s2, $s3
        mfhi  $a0
        mflo  $a1
        jal   print_pair
        # --- mult_sw
        la    $a0, lb3
        li    $v0, 4
        syscall
        move  $a0, $s2
        move  $a1, $s3
        jal   mult_sw
        move  $a0, $v1
        move  $a1, $v0
        jal   print_pair
        # --- mult (phan cung)
        la    $a0, lb4
        li    $v0, 4
        syscall
        mult  $s2, $s3
        mfhi  $a0
        mflo  $a1
        jal   print_pair
        li    $a0, 10
        li    $v0, 11
        syscall
        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        bne   $s1, $zero, t_loop
        li    $v0, 10
        syscall

#----------------------------------------------------------------
# multu_sw (thu tuc la): nhan khong dau 32 x 32 -> 64 bit bang dich-cong
#   vao : $a0 = so bi nhan, $a1 = so nhan
#   ra  : $v0 = 32 bit thap, $v1 = 32 bit cao cua tich
#   dung: $t0,$t1 (so bi nhan 64 bit: thap, cao), $t2 (dem), $t3,$t4,$t5 ; $a1 bi doi
#----------------------------------------------------------------
multu_sw:
        move  $t0, $a0              # so bi nhan, nua thap
        li    $t1, 0                # so bi nhan, nua cao = 0
        li    $v0, 0                # tich thap
        li    $v1, 0                # tich cao
        li    $t2, 32               # 32 vong
mu_loop:
        andi  $t3, $a1, 1           # bit 0 cua so nhan
        beq   $t3, $zero, mu_skip
        addu  $v0, $v0, $t0         # tich thap += bi nhan thap
        sltu  $t4, $v0, $t0         # nho sang nua cao (cung ky thuat co C o TN1)
        addu  $v1, $v1, $t1         # tich cao += bi nhan cao
        addu  $v1, $v1, $t4         # cong them nho
mu_skip:
        srl   $t5, $t0, 31          # bit bi day ra khoi nua thap
        sll   $t0, $t0, 1           # dich trai so bi nhan 64 bit
        sll   $t1, $t1, 1
        or    $t1, $t1, $t5
        srl   $a1, $a1, 1           # dich phai so nhan
        addiu $t2, $t2, -1
        bne   $t2, $zero, mu_loop
        jr    $ra

#----------------------------------------------------------------
# mult_sw (thu tuc khong la): nhan co dau 32 x 32 -> 64 bit
#   vao : $a0, $a1 (bu 2)
#   ra  : $v0 = thap, $v1 = cao cua tich co dau 64 bit
#   dung: $s0 (dau cua tich) - duoc cat/khoi phuc ; $t0
#----------------------------------------------------------------
mult_sw:
        addiu $sp, $sp, -8
        sw    $ra, 0($sp)
        sw    $s0, 4($sp)
        xor   $s0, $a0, $a1
        srl   $s0, $s0, 31          # 1 neu hai so trai dau
        bgez  $a0, ms_a
        subu  $a0, $zero, $a0       # |A| (subu: khong gay ngoai le voi 0x80000000)
ms_a:
        bgez  $a1, ms_b
        subu  $a1, $zero, $a1       # |B|
ms_b:
        jal   multu_sw              # nhan hai tri tuyet doi (khong dau)
        beq   $s0, $zero, ms_done
        nor   $v0, $v0, $zero       # doi dau 64 bit: ~x + 1
        nor   $v1, $v1, $zero
        addiu $v0, $v0, 1
        sltiu $t0, $v0, 1           # =1 neu nua thap tran ve 0 -> nho sang nua cao
        addu  $v1, $v1, $t0
ms_done:
        lw    $ra, 0($sp)
        lw    $s0, 4($sp)
        addiu $sp, $sp, 8
        jr    $ra

#----------------------------------------------------------------
# print_pair (cap san): in $a0 va $a1 dang hex, cach nhau dau cach, roi xuong dong
#   vao: $a0, $a1 ; dung: $t9, $v0 ; khong goi thu tuc khac
#----------------------------------------------------------------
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