
        .data
mt:     .word 7, 2
        .word -7, 2
        .word 7, -2
        .word -7, -2
        .word 0x80000000, -1
buf:    .space 14
lbA:    .asciiz "div_sw: q="
lbB:    .asciiz "div   : q="
lbR:    .asciiz "  r="
lbI:    .asciiz "itoa(-2147483648) = "

        .text
        .globl main
main:
        la    $s0, mt
        li    $s1, 5
m_loop:
        lw    $s2, 0($s0)
        lw    $s3, 4($s0)
        la    $a0, lbA
        li    $v0, 4
        syscall
        move  $a0, $s2
        move  $a1, $s3
        jal   div_sw
        move  $a0, $v0
        move  $a1, $v1
        jal   print_qr
        la    $a0, lbB
        li    $v0, 4
        syscall
        div   $s2, $s3
        mflo  $a0
        mfhi  $a1
        jal   print_qr
        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        bne   $s1, $zero, m_loop
        # itoa(-2147483648)
        la    $a0, lbI
        li    $v0, 4
        syscall
        li    $a0, 0x80000000
        la    $a1, buf
        jal   itoa
        la    $a0, buf
        li    $v0, 4
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall
        li    $v0, 10
        syscall

# print_qr: in thuong ($a0) va so du ($a1) dang thap phan co dau
print_qr:
        move  $t9, $a1
        li    $v0, 1
        syscall
        la    $a0, lbR
        li    $v0, 4
        syscall
        move  $a0, $t9
        li    $v0, 1
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall
        jr    $ra

#----------------------------------------------------------------
# div_sw (thu tuc khong la): chia co dau bang divu_sw
#   vao : $a0 = so bi chia, $a1 = so chia (bu 2)
#   ra  : $v0 = thuong (cat ve 0), $v1 = so du = A - q*B (cung dau so bi chia)
#   dung: $s0 = dau so bi chia, $s1 = dau thuong (cat/khoi phuc)
#----------------------------------------------------------------
div_sw:
        addiu $sp, $sp, -12
        sw    $ra, 0($sp)
        sw    $s0, 4($sp)
        sw    $s1, 8($sp)
        srl   $s0, $a0, 31
        xor   $s1, $a0, $a1
        srl   $s1, $s1, 31
        bgez  $a0, dq_a
        subu  $a0, $zero, $a0
dq_a:
        bgez  $a1, dq_b
        subu  $a1, $zero, $a1
dq_b:
        jal   divu_sw
        beq   $s1, $zero, dq_c
        subu  $v0, $zero, $v0       # dao dau thuong neu hai so trai dau
dq_c:
        beq   $s0, $zero, dq_d
        subu  $v1, $zero, $v1       # so du theo dau so bi chia
dq_d:
        lw    $ra, 0($sp)
        lw    $s0, 4($sp)
        lw    $s1, 8($sp)
        addiu $sp, $sp, 12
        jr    $ra

#----------------------------------------------------------------
# itoa (thu tuc khong la): doi so co dau sang chuoi (in '-' roi goi utoa)
#   vao : $a0 = gia tri co dau, $a1 = dia chi dem (>= 12 byte)
#   ra  : $v0 = so ky tu (ke ca dau '-')
#----------------------------------------------------------------
itoa:
        addiu $sp, $sp, -8
        sw    $ra, 0($sp)
        sw    $s0, 4($sp)
        srl   $s0, $a0, 31          # 1 neu am
        bgez  $a0, it_pos
        li    $t0, 45               # '-'
        sb    $t0, 0($a1)
        addiu $a1, $a1, 1
        subu  $a0, $zero, $a0       # subu: -2^31 -> 0x80000000 = 2^31 khong dau
it_pos:
        jal   utoa
        addu  $v0, $v0, $s0
        lw    $ra, 0($sp)
        lw    $s0, 4($sp)
        addiu $sp, $sp, 8
        jr    $ra

#----------------------------------------------------------------
# divu_sw (thu tuc la): chia khong dau 32 bit theo giai thuat 33 buoc
#   vao : $a0 = so bi chia, $a1 = so chia
#   ra  : $v0 = thuong, $v1 = so du
#         chia cho 0 -> $v0 = 0xFFFFFFFF, $v1 = so bi chia
#   dung: So du 64 bit = ($t0 cao, $t1 thap) ; So chia 64 bit = ($t2 cao, $t3 thap)
#         $t4 = bo dem buoc ; $t5 = tam
#----------------------------------------------------------------
divu_sw:
        bne   $a1, $zero, dv_ok
        li    $v0, -1               # chia cho 0
        move  $v1, $a0
        jr    $ra
dv_ok:
        li    $t0, 0                # So du cao = 0
        move  $t1, $a0              # So du thap = so bi chia
        move  $t2, $a1              # So chia o NUA CAO
        li    $t3, 0                # So chia nua thap = 0
        li    $v0, 0                # Thuong = 0
        li    $t4, 33               # 33 buoc
dv_loop:
        sltu  $t5, $t0, $t2         # So du cao < So chia cao  -> So chia > So du
        bne   $t5, $zero, dv_no
        sltu  $t5, $t2, $t0         # So chia cao < So du cao  -> So chia <= So du
        bne   $t5, $zero, dv_yes
        sltu  $t5, $t1, $t3         # cao bang nhau: so sanh nua thap
        bne   $t5, $zero, dv_no
dv_yes:
        sltu  $t5, $t1, $t3         # muon tu nua thap?
        subu  $t1, $t1, $t3         # So du = So du - So chia (64 bit)
        subu  $t0, $t0, $t2
        subu  $t0, $t0, $t5
        sll   $v0, $v0, 1           # dich trai Thuong, bit 0 = 1
        ori   $v0, $v0, 1
        j     dv_shift
dv_no:
        sll   $v0, $v0, 1           # dich trai Thuong, bit 0 = 0
dv_shift:
        srl   $t3, $t3, 1           # dich phai So chia 64 bit
        sll   $t5, $t2, 31
        or    $t3, $t3, $t5
        srl   $t2, $t2, 1
        addiu $t4, $t4, -1
        bne   $t4, $zero, dv_loop
        move  $v1, $t1              # So du (nua thap; nua cao luc nay = 0)
        jr    $ra


utoa:
        addiu $sp, $sp, -16
        sw    $ra, 0($sp)
        sw    $s0, 4($sp)
        sw    $s1, 8($sp)
        sw    $s2, 12($sp)
        move  $s0, $a0
        move  $s1, $a1
        li    $s2, 0
utoa_loop:
        move  $a0, $s0
        li    $a1, 10
        jal   divu_sw
        addiu $t0, $v1, 48         # so du -> ky tu '0'..'9'
        addu  $t1, $s1, $s2
        sb    $t0, 0($t1)
        addiu $s2, $s2, 1
        move  $s0, $v0             # thuong
        bne   $s0, $zero, utoa_loop  # do-while: gia tri 0 van sinh chuoi "0"
        addu  $t1, $s1, $s2
        sb    $zero, 0($t1)       # ky tu ket thuc
        move  $a0, $s1
        li    $a1, 0
        addiu $a2, $s2, -1
        jal   rev_range             # chuoi dang nguoc -> dao lai
        move  $v0, $s2
        lw    $ra, 0($sp)
        lw    $s0, 4($sp)
        lw    $s1, 8($sp)
        lw    $s2, 12($sp)
        addiu $sp, $sp, 16
        jr    $ra

rev_range:
rr_loop:
        slt   $t0, $a1, $a2
        beq   $t0, $zero, rr_done
        addu  $t1, $a0, $a1
        addu  $t2, $a0, $a2
        lb    $t3, 0($t1)
        lb    $t4, 0($t2)
        sb    $t4, 0($t1)
        sb    $t3, 0($t2)
        addiu $a1, $a1, 1
        addiu $a2, $a2, -1
        j     rr_loop
rr_done:
        jr    $ra