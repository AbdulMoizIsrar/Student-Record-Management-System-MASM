; ============================================================
;  Student Record Management System (SRMS)
;  x86 MASM Assembly Language — Irvine32 Library
;  Course     : CS-301 COAL
;  Student    : Abdul Moiz Israr   |  SP24-BCS-002
;  Class      : BCS-5A
;  Instructor : Sir Taimoor Shehzad
;  COMSATS University Islamabad — 2026
; ============================================================

INCLUDE Irvine32.inc

; ──── CONSTANTS ────────────────────────────────────────────
MAX_STUDENTS   EQU  10
RECORD_SIZE    EQU  30
NAME_LEN       EQU  20

; ──── DATA SEGMENT ─────────────────────────────────────────
.DATA

student_count   DD  0

student_array   DB  300 DUP(0)

banner      DB  "============================================", 13, 10
            DB  "  Student Record Management System (SRMS)  ", 13, 10
            DB  "  COMSATS University Islamabad | COAL 2026 ", 13, 10
            DB  "============================================", 13, 10, 0

menu_str    DB  13, 10
            DB  "  1.  Add Student Record          ", 13, 10
            DB  "  2.  Display All Records         ", 13, 10
            DB  "  3.  Search by Roll No           ", 13, 10
            DB  "  4.  Update Marks                ", 13, 10
            DB  "  5.  Delete Record               ", 13, 10
            DB  "  6.  Calculate CGPA              ", 13, 10
            DB  "  7.  Sort by CGPA   [Custom 1]   ", 13, 10
            DB  "  8.  Count Pass/Fail[Custom 2]   ", 13, 10
            DB  "  9.  Highest CGPA   [Custom 3]   ", 13, 10
            DB  "  10. Lowest CGPA    [Custom 4]   ", 13, 10
            DB  "  0.  Exit                        ", 13, 10
            DB  "--------------------------------------------", 13, 10
            DB  "  Enter choice: ", 0

prompt_name     DB  "  Enter Student Name       : ", 0
prompt_roll     DB  "  Enter Roll Number        : ", 0
prompt_marks1   DB  "  Marks Subject 1 (0-100)  : ", 0
prompt_marks2   DB  "  Marks Subject 2 (0-100)  : ", 0
prompt_marks3   DB  "  Marks Subject 3 (0-100)  : ", 0
prompt_marks4   DB  "  Marks Subject 4 (0-100)  : ", 0
prompt_marks5   DB  "  Marks Subject 5 (0-100)  : ", 0
prompt_search   DB  "  Enter Roll No to search  : ", 0
prompt_which    DB  "  Which subject (1-5)?     : ", 0
prompt_newmark  DB  "  New mark value (0-100)   : ", 0

msg_added       DB  13, 10, "  [OK] Record added successfully!", 13, 10, 0
msg_deleted     DB  13, 10, "  [OK] Record deleted.", 13, 10, 0
msg_updated     DB  13, 10, "  [OK] Marks updated.", 13, 10, 0
msg_notfound    DB  13, 10, "  [!!] Record not found.", 13, 10, 0
msg_full        DB  13, 10, "  [!!] Array full - max 10 students.", 13, 10, 0
msg_empty       DB  13, 10, "  [!!] No records stored yet.", 13, 10, 0
msg_invalid     DB  13, 10, "  [!!] Invalid input.", 13, 10, 0
msg_sorted      DB  13, 10, "  [OK] Sorted by CGPA descending.", 13, 10, 0
msg_divider     DB  "--------------------------------------------", 13, 10, 0
hdr_record      DB  13, 10, "  === STUDENT RECORD ===", 13, 10, 0
lbl_name        DB  "  Name       : ", 0
lbl_roll        DB  "  Roll No    : ", 0
lbl_subj1       DB  "  Subject 1  Mark: ", 0
lbl_subj2       DB  "  Subject 2  Mark: ", 0
lbl_subj3       DB  "  Subject 3  Mark: ", 0
lbl_subj4       DB  "  Subject 4  Mark: ", 0
lbl_subj5       DB  "  Subject 5  Mark: ", 0
lbl_grade       DB  "   Grade: ", 0
lbl_cgpa        DB  "  CGPA       : ", 0
lbl_slash       DB  " / 4.0", 13, 10, 0
lbl_dot         DB  ".", 0
lbl_pass_cnt    DB  "  Pass count : ", 0
lbl_fail_cnt    DB  "  Fail count : ", 0
lbl_high_cgpa   DB  13, 10, "  >> Highest CGPA Student:", 13, 10, 0
lbl_low_cgpa    DB  13, 10, "  >> Lowest CGPA Student:", 13, 10, 0
newline         DB  13, 10, 0

name_buf        DB  21 DUP(0)
roll_buf        DD  0

; ──── STACK ────────────────────────────────────────────────
.STACK 4096

; ──── CODE SEGMENT ─────────────────────────────────────────
.CODE

; ============================================================
;  IRVINE32 WRAPPER PROCEDURES
; ============================================================

PrintStr PROC
    call WriteString
    ret
PrintStr ENDP

PrintDec PROC
    call WriteDec
    ret
PrintDec ENDP

PrintCh PROC
    call WriteChar
    ret
PrintCh ENDP

ClearScr PROC
    call Clrscr
    ret
ClearScr ENDP

; ============================================================
;  CalcGrade
;  Input  : AL = mark (0-100)
;  Output : BL = grade char (A/B/C/D/F)
; ============================================================
CalcGrade PROC
    cmp  al, 90
    jge  gA
    cmp  al, 80
    jge  gB
    cmp  al, 70
    jge  gC
    cmp  al, 60
    jge  gD
    mov  bl, 'F'
    ret
gA: mov  bl, 'A'
    ret
gB: mov  bl, 'B'
    ret
gC: mov  bl, 'C'
    ret
gD: mov  bl, 'D'
    ret
CalcGrade ENDP

; ============================================================
;  GradeToPoints
;  Input  : BL = grade char
;  In/Out : AX += grade points
; ============================================================
GradeToPoints PROC
    cmp  bl, 'A'
    je   p4
    cmp  bl, 'B'
    je   p3
    cmp  bl, 'C'
    je   p2
    cmp  bl, 'D'
    je   p1
    ret
p4: add  ax, 4
    ret
p3: add  ax, 3
    ret
p2: add  ax, 2
    ret
p1: add  ax, 1
    ret
GradeToPoints ENDP

; ============================================================
;  CalcCGPA
;  Input  : ESI = record offset in student_array
;  Output : AX  = CGPA x 10  (e.g. 26 = 2.6)
; ============================================================
CalcCGPA PROC
    push ebx
    push ecx
    push esi

    xor  ax,  ax
    mov  ecx, 5
    add  esi, 22            ; point to Mark1

cgpa_loop:
    mov  bl, student_array[esi]
    push ax
    mov  al, bl
    call CalcGrade          ; BL = grade
    pop  ax
    call GradeToPoints      ; AX += points
    inc  esi
    loop cgpa_loop

    ; AX = sum of grade points (0-20)
    ; CGPA x 10 = sum * 10 / 5 = sum * 2
    mov  bl, 2
    mul  bl                 ; AX = sum * 2  = CGPA * 10
    xor  ah, ah

    pop  esi
    pop  ecx
    pop  ebx
    ret
CalcCGPA ENDP

; ============================================================
;  PrintCGPA
;  Input : AX = CGPA x 10
; ============================================================
PrintCGPA PROC
    push eax
    push ebx
    push edx

    xor  edx, edx
    movzx eax, ax
    mov  ebx, 10
    div  ebx                ; EAX = integer part, EDX = decimal digit
    push edx
    call PrintDec           ; print integer part
    mov  edx, OFFSET lbl_dot
    call PrintStr
    pop  eax                ; decimal digit
    call PrintDec

    pop  edx
    pop  ebx
    pop  eax
    ret
PrintCGPA ENDP

; ============================================================
;  PrintRecord
;  Input : ESI = record offset in student_array
; ============================================================
PrintRecord PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi

    mov  edx, OFFSET hdr_record
    call PrintStr

    ; Name
    mov  edx, OFFSET lbl_name
    call PrintStr
    lea  edx, student_array[esi]
    call WriteString
    mov  edx, OFFSET newline
    call PrintStr

    ; Roll No
    mov  edx, OFFSET lbl_roll
    call PrintStr
    xor  eax, eax
    mov  ax, WORD PTR student_array[esi+20]
    call PrintDec
    mov  edx, OFFSET newline
    call PrintStr

    ; Subject 1
    mov  edx, OFFSET lbl_subj1
    call PrintStr
    xor  eax, eax
    mov  al, student_array[esi+22]
    call PrintDec
    mov  edx, OFFSET lbl_grade
    call PrintStr
    mov  al, student_array[esi+22]
    call CalcGrade
    mov  al, bl
    call PrintCh
    mov  edx, OFFSET newline
    call PrintStr

    ; Subject 2
    mov  edx, OFFSET lbl_subj2
    call PrintStr
    xor  eax, eax
    mov  al, student_array[esi+23]
    call PrintDec
    mov  edx, OFFSET lbl_grade
    call PrintStr
    mov  al, student_array[esi+23]
    call CalcGrade
    mov  al, bl
    call PrintCh
    mov  edx, OFFSET newline
    call PrintStr

    ; Subject 3
    mov  edx, OFFSET lbl_subj3
    call PrintStr
    xor  eax, eax
    mov  al, student_array[esi+24]
    call PrintDec
    mov  edx, OFFSET lbl_grade
    call PrintStr
    mov  al, student_array[esi+24]
    call CalcGrade
    mov  al, bl
    call PrintCh
    mov  edx, OFFSET newline
    call PrintStr

    ; Subject 4
    mov  edx, OFFSET lbl_subj4
    call PrintStr
    xor  eax, eax
    mov  al, student_array[esi+25]
    call PrintDec
    mov  edx, OFFSET lbl_grade
    call PrintStr
    mov  al, student_array[esi+25]
    call CalcGrade
    mov  al, bl
    call PrintCh
    mov  edx, OFFSET newline
    call PrintStr

    ; Subject 5
    mov  edx, OFFSET lbl_subj5
    call PrintStr
    xor  eax, eax
    mov  al, student_array[esi+26]
    call PrintDec
    mov  edx, OFFSET lbl_grade
    call PrintStr
    mov  al, student_array[esi+26]
    call CalcGrade
    mov  al, bl
    call PrintCh
    mov  edx, OFFSET newline
    call PrintStr

    ; CGPA
    mov  edx, OFFSET lbl_cgpa
    call PrintStr
    call CalcCGPA
    call PrintCGPA
    mov  edx, OFFSET lbl_slash
    call PrintStr
    mov  edx, OFFSET msg_divider
    call PrintStr

    pop  esi
    pop  edx
    pop  ecx
    pop  ebx
    pop  eax
    ret
PrintRecord ENDP

; ============================================================
;  AddStudent
; ============================================================
AddStudent PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi

    mov  eax, student_count
    cmp  eax, MAX_STUDENTS
    jl   as_ok
    mov  edx, OFFSET msg_full
    call PrintStr
    jmp  as_done

as_ok:
    ; ESI = student_count * RECORD_SIZE
    mov  eax, student_count
    mov  ebx, RECORD_SIZE
    mul  ebx
    mov  esi, eax

    ; Read name
    mov  edx, OFFSET prompt_name
    call PrintStr
    mov  edx, OFFSET name_buf
    mov  ecx, NAME_LEN
    call ReadString

    ; Copy name_buf to student_array[ESI]
    mov  ecx, NAME_LEN
    xor  ebx, ebx
copy_loop:
    mov  al, name_buf[ebx]
    mov  student_array[esi+ebx], al
    inc  ebx
    cmp  ebx, ecx
    jl   copy_loop

    ; Read roll number
    mov  edx, OFFSET prompt_roll
    call PrintStr
    call ReadInt
    mov  WORD PTR student_array[esi+20], ax

    ; Read Subject 1
    mov  edx, OFFSET prompt_marks1
    call PrintStr
    call ReadInt
    cmp  eax, 100
    jle  m1ok
    mov  eax, 100
m1ok:
    cmp  eax, 0
    jge  m1ok2
    xor  eax, eax
m1ok2:
    mov  student_array[esi+22], al

    ; Read Subject 2
    mov  edx, OFFSET prompt_marks2
    call PrintStr
    call ReadInt
    cmp  eax, 100
    jle  m2ok
    mov  eax, 100
m2ok:
    cmp  eax, 0
    jge  m2ok2
    xor  eax, eax
m2ok2:
    mov  student_array[esi+23], al

    ; Read Subject 3
    mov  edx, OFFSET prompt_marks3
    call PrintStr
    call ReadInt
    cmp  eax, 100
    jle  m3ok
    mov  eax, 100
m3ok:
    cmp  eax, 0
    jge  m3ok2
    xor  eax, eax
m3ok2:
    mov  student_array[esi+24], al

    ; Read Subject 4
    mov  edx, OFFSET prompt_marks4
    call PrintStr
    call ReadInt
    cmp  eax, 100
    jle  m4ok
    mov  eax, 100
m4ok:
    cmp  eax, 0
    jge  m4ok2
    xor  eax, eax
m4ok2:
    mov  student_array[esi+25], al

    ; Read Subject 5
    mov  edx, OFFSET prompt_marks5
    call PrintStr
    call ReadInt
    cmp  eax, 100
    jle  m5ok
    mov  eax, 100
m5ok:
    cmp  eax, 0
    jge  m5ok2
    xor  eax, eax
m5ok2:
    mov  student_array[esi+26], al

    inc  student_count
    mov  edx, OFFSET msg_added
    call PrintStr

as_done:
    pop  esi
    pop  edx
    pop  ecx
    pop  ebx
    pop  eax
    ret
AddStudent ENDP

; ============================================================
;  DisplayAll
; ============================================================
DisplayAll PROC
    push eax
    push ecx
    push esi

    mov  eax, student_count
    cmp  eax, 0
    jne  da_go
    mov  edx, OFFSET msg_empty
    call PrintStr
    jmp  da_done

da_go:
    xor  esi, esi
    mov  ecx, student_count
da_loop:
    call PrintRecord
    add  esi, RECORD_SIZE
    loop da_loop

da_done:
    pop  esi
    pop  ecx
    pop  eax
    ret
DisplayAll ENDP

; ============================================================
;  SearchStudent
; ============================================================
SearchStudent PROC
    push eax
    push ecx
    push esi

    mov  edx, OFFSET prompt_search
    call PrintStr
    call ReadInt
    mov  roll_buf, eax

    mov  ecx, student_count
    cmp  ecx, 0
    je   ss_notfound
    xor  esi, esi

ss_loop:
    xor  eax, eax
    mov  ax, WORD PTR student_array[esi+20]
    cmp  eax, roll_buf
    je   ss_found
    add  esi, RECORD_SIZE
    loop ss_loop

ss_notfound:
    mov  edx, OFFSET msg_notfound
    call PrintStr
    jmp  ss_done

ss_found:
    call PrintRecord

ss_done:
    pop  esi
    pop  ecx
    pop  eax
    ret
SearchStudent ENDP

; ============================================================
;  UpdateMarks
; ============================================================
UpdateMarks PROC
    push eax
    push ebx
    push ecx
    push esi

    mov  edx, OFFSET prompt_search
    call PrintStr
    call ReadInt
    mov  roll_buf, eax

    mov  ecx, student_count
    cmp  ecx, 0
    je   um_notfound
    xor  esi, esi

um_loop:
    xor  eax, eax
    mov  ax, WORD PTR student_array[esi+20]
    cmp  eax, roll_buf
    je   um_found
    add  esi, RECORD_SIZE
    loop um_loop

um_notfound:
    mov  edx, OFFSET msg_notfound
    call PrintStr
    jmp  um_done

um_found:
    mov  edx, OFFSET prompt_which
    call PrintStr
    call ReadInt
    cmp  eax, 1
    jl   um_notfound
    cmp  eax, 5
    jg   um_notfound
    ; offset = esi + 22 + (subject-1)
    dec  eax
    add  eax, 22
    mov  ebx, eax

    mov  edx, OFFSET prompt_newmark
    call PrintStr
    call ReadInt
    cmp  eax, 100
    jle  um_clamp
    mov  eax, 100
um_clamp:
    cmp  eax, 0
    jge  um_store
    xor  eax, eax
um_store:
    mov  student_array[esi+ebx], al
    mov  edx, OFFSET msg_updated
    call PrintStr

um_done:
    pop  esi
    pop  ecx
    pop  ebx
    pop  eax
    ret
UpdateMarks ENDP

; ============================================================
;  DeleteRecord
; ============================================================
DeleteRecord PROC
    push eax
    push ebx
    push ecx
    push esi
    push edi

    mov  edx, OFFSET prompt_search
    call PrintStr
    call ReadInt
    mov  roll_buf, eax

    mov  ecx, student_count
    cmp  ecx, 0
    je   dr_notfound
    xor  esi, esi

dr_loop:
    xor  eax, eax
    mov  ax, WORD PTR student_array[esi+20]
    cmp  eax, roll_buf
    je   dr_found
    add  esi, RECORD_SIZE
    loop dr_loop

dr_notfound:
    mov  edx, OFFSET msg_notfound
    call PrintStr
    jmp  dr_done

dr_found:
    ; shift all records after ESI one slot up
    mov  edi, esi
    mov  ebx, esi
    add  ebx, RECORD_SIZE

    mov  eax, student_count
    dec  eax
    mov  ecx, RECORD_SIZE
    mul  ecx                ; EAX = bytes to shift
    mov  ecx, eax
    cmp  ecx, 0
    je   dr_skip

dr_shift:
    mov  al, student_array[ebx]
    mov  student_array[edi], al
    inc  ebx
    inc  edi
    loop dr_shift

dr_skip:
    dec  student_count

    ; zero out last record slot
    mov  eax, student_count
    mov  ebx, RECORD_SIZE
    mul  ebx
    mov  esi, eax
    mov  ecx, RECORD_SIZE
dr_zero:
    mov  BYTE PTR student_array[esi], 0
    inc  esi
    loop dr_zero

    mov  edx, OFFSET msg_deleted
    call PrintStr

dr_done:
    pop  edi
    pop  esi
    pop  ecx
    pop  ebx
    pop  eax
    ret
DeleteRecord ENDP

; ============================================================
;  CalcAllCGPA — show all records with CGPA
; ============================================================
CalcAllCGPA PROC
    push eax
    push ecx
    push esi

    mov  eax, student_count
    cmp  eax, 0
    jne  cac_go
    mov  edx, OFFSET msg_empty
    call PrintStr
    jmp  cac_done

cac_go:
    xor  esi, esi
    mov  ecx, student_count
cac_loop:
    call PrintRecord
    add  esi, RECORD_SIZE
    loop cac_loop

cac_done:
    pop  esi
    pop  ecx
    pop  eax
    ret
CalcAllCGPA ENDP

; ============================================================
;  CUSTOM PROC 1: SortByCGPA (Bubble Sort, descending)
; ============================================================
SortByCGPA PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi
    push edi

    mov  ecx, student_count
    cmp  ecx, 2
    jl   sort_done

    dec  ecx
outer_loop:
    push ecx
    xor  esi, esi
    mov  ebx, ecx

inner_loop:
    ; CGPA of record at ESI
    push esi
    call CalcCGPA
    mov  dx, ax
    pop  esi

    ; CGPA of next record
    push esi
    add  esi, RECORD_SIZE
    call CalcCGPA
    mov  di, ax
    pop  esi

    cmp  dx, di
    jge  no_swap

    ; Swap 30 bytes
    push ecx
    mov  ecx, RECORD_SIZE
    mov  edi, esi
    add  edi, RECORD_SIZE
swap_bytes:
    mov  al, student_array[esi]
    mov  ah, student_array[edi]
    mov  student_array[esi], ah
    mov  student_array[edi], al
    inc  esi
    inc  edi
    loop swap_bytes
    sub  esi, RECORD_SIZE
    pop  ecx

no_swap:
    add  esi, RECORD_SIZE
    dec  ebx
    jnz  inner_loop

    pop  ecx
    loop outer_loop

sort_done:
    mov  edx, OFFSET msg_sorted
    call PrintStr

    pop  edi
    pop  esi
    pop  edx
    pop  ecx
    pop  ebx
    pop  eax
    ret
SortByCGPA ENDP

; ============================================================
;  CUSTOM PROC 2: CountPassFail
;  Pass = CGPA >= 2.0  (CGPA x10 >= 20)
; ============================================================
CountPassFail PROC
    push eax
    push ebx
    push ecx
    push esi

    mov  eax, student_count
    cmp  eax, 0
    jne  cpf_go
    mov  edx, OFFSET msg_empty
    call PrintStr
    jmp  cpf_done

cpf_go:
    xor  ebx, ebx
    xor  esi, esi
    mov  ecx, student_count

cpf_loop:
    push esi
    call CalcCGPA
    pop  esi
    cmp  ax, 20
    jl   cpf_next
    inc  ebx
cpf_next:
    add  esi, RECORD_SIZE
    loop cpf_loop

    mov  edx, OFFSET lbl_pass_cnt
    call PrintStr
    mov  eax, ebx
    call PrintDec
    mov  edx, OFFSET newline
    call PrintStr

    mov  edx, OFFSET lbl_fail_cnt
    call PrintStr
    mov  eax, student_count
    sub  eax, ebx
    call PrintDec
    mov  edx, OFFSET newline
    call PrintStr

cpf_done:
    pop  esi
    pop  ecx
    pop  ebx
    pop  eax
    ret
CountPassFail ENDP

; ============================================================
;  CUSTOM PROC 3: FindHighestCGPA
; ============================================================
FindHighestCGPA PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi

    mov  eax, student_count
    cmp  eax, 0
    jne  fh_go
    mov  edx, OFFSET msg_empty
    call PrintStr
    jmp  fh_done

fh_go:
    xor  esi, esi
    mov  ecx, student_count
    xor  ebx, ebx
    xor  dx,  dx

fh_loop:
    push esi
    call CalcCGPA
    pop  esi
    cmp  ax, dx
    jle  fh_next
    mov  dx,  ax
    mov  ebx, esi
fh_next:
    add  esi, RECORD_SIZE
    loop fh_loop

    mov  edx, OFFSET lbl_high_cgpa
    call PrintStr
    mov  esi, ebx
    call PrintRecord

fh_done:
    pop  esi
    pop  edx
    pop  ecx
    pop  ebx
    pop  eax
    ret
FindHighestCGPA ENDP

; ============================================================
;  CUSTOM PROC 4: FindLowestCGPA
; ============================================================
FindLowestCGPA PROC
    push eax
    push ebx
    push ecx
    push edx
    push esi

    mov  eax, student_count
    cmp  eax, 0
    jne  fl_go
    mov  edx, OFFSET msg_empty
    call PrintStr
    jmp  fl_done

fl_go:
    xor  esi, esi
    mov  ecx, student_count
    xor  ebx, ebx
    mov  dx, 0FFFFh

fl_loop:
    push esi
    call CalcCGPA
    pop  esi
    cmp  ax, dx
    jge  fl_next
    mov  dx,  ax
    mov  ebx, esi
fl_next:
    add  esi, RECORD_SIZE
    loop fl_loop

    mov  edx, OFFSET lbl_low_cgpa
    call PrintStr
    mov  esi, ebx
    call PrintRecord

fl_done:
    pop  esi
    pop  edx
    pop  ecx
    pop  ebx
    pop  eax
    ret
FindLowestCGPA ENDP

; ============================================================
;  MAIN
; ============================================================
main PROC
    call ClearScr
    mov  eax, (black SHL 4) OR white
    call SetTextColor

dispatch_loop:
    mov  edx, OFFSET banner
    call PrintStr
    mov  edx, OFFSET menu_str
    call PrintStr
    call ReadInt

    cmp  eax, 1
    je   do_add
    cmp  eax, 2
    je   do_display
    cmp  eax, 3
    je   do_search
    cmp  eax, 4
    je   do_update
    cmp  eax, 5
    je   do_delete
    cmp  eax, 6
    je   do_cgpa
    cmp  eax, 7
    je   do_sort
    cmp  eax, 8
    je   do_count
    cmp  eax, 9
    je   do_highest
    cmp  eax, 10
    je   do_lowest
    cmp  eax, 0
    je   do_exit
    mov  edx, OFFSET msg_invalid
    call PrintStr
    jmp  dispatch_loop

do_add:
    call AddStudent
    jmp  dispatch_loop
do_display:
    call DisplayAll
    jmp  dispatch_loop
do_search:
    call SearchStudent
    jmp  dispatch_loop
do_update:
    call UpdateMarks
    jmp  dispatch_loop
do_delete:
    call DeleteRecord
    jmp  dispatch_loop
do_cgpa:
    call CalcAllCGPA
    jmp  dispatch_loop
do_sort:
    call SortByCGPA
    jmp  dispatch_loop
do_count:
    call CountPassFail
    jmp  dispatch_loop
do_highest:
    call FindHighestCGPA
    jmp  dispatch_loop
do_lowest:
    call FindLowestCGPA
    jmp  dispatch_loop
do_exit:
    call ExitProcess

main ENDP
END main
; ============================================================
; End of SRMS.asm
; ============================================================