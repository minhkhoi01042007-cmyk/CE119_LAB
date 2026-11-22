.data
buf:    .space 256
prompt: .asciiz "Nhap chuoi: "
bar:    .asciiz "|"
bar_nl: .asciiz "|\n"

.text
.globl main
main:
        li    $s4, 5              # s? chu?i ki?m th? (??i n?u c?n)
m_loop:
        beq   $s4, $zero, m_exit

        li    $v0, 4
        la    $a0, prompt         # in l?i nh?c
        syscall

        li    $v0, 8
        la    $a0, buf            # ??c chu?i vào buf
        li    $a1, 256
        syscall

        la    $s5, buf            # xóa ký t? '\n' ? cu?i
strip:
        lb    $t0, 0($s5)
        beq   $t0, $zero, strip_done
        li    $t1, 10
        beq   $t0, $t1, strip_nl
        addi  $s5, $s5, 1
        j     strip
strip_nl:
        sb    $zero, 0($s5)
strip_done:

        la    $a0, buf
        jal   reverse_words       # ??o th? t? t?

        la    $a0, buf
        jal   to_lower            # ??i ch? hoa thành ch? th??ng

        li    $v0, 4
        la    $a0, bar            # in "|"
        syscall
        la    $a0, buf            # in chu?i k?t qu?
        syscall
        la    $a0, bar_nl         # in "|" và xu?ng dòng
        syscall

        addi  $s4, $s4, -1
        j     m_loop
m_exit:
        li    $v0, 10
        syscall

# strlen: $a0 = ??a ch? chu?i, $v0 = ?? dài (th? t?c lá)
strlen:
        move  $v0, $zero
sl_loop:
        add   $t0, $a0, $v0
        lb    $t1, 0($t0)
        beq   $t1, $zero, sl_done
        addi  $v0, $v0, 1
        j     sl_loop
sl_done:
        jr    $ra

# rev_range: ??o t?i ch? ?o?n [$a0, $a1], g?m c? hai ??u (th? t?c lá)
rev_range:
rr_loop:
        bgeu  $a0, $a1, rr_done   # so sánh không d?u
        lb    $t0, 0($a0)
        lb    $t1, 0($a1)
        sb    $t1, 0($a0)
        sb    $t0, 0($a1)
        addi  $a0, $a0, 1
        addi  $a1, $a1, -1
        j     rr_loop
rr_done:
        jr    $ra

# reverse_words: $a0 = ??a ch? chu?i (th? t?c không lá)
# Khung 16 byte: 0=$ra, 4=$s0, 8=$s1, 12=$s2
reverse_words:
        addi  $sp, $sp, -16
        sw    $ra, 0($sp)
        sw    $s0, 4($sp)
        sw    $s1, 8($sp)
        sw    $s2, 12($sp)

        move  $s0, $a0            # s0 = ??u chu?i (sau này là con tr? quét)
        jal   strlen
        beq   $v0, $zero, rw_done # chu?i r?ng: không làm gì
        add   $s1, $s0, $v0
        addi  $s1, $s1, -1        # s1 = ??a ch? ký t? cu?i

        move  $a0, $s0            # ??o toàn b? chu?i
        move  $a1, $s1
        jal   rev_range

        move  $s2, $s0            # s2 = ??u t? hi?n t?i
rw_scan:
        bgtu  $s0, $s1, rw_last   # quét v??t quá ký t? cu?i
        lb    $t0, 0($s0)
        li    $t1, 32             # d?u cách
        beq   $t0, $t1, rw_word
        addi  $s0, $s0, 1
        j     rw_scan
rw_word:
        move  $a0, $s2            # ??o t? [s2, s0-1]
        addi  $a1, $s0, -1
        jal   rev_range
        addi  $s0, $s0, 1         # b? qua d?u cách
        move  $s2, $s0
        j     rw_scan
rw_last:
        move  $a0, $s2            # ??o t? cu?i [s2, s1]
        move  $a1, $s1
        jal   rev_range

rw_done:
        lw    $s2, 12($sp)
        lw    $s1, 8($sp)
        lw    $s0, 4($sp)
        lw    $ra, 0($sp)
        addi  $sp, $sp, 16
        jr    $ra

# to_lower: $a0 = ??a ch? chu?i, ??i A-Z thành a-z t?i ch? (th? t?c lá)
to_lower:
tl_loop:
        lb    $t0, 0($a0)
        beq   $t0, $zero, tl_done
        li    $t1, 65
        blt   $t0, $t1, tl_next   # < 'A': b? qua
        li    $t1, 90
        bgt   $t0, $t1, tl_next   # > 'Z': b? qua
        addi  $t0, $t0, 32
        sb    $t0, 0($a0)
tl_next:
        addi  $a0, $a0, 1
        j     tl_loop
tl_done:
        jr    $ra