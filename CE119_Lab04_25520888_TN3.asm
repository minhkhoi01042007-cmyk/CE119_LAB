        .data
dtests: .word 100, 7
        .word 0xFFFFFFFF, 10
        .word 7, 10
        .word 25520888, 10                # N : 10
        .word 12345, 0                    # chia cho 0
vals:   .word 0, 7, 10, 0xFFFFFFFF, 25520888, 1000000008   # 1000000000 + d, d = 8
buf:    .space 12
lbA:    .asciiz "divu_sw: "
lbB:    .asciiz "divu   : "
slash:  .asciiz "/"

        .text
        .globl main
main:
        #---------------- Buoc 3.2: kiem thu phep chia ----------------
        la    $s0, dtests
        li    $s1, 5
d_loop:
        lw    $s2, 0($s0)
        lw    $s3, 4($s0)
        la    $a0, lbA
        li    $v0, 4
        syscall
        move  $a0, $s2
        move  $a1, $s3
        jal   divu_sw
        move  $a0, $v0              # thuong
        move  $a1, $v1              # so du
        jal   print_pair
        la    $a0, lbB
        li    $v0, 4
        syscall
        divu  $s2, $s3              # chia cho 0: MARS giu nguyen HI/LO cu
        mflo  $a0
        mfhi  $a1
        jal   print_pair
        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        bne   $s1, $zero, d_loop
        li    $a0, 10
        li    $v0, 11
        syscall
        #---------------- Buoc 3.3: utoa ----------------
        la    $s0, vals
        li    $s1, 6
u_loop:
        lw    $s2, 0($s0)
        move  $a0, $s2
        la    $a1, buf
        jal   utoa
        la    $a0, buf              # in chuoi do utoa tao
        li    $v0, 4
        syscall
        la    $a0, slash
        li    $v0, 4
        syscall
        move  $a0, $s2              # doi chieu: syscall 36 (so khong dau)
        li    $v0, 36
        syscall
        li    $a0, 10
        li    $v0, 11
        syscall
        addiu $s0, $s0, 4
        addiu $s1, $s1, -1
        bne   $s1, $zero, u_loop
        li    $v0, 10
        syscall
        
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

#----------------------------------------------------------------
# utoa (thu tuc khong la): doi so khong dau sang chuoi thap phan
#   vao : $a0 = gia tri, $a1 = dia chi vung dem (>= 11 byte)
#   ra  : $v0 = so chu so ; chuoi ket thuc byte 0
#   dung: $s0 = gia tri hien tai, $s1 = dia chi dem, $s2 = so chu so (cat/khoi phuc)
#----------------------------------------------------------------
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

#----------------------------------------------------------------
# rev_range (tu LAB 03; thay bang ban cua ban neu da co): dao byte [l..r]
#   vao : $a0 = dia chi, $a1 = l, $a2 = r (chi so byte, gom ca hai dau)
#   dung: $t0..$t4 ; thu tuc la
#----------------------------------------------------------------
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
