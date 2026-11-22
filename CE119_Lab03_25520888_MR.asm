.data
prompt: .asciiz "Nhap n: "
msg:    .asciiz "F(n) = "
nl:     .asciiz "\n"

.text
.globl main
main:
        li    $v0, 4
        la    $a0, prompt         # in l?i nh?c
        syscall

        li    $v0, 5              # ??c s? nguyên n
        syscall
        move  $s2, $v0            # s2 = n

        move  $a0, $s2
        jal   fib_opt             # v0 = fib_opt(n)
        move  $s0, $v0

        li    $v0, 4
        la    $a0, msg            # in "F(n) = "
        syscall
        li    $v0, 1
        move  $a0, $s0            # in giá tr?
        syscall
        li    $v0, 4
        la    $a0, nl
        syscall

        li    $v0, 10
        syscall

# fib_opt: $a0 = n, $v0 = F(n)
# Ki?m tra tr??ng h?p c? s? TR??C khi c?p khung (th? t?c lá khi n < 2)
# Khung 12 byte (ch? khi n >= 2): 0=$ra, 4=$s0 (gi? n), 8=$s1 (gi? F(n-1))
fib_opt:
        slti  $t0, $a0, 2         # n < 2 ?
        beq   $t0, $zero, fo_rec  # n >= 2: nh?y xu?ng c?p khung
        move  $v0, $a0            # tr??ng h?p c? s?: F(n) = n
        jr    $ra                 # tr? v? ngay, ch?a c?p khung

fo_rec:
        addi  $sp, $sp, -12
        sw    $ra, 0($sp)
        sw    $s0, 4($sp)
        sw    $s1, 8($sp)

        move  $s0, $a0            # s0 = n
        addi  $a0, $s0, -1
        jal   fib_opt             # v0 = F(n-1)
        move  $s1, $v0            # c?t F(n-1)
        addi  $a0, $s0, -2
        jal   fib_opt             # v0 = F(n-2)
        addu  $v0, $v0, $s1       # F(n) = F(n-2) + F(n-1)

        lw    $s1, 8($sp)
        lw    $s0, 4($sp)
        lw    $ra, 0($sp)
        addi  $sp, $sp, 12
        jr    $ra

# fib_iter: tinh F(n) bang vong lap
# Tham so : $a0 = n    Tra ve : $v0 = F(n)
# Thanh ghi: $t0-$t3 (thu tuc la)
fib_iter:
        move  $v0, $zero        # a = F(0)
        li    $t0, 1            # b = F(1)
        move  $t1, $zero        # i = 0
fi_loop:
        slt   $t2, $t1, $a0
        beq   $t2, $zero, fi_done
        addu  $t3, $v0, $t0     # a + b
        move  $v0, $t0
        move  $t0, $t3
        addiu $t1, $t1, 1
        j     fi_loop
fi_done:
        jr    $ra