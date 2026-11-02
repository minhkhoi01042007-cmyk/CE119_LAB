# ============================================================
# CE119_Lab02_25520888.asm
# MSSV: 25520888
# Bai 1: Thong ke diem (min/max, histogram, ve pho diem)
# Bai 2: Kiem tra ngoac can bang (check_brackets)
# Chuong trinh co menu: nhap 1 de chay bai 1, nhap 2 de chay bai 2.
# Quy uoc thanh ghi: bai1 giu du lieu trong $s0-$s5;
# cac thu tuc con deu la thu tuc la, khong doi $s, $ra.
# ============================================================
.data
arr:        .space 400                 # toi da 100 diem (100 word)
grade_tab:  .byte 0, 0, 0, 0, 1, 1, 1, 2, 2, 3, 3
            .align 2
hist:       .word 0, 0, 0, 0
p_n:        .asciiz "Nhap n (1..100): "
p_s:        .asciiz "Nhap diem (0..10): "
e_msg:      .asciiz "Gia tri khong hop le, nhap lai.\n"
s_min:      .asciiz "min="
s_max:      .asciiz " max="
s_g0:       .asciiz "g0="
s_g1:       .asciiz " g1="
s_g2:       .asciiz " g2="
s_g3:       .asciiz " g3="
s_nl:       .asciiz "\n"
p_menu:     .asciiz "Chon bai (1 = thong ke diem, 2 = kiem tra ngoac): "
prompt:     .asciiz "Nhap chuoi: "
buf:        .space 128                 # toi da 127 ky tu + ky tu ket thuc

.text
# ------------------------------------------------------------
# main: hien menu, doc lua chon va nhay toi bai tuong ung
# Tham so       : khong co
# Gia tri tra ve: khong co (moi bai tu ket thuc bang syscall 10)
# Thanh ghi dung: $v0, $a0 (syscall); $t0 (so sanh lua chon)
# ------------------------------------------------------------
main:
    la   $a0, p_menu
    li   $v0, 4
    syscall
    li   $v0, 5                    # doc lua chon
    syscall
    li   $t0, 1
    beq  $v0, $t0, bai1
    li   $t0, 2
    beq  $v0, $t0, bai2
    la   $a0, e_msg                # lua chon sai: hoi lai
    li   $v0, 4
    syscall
    j    main

# ------------------------------------------------------------
# bai1: nhap du lieu, goi stats, histogram, draw_hist, in ket qua
# Tham so       : khong co
# Gia tri tra ve: khong co (ket thuc bang syscall 10)
# Thanh ghi dung: $s0 = min, $s1 = max, $s2 = dia chi hist,
#                 $s3 = n, $s4 = con tro ghi arr, $s5 = bien dem
#                 ($s dung de giu gia tri qua cac lan goi thu tuc/syscall)
# ------------------------------------------------------------
bai1:
    # ---- nhap n ----
ask_n:
    la   $a0, p_n
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    move $s3, $v0                  # s3 = n
    slti $t0, $s3, 1               # n < 1 ?
    bne  $t0, $zero, bad_n
    slti $t0, $s3, 101             # n <= 100 ?
    bne  $t0, $zero, n_ok
bad_n:
    la   $a0, e_msg
    li   $v0, 4
    syscall
    j    ask_n
n_ok:
    # ---- nhap n diem ----
    la   $s4, arr                  # con tro ghi
    li   $s5, 0                    # dem
in_loop:
    beq  $s5, $s3, in_done
ask_s:
    la   $a0, p_s
    li   $v0, 4
    syscall
    li   $v0, 5
    syscall
    slt  $t0, $v0, $zero           # diem < 0 ?
    bne  $t0, $zero, bad_s
    slti $t0, $v0, 11              # diem <= 10 ?
    bne  $t0, $zero, s_ok
bad_s:
    la   $a0, e_msg
    li   $v0, 4
    syscall
    j    ask_s
s_ok:
    sw   $v0, 0($s4)
    addi $s4, $s4, 4
    addi $s5, $s5, 1
    j    in_loop
in_done:

    # ---- goi stats ----
    la   $a0, arr
    move $a1, $s3
    jal  stats
    move $s0, $v0                  # min
    move $s1, $v1                  # max

    # ---- goi histogram ----
    la   $a0, arr
    move $a1, $s3
    la   $a2, grade_tab
    la   $a3, hist
    jal  histogram

    # ---- in dong 1 ----
    la   $a0, s_min
    li   $v0, 4
    syscall
    move $a0, $s0
    li   $v0, 1
    syscall
    la   $a0, s_max
    li   $v0, 4
    syscall
    move $a0, $s1
    li   $v0, 1
    syscall
    la   $a0, s_nl
    li   $v0, 4
    syscall

    # ---- in dong 2 ----
    la   $s2, hist
    la   $a0, s_g0
    li   $v0, 4
    syscall
    lw   $a0, 0($s2)
    li   $v0, 1
    syscall
    la   $a0, s_g1
    li   $v0, 4
    syscall
    lw   $a0, 4($s2)
    li   $v0, 1
    syscall
    la   $a0, s_g2
    li   $v0, 4
    syscall
    lw   $a0, 8($s2)
    li   $v0, 1
    syscall
    la   $a0, s_g3
    li   $v0, 4
    syscall
    lw   $a0, 12($s2)
    li   $v0, 1
    syscall
    la   $a0, s_nl
    li   $v0, 4
    syscall

    # ---- ve pho diem (nap lai tham so vi syscall da doi $a0) ----
    la   $a0, hist
    li   $a1, 4
    jal  draw_hist

    li   $v0, 10                   # thoat chuong trinh
    syscall

# ------------------------------------------------------------
# bai2: doc chuoi tu ban phim, goi check_brackets, in (vi tri, ma loi)
# Tham so       : khong co
# Gia tri tra ve: khong co (ket thuc bang syscall 10)
# Thanh ghi dung: $v0, $a0, $a1 (syscall); $t0-$t2 (cat '\n');
#                 $s0 = vi tri, $s1 = ma loi (luu ket qua cua thu tuc)
# ------------------------------------------------------------
bai2:
    li   $v0, 4                 # in loi nhac
    la   $a0, prompt
    syscall

    li   $v0, 8                 # doc chuoi tu ban phim
    la   $a0, buf
    li   $a1, 128
    syscall

    la   $t0, buf               # cat '\n' o cuoi chuoi
strip:
    lb   $t1, 0($t0)
    beq  $t1, $zero, strip_done
    li   $t2, 10
    beq  $t1, $t2, strip_cut
    addi $t0, $t0, 1
    j    strip
strip_cut:
    sb   $zero, 0($t0)
strip_done:

    la   $a0, buf               # tham so: dia chi chuoi
    jal  check_brackets
    move $s0, $v0               # vi tri
    move $s1, $v1               # ma loi

    li   $v0, 11                # in '('
    li   $a0, 40
    syscall
    li   $v0, 1                 # in vi tri
    move $a0, $s0
    syscall
    li   $v0, 11                # in ','
    li   $a0, 44
    syscall
    li   $v0, 11                # in dau cach
    li   $a0, 32
    syscall
    li   $v0, 1                 # in ma loi
    move $a0, $s1
    syscall
    li   $v0, 11                # in ')'
    li   $a0, 41
    syscall
    li   $v0, 11                # xuong dong
    li   $a0, 10
    syscall

    li   $v0, 10                # ket thuc chuong trinh
    syscall

# ------------------------------------------------------------
# stats: tim gia tri nho nhat va lon nhat cua mang word
# Tham so   : $a0 = dia chi mang word, $a1 = n (n >= 1)
# Tra ve    : $v0 = min, $v1 = max
# Thanh ghi su dung: $a0, $a1 (bi thay doi), $t0, $t1 (tam), $v0, $v1
# Thu tuc la, mot luot duyet, khong ghi bo nho, khong can luu $ra
# ------------------------------------------------------------
stats:
    lw   $v0, 0($a0)               # min = max = phan tu dau
    move $v1, $v0
    addi $a0, $a0, 4
    addi $a1, $a1, -1              # con n-1 phan tu
st_loop:
    beq  $a1, $zero, st_done
    lw   $t0, 0($a0)
    slt  $t1, $t0, $v0             # t0 < min ?
    beq  $t1, $zero, st_chkmax
    move $v0, $t0
st_chkmax:
    slt  $t1, $v1, $t0             # max < t0 ?
    beq  $t1, $zero, st_next
    move $v1, $t0
st_next:
    addi $a0, $a0, 4
    addi $a1, $a1, -1
    j    st_loop
st_done:
    jr   $ra

# ------------------------------------------------------------
# histogram: dem so diem theo nhom, voi moi diem s: hist[grade_tab[s]]++
# Tham so   : $a0 = dia chi mang diem (word), $a1 = n,
#             $a2 = dia chi grade_tab (byte), $a3 = dia chi hist (word)
# Tra ve    : khong tra ve gia tri (ket qua ghi vao mang hist)
# Thanh ghi su dung: $a0, $a1 (bi thay doi), $t0-$t4 (tam);
#             $a2, $a3 giu nguyen
# Tra bang bang lbu; thu tuc la, khong can luu $ra
# ------------------------------------------------------------
histogram:
hs_loop:
    beq  $a1, $zero, hs_done
    lw   $t0, 0($a0)               # s
    addu $t1, $a2, $t0             # dia chi grade_tab[s] (buoc 1 byte)
    lbu  $t2, 0($t1)               # nhom
    sll  $t2, $t2, 2               # nhom * 4 (hist la mang word)
    addu $t3, $a3, $t2             # dia chi hist[nhom]
    lw   $t4, 0($t3)
    addi $t4, $t4, 1
    sw   $t4, 0($t3)
    addi $a0, $a0, 4               # mang diem buoc 4 byte
    addi $a1, $a1, -1
    j    hs_loop
hs_done:
    jr   $ra

# ------------------------------------------------------------
# draw_hist: ve pho diem, moi nhom mot dong "g<i>: |||..."
# Tham so   : $a0 = dia chi mang hist (word), $a1 = so nhom (4)
# Tra ve    : khong tra ve gia tri
# Thanh ghi su dung: $t0 = con tro hist, $t1 = so nhom,
#             $t2 = chi so nhom, $t3 = bo dem ky tu '|';
#             $a0, $v0 dung cho syscall (bi thay doi)
# Thu tuc la, khong can luu $ra
# ------------------------------------------------------------
draw_hist:
    move $t0, $a0                  # con tro hist
    move $t1, $a1                  # so nhom
    li   $t2, 0                    # chi so nhom
dh_outer:
    beq  $t2, $t1, dh_done
    li   $a0, 103                  # 'g'
    li   $v0, 11
    syscall
    move $a0, $t2                  # so nhom
    li   $v0, 1
    syscall
    li   $a0, 58                   # ':'
    li   $v0, 11
    syscall
    li   $a0, 32                   # dau cach
    li   $v0, 11
    syscall
    lw   $t3, 0($t0)               # so sinh vien cua nhom
dh_inner:
    beq  $t3, $zero, dh_nl
    li   $a0, 124                  # '|'
    li   $v0, 11
    syscall
    addi $t3, $t3, -1
    j    dh_inner
dh_nl:
    li   $a0, 10                   # xuong dong
    li   $v0, 11
    syscall
    addi $t0, $t0, 4               # sang phan tu hist ke tiep
    addi $t2, $t2, 1
    j    dh_outer
dh_done:
    jr   $ra

# ------------------------------------------------------------
# check_brackets: kiem tra ngoac can bang (thu tuc la)
# Tham so       : $a0 = dia chi chuoi .asciiz
# Gia tri tra ve: $v0 = vi tri (dem tu 1, moi ky tu) hoac 0 neu hop le
#                 $v1 = ma loi: 0 hop le; 1 dong sai loai;
#                       2 dong khi ngan xep rong; 3 het chuoi con ngoac mo
# Thanh ghi dung: $t0 = con tro chuoi, $t1 = bo dem vi tri,
#                 $t2 = ky tu hien tai, $t3 = $sp luc vao,
#                 $t4 = tam (so sanh / phan tu pop),
#                 $t5 = ngoac mo mong doi
# Quy uoc       : khong doi $a0, $s0-$s7, $ra; $sp duoc khoi phuc
#                 bang gia tri luc vao tren moi duong thoat (cb_exit)
# ------------------------------------------------------------
check_brackets:
    move $t0, $a0
    li   $t1, 0
    move $t3, $sp               # luu $sp luc vao

cb_loop:
    lb   $t2, 0($t0)
    beq  $t2, $zero, cb_end     # het chuoi
    addi $t1, $t1, 1            # tinh moi ky tu

    li   $t4, '('
    beq  $t2, $t4, cb_push
    li   $t4, '['
    beq  $t2, $t4, cb_push
    li   $t4, '{'
    beq  $t2, $t4, cb_push

    li   $t5, '('               # ngoac mo mong doi cho ')'
    li   $t4, ')'
    beq  $t2, $t4, cb_close
    li   $t5, '['
    li   $t4, ']'
    beq  $t2, $t4, cb_close
    li   $t5, '{'
    li   $t4, '}'
    beq  $t2, $t4, cb_close
    j    cb_next                # ky tu khac: bo qua

cb_push:
    addi $sp, $sp, -4           # moi phan tu 1 word
    sw   $t2, 0($sp)
    j    cb_next

cb_close:
    beq  $sp, $t3, cb_err2      # ngan xep rong
    lw   $t4, 0($sp)
    addi $sp, $sp, 4
    bne  $t4, $t5, cb_err1      # khong cung loai

cb_next:
    addi $t0, $t0, 1
    j    cb_loop

cb_end:
    bne  $sp, $t3, cb_err3      # con ngoac mo
    li   $v0, 0
    li   $v1, 0
    j    cb_exit

cb_err1:
    move $v0, $t1
    li   $v1, 1
    j    cb_exit
cb_err2:
    move $v0, $t1
    li   $v1, 2
    j    cb_exit
cb_err3:
    addi $v0, $t1, 1            # do dai chuoi + 1
    li   $v1, 3

cb_exit:                        # loi thoat duy nhat
    move $sp, $t3               # khoi phuc $sp
    jr   $ra